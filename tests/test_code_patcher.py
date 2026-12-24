import json
import os
import re
import subprocess
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPTS = ROOT / "skills" / "code-patcher" / "scripts"
sys.dont_write_bytecode = True
ENV = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
ENV.update(GIT_CONFIG_NOSYSTEM="1", GIT_CONFIG_GLOBAL=os.devnull, PYTHONIOENCODING="ascii")


def git(folder, *args):
    return subprocess.run(["git", *args], cwd=folder, env=ENV, check=True, capture_output=True).stdout


def report(*names, **extra):
    data = {
        "title": "Fix greeting",
        "repositories": [{"name": n, "baseline": "main @ 1234567"} for n in names],
        "status": {"state": "done"},
        "summary": [{"text": "The greeting is spelled correctly."}],
        "commits": [{"patch": f"{n}.patch", "message": "Fix greeting"} for n in names],
    }
    data.update(extra)
    return data


def report_data(html):
    return json.loads(re.search(r'id="report-data">(.*?)</script>', html, re.S)[1])


class Case(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.tmp = Path(self._tmp.name)

    def repo(self, files, name="work"):
        folder = self.tmp / name
        folder.mkdir()
        git(folder, "init", "-q")
        git(folder, "config", "core.autocrlf", "false")
        for path, content in files.items():
            target = folder / path
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(content)
        git(folder, "add", "-A")
        return folder

    def build(self, data, *args):
        source = self.tmp / "report.json"
        source.write_text(json.dumps(data), encoding="utf-8")
        out = self.tmp / "out.zip"
        result = subprocess.run(
            [sys.executable, str(SCRIPTS / "build_bundle.py"), str(source), str(out), *map(str, args)],
            capture_output=True, text=True, encoding="utf-8", env=ENV,
        )
        return result, out


class BundleTests(Case):
    def test_all_kinds_of_changes(self):
        work = self.repo({
            "app.py": b"print('helo')\n",
            "crlf.txt": b"one\r\ntwo\r\n",
            "latin.txt": b"caf\xe9\nend",
            "logo.bin": bytes(range(256)),
            "old name.txt": b"".join(b"line %d\n" % i for i in range(20)),
            "gone.txt": b"bye\n",
            "src/\u00fc.txt": b"a\n",
        })
        index = (work / ".git" / "index").read_bytes()
        (work / "app.py").write_bytes(b"print('hello')\n")
        (work / "crlf.txt").write_bytes(b"one\r\n2\r\n")
        (work / "latin.txt").write_bytes(b"caf\xe9s\nend")
        (work / "logo.bin").write_bytes(bytes(reversed(range(256))))
        (work / "old name.txt").rename(work / "new name.txt")
        (work / "gone.txt").unlink()
        (work / "src/\u00fc.txt").write_bytes(b"b\n")
        (work / "empty.txt").write_bytes(b"")
        self.assertEqual(index, (work / ".git" / "index").read_bytes())
        git(work, "add", "--intent-to-add", "--", "new name.txt", "empty.txt")
        before = {p: p.read_bytes() for p in work.rglob("*") if p.is_file()}
        result, out = self.build(report("demo"), "--repo", "demo", work)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(before, {p: p.read_bytes() for p in work.rglob("*") if p.is_file()})
        with zipfile.ZipFile(out) as archive:
            names = archive.namelist()
            self.assertEqual(names[0], "__README.html")
            self.assertIn("demo.patch", names)
            self.assertNotIn("changed-files/gone.txt", names)
            for path in ("crlf.txt", "latin.txt", "logo.bin", "new name.txt", "src/\u00fc.txt", "empty.txt"):
                self.assertEqual(archive.read(f"changed-files/{path}"), (work / path).read_bytes())
            data = report_data(archive.read("__README.html").decode("utf-8"))
        kinds = {f["path"]: f["change"] for f in data["files"]}
        self.assertEqual(kinds["new name.txt"], "renamed")
        self.assertEqual(kinds["gone.txt"], "deleted")
        self.assertEqual(kinds["empty.txt"], "added")
        self.assertEqual([c["result"] for c in data["checks"]], ["passed", "passed"])

    def test_several_repositories_and_database(self):
        one = self.repo({"a.txt": b"1\n"}, "one")
        two = self.repo({"a.txt": b"1\n"}, "two")
        for folder in (one, two):
            (folder / "a.txt").write_bytes(b"2\n")
        script = self.tmp / "one-upgrade.sql"
        script.write_bytes(b"SELECT 1;\n")
        args = ("--repo", "one", one, "--repo", "two", two, "--database", script)
        result, _ = self.build(report("one", "two"), *args)
        self.assertEqual(result.returncode, 1)
        self.assertIn("needs a required to-do", result.stderr)
        todo = [{"level": "required", "text": "Run `one-upgrade.sql` before you deploy.",
                 "command": "database-upgrades/one-upgrade.sql"}]
        result, out = self.build(report("one", "two", attention=todo), *args)
        self.assertEqual(result.returncode, 0, result.stderr)
        with zipfile.ZipFile(out) as archive:
            self.assertEqual(sorted(archive.namelist()), [
                "__README.html", "changed-files/one/a.txt", "changed-files/two/a.txt",
                "database-upgrades/one-upgrade.sql", "one.patch", "two.patch",
            ])

    def test_other_scripts_get_their_own_folder(self):
        work = self.repo({"a.txt": b"1\n"})
        (work / "a.txt").write_bytes(b"2\n")
        script = self.tmp / "move-settings.ps1"
        script.write_bytes(b"exit 0\r\n")
        todo = [{"level": "recommended", "text": "Run `move-settings.ps1` once on each PC."}]
        data = report("demo", attention=todo)
        base = ("--repo", "demo", work)
        result, out = self.build(data, *base, "--script", "settings-migration", script)
        self.assertEqual(result.returncode, 0, result.stderr)
        with zipfile.ZipFile(out) as archive:
            self.assertEqual(archive.read("settings-migration/move-settings.ps1"), b"exit 0\r\n")
            self.assertFalse([n for n in archive.namelist() if n.startswith("database-upgrades")])
        result, _ = self.build(report("demo"), *base, "--script", "settings-migration", script)
        self.assertIn("needs a required or recommended to-do", result.stderr)
        for folder, message in (("scripts", "must say what"), ("database-upgrades", "use --database"),
                                ("changed-files", "cannot use"), ("../x", "unsafe")):
            result, _ = self.build(data, *base, "--script", folder, script)
            self.assertEqual(result.returncode, 1, folder)
            self.assertIn(message, result.stderr)
        required = report("demo", attention=[dict(todo[0], level="required")])
        result, _ = self.build(required, *base, "--database", script)
        self.assertIn("is not a database script", result.stderr)

    def test_line_ending_attributes(self):
        work = self.repo({".gitattributes": b"* text=auto\n*.cmd text eol=crlf\n", "a.cmd": b"one\r\ntwo\r\n"})
        (work / "a.cmd").write_bytes(b"one\r\n2\r\n")
        result, out = self.build(report("demo"), "--repo", "demo", work)
        self.assertEqual(result.returncode, 0, result.stderr)
        with zipfile.ZipFile(out) as archive:
            self.assertEqual(archive.read("changed-files/a.cmd"), b"one\r\n2\r\n")

    def test_changed_source_is_refused(self):
        work = self.repo({"a.txt": b"1\n"})
        source = self.repo({"a.txt": b"1\n"}, "source")
        (work / "a.txt").write_bytes(b"2\n")
        args = ("--repo", "demo", work, "--source", "demo", source)
        result, out = self.build(report("demo"), *args)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual((source / "a.txt").read_bytes(), b"1\n")
        out.unlink()
        (source / "a.txt").write_bytes(b"other\n")
        result, out = self.build(report("demo"), *args)
        self.assertEqual(result.returncode, 1)
        self.assertIn("does not apply to the current source", result.stderr)
        self.assertFalse(out.exists())

    def test_refused_input(self):
        work = self.repo({"a.txt": b"1\n"})
        result, _ = self.build(report("demo"), "--repo", "demo", work)
        self.assertIn("no changes found", result.stderr)
        (work / "new.txt").write_bytes(b"x\n")
        result, _ = self.build(report("demo"), "--repo", "demo", work)
        self.assertIn("untracked files: new.txt", result.stderr)
        result, _ = self.build(report("demo"), "--repo", "other", work)
        self.assertIn("match the report", result.stderr)

    @unittest.skipIf(os.name == "nt", "needs POSIX modes and names")
    def test_modes_links_and_names(self):
        work = self.repo({"run.sh": b"one\ntwo\n"})
        (work / "run.sh").chmod(0o755)
        (work / "run.sh").write_bytes(b"one\n2\n")
        result, out = self.build(report("demo"), "--repo", "demo", work)
        self.assertEqual(result.returncode, 0, result.stderr)
        with zipfile.ZipFile(out) as archive:
            self.assertEqual(archive.getinfo("changed-files/run.sh").external_attr >> 16 & 0o777, 0o755)
        for name, make in (("RUN.sh", None), ("aux.txt", None), ("link", "run.sh")):
            target = work / name
            if target.exists():
                self.skipTest("file system ignores letter case")
            target.symlink_to(make) if make else target.write_bytes(b"x\n")
            git(work, "add", "--intent-to-add", "--", name)
            result, _ = self.build(report("demo"), "--repo", "demo", work)
            self.assertEqual(result.returncode, 1, name)
            git(work, "rm", "-q", "--cached", "--", name)
            target.unlink()


class ReportTests(Case):
    def test_data_cannot_leave_the_script_block(self):
        work = self.repo({"a.txt": b"1\n"})
        (work / "a.txt").write_bytes(b"2\n")
        text = "Shows `</script><script>alert(1)</script>` as text."
        result, out = self.build(report("demo", summary=[{"text": text}]), "--repo", "demo", work)
        self.assertEqual(result.returncode, 0, result.stderr)
        with zipfile.ZipFile(out) as archive:
            html = archive.read("__README.html").decode("utf-8")
        self.assertNotIn("alert(1)</script>", html)
        self.assertEqual(report_data(html)["summary"][0]["text"], text)

    def test_wrapped_commit_body_is_refused(self):
        work = self.repo({"a.txt": b"1\n"})
        (work / "a.txt").write_bytes(b"2\n")
        commits = [{"message": "Fix greeting\n\nThis paragraph is\nwrapped by hand."}]
        result, _ = self.build(report("demo", commits=commits), "--repo", "demo", work)
        self.assertEqual(result.returncode, 1)
        self.assertIn("hard-wrapped", result.stderr)


if __name__ == "__main__":
    unittest.main()
