#!/usr/bin/env python3
"""Build and verify a code-patcher ZIP from edited scratch copies.

Usage:
    python3 build_bundle.py report.json OUT.zip --repo NAME WORKDIR [--repo NAME WORKDIR ...]
        [--source NAME DIR] [--database FILE] [--script FOLDER FILE]
        [--report-copy DIR]

WORKDIR is the root of a disposable Git copy whose index holds the baseline and whose
working files hold the edits. New files need `git add --intent-to-add`. The script only
reads WORKDIR and DIR. It creates each patch, applies it to fresh copies of the baseline,
fills in the report's file list, renders the report and writes the ZIP.

Exit status: 0 when the ZIP was written, 1 when anything failed.
Needs Git 2.32 or newer and Python 3.8 or newer. Standard library only.
"""
import argparse
import json
import os
import re
import shutil
import stat
import subprocess
import sys
import tempfile
import zipfile
from datetime import datetime
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import render_report  # noqa: E402

MIB = 1024 * 1024
MAX_FILES = 2000
MAX_PATCH = 32 * MIB
MAX_FILE = 32 * MIB
MAX_TOTAL = 256 * MIB
REPORT = "__README.html"
APPLY_CHECK = "Patches apply to a fresh copy and give the intended files"
CRLF_CHECK = "Patches also apply to a checkout with Windows line endings"
RESERVED = re.compile(r"(?i)(con|prn|aux|nul|com[0-9¹²³]|lpt[0-9¹²³])(\..*)?")
DIFF = ["diff", "--no-ext-diff", "--no-textconv", "--no-color", "--ignore-submodules=none"]


class BundleError(Exception):
    pass


def unsafe(path):
    return any(
        part in ("", ".", "..")
        or part.casefold() == ".git"
        or part.endswith((" ", "."))
        or any(ord(c) < 32 or c in '\\:*?"<>|\x7f' for c in part)
        or RESERVED.fullmatch(part)
        for part in path.split("/")
    )


def clean_env(**extra):
    env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
    env.update(GIT_OPTIONAL_LOCKS="0", GIT_TERMINAL_PROMPT="0", LC_ALL="C")
    env.update(extra)
    return env


def run(cwd, args, env, data=None, ok=(0,)):
    result = subprocess.run(["git", *args], cwd=cwd, env=env, input=data, capture_output=True)
    if ok is not None and result.returncode not in ok:
        message = result.stderr.decode("utf-8", "replace").strip()
        raise BundleError(f"git {args[0]} failed in {cwd}: {message}")
    return result


def fields(data):
    return [os.fsdecode(x) for x in data.split(b"\0") if x]


def joined(paths):
    return b"".join(os.fsencode(p) + b"\0" for p in paths)


def eol_settings(folder):
    settings = {}
    for key in ("core.autocrlf", "core.eol", "core.filemode"):
        result = run(folder, ["config", "--get", key], clean_env(), ok=None)
        if result.returncode == 0:
            settings[key] = result.stdout.decode().strip()
    return settings


def options(settings):
    return [x for key, value in settings.items() for x in ("-c", f"{key}={value}")]


class Repository:
    def __init__(self, name, folder, patch_name, temporary):
        self.name, self.patch_name = name, patch_name
        self.work = Path(folder).resolve()
        self.tmp = temporary
        self.settings = eol_settings(self.work) if self.work.is_dir() else {}
        top = run(self.work, ["rev-parse", "--show-toplevel"], clean_env()).stdout
        if not os.path.samefile(os.fsdecode(top.rstrip(b"\r\n")), self.work):
            raise BundleError(f"{name}: {folder} is not the root of a Git working copy")
        index = self.git_path("index")
        if not index.is_file():
            raise BundleError(f"{name}: the index is empty; stage the baseline before editing")
        objects = temporary / "objects"
        objects.mkdir(parents=True)
        self.index = temporary / "index"
        # keep the index mtime: git uses it to notice same-size edits made right after staging
        shutil.copy2(index, self.index)
        self.env = clean_env(
            GIT_CONFIG_NOSYSTEM="1",
            GIT_CONFIG_GLOBAL=os.devnull,
            GIT_ATTR_NOSYSTEM="1",
            GIT_OBJECT_DIRECTORY=str(objects),
            GIT_ALTERNATE_OBJECT_DIRECTORIES=str(self.git_path("objects")),
        )
        self.format = run(self.work, ["rev-parse", "--show-object-format"], clean_env()).stdout.decode().strip()

    def git_path(self, name):
        out = run(self.work, ["rev-parse", "--git-path", name], clean_env()).stdout
        return self.work / os.fsdecode(out.rstrip(b"\r\n"))

    def git(self, *args, index=None, data=None):
        env = dict(self.env, GIT_INDEX_FILE=str(index or self.index))
        prefix = [*options(self.settings), "-c", "core.fsmonitor=false"]
        result = subprocess.run(["git", *prefix, *args], cwd=self.work, env=env, input=data, capture_output=True)
        if result.returncode:
            raise BundleError(f"{self.name}: git {args[0]}: {result.stderr.decode('utf-8', 'replace').strip()}")
        return result.stdout

    def collect(self):
        untracked = fields(self.git("ls-files", "--others", "--exclude-standard", "-z"))
        if untracked:
            shown = ", ".join(untracked[:8]) + (" ..." if len(untracked) > 8 else "")
            raise BundleError(
                f"{self.name}: untracked files: {shown}. Run `git add --intent-to-add -- <path>` "
                "on files that belong to the change and delete the rest from the scratch copy."
            )
        self.base = self.git("write-tree").decode().strip()
        self.patch = self.git(
            *DIFF, "--binary", "--full-index", "--no-renames",
            "--src-prefix=a/", "--dst-prefix=b/", "--unified=3", "--",
        )
        if not self.patch:
            raise BundleError(f"{self.name}: no changes found")
        self.changes = self.read_changes("--no-renames")
        self.listed = self.read_changes("-M")
        self.check_paths()
        final = self.tmp / "final-index"
        shutil.copy2(self.index, final)
        self.git("update-index", "--add", "--remove", "-z", "--stdin", index=final,
                 data=joined(c["path"] for c in self.changes))
        self.final = self.git("write-tree", index=final).decode().strip()

    def read_changes(self, renames):
        counts = {}
        tokens = iter(self.git(*DIFF, "--numstat", "-z", renames, "--").split(b"\0"))
        for token in tokens:
            if not token:
                continue
            added, removed, path = token.split(b"\t", 2)
            if not path:
                next(tokens)
                path = next(tokens)
            counts[os.fsdecode(path)] = (added, removed)
        changes = []
        tokens = iter(self.git(*DIFF, "--raw", "-z", renames, "--").split(b"\0"))
        for token in tokens:
            if not token:
                continue
            old, new, _, _, status = token.decode().lstrip(":").split(" ")
            origin = os.fsdecode(next(tokens)) if status[0] == "R" else None
            path = os.fsdecode(next(tokens))
            if status[0] not in "AMDR" or {old, new} & {"120000", "160000"}:
                raise BundleError(f"{self.name}: {path}: symlinks, submodules and type changes are not supported")
            added, removed = counts.get(path, (b"0", b"0"))
            item = {"path": path, "change": {"A": "added", "M": "modified", "D": "deleted", "R": "renamed"}[status[0]]}
            if origin:
                item["from"] = origin
            if added == b"-":
                item["binary"] = True
            else:
                item["added"], item["removed"] = int(added), int(removed)
            if status[0] in "MR" and old != new:
                item["mode"] = new
                if status[0] == "M" and not (item.get("binary") or item["added"] or item["removed"]):
                    item["change"] = "mode"
            elif status[0] == "A" and new == "100755":
                item["mode"] = new
            changes.append(item)
        return changes

    def check_paths(self):
        paths = [c["path"] for c in self.changes]
        for path in paths:
            try:
                path.encode("utf-8")
            except UnicodeEncodeError:
                raise BundleError(f"{self.name}: file names must be UTF-8: {path!r}") from None
            if unsafe(path):
                raise BundleError(f"{self.name}: path is not safe on every system: {path!r}")
        if len(paths) > MAX_FILES:
            raise BundleError(f"{self.name}: more than {MAX_FILES} files; split the change")
        if len(self.patch) > MAX_PATCH:
            raise BundleError(f"{self.name}: the patch is larger than 32 MiB; split the change")
        base = fields(self.git("ls-tree", "-r", "-z", "--name-only", self.base))
        known = {}
        for path in dict.fromkeys(base + paths):
            known.setdefault(path.casefold(), []).append(path)
        for path in paths:
            if len(known[path.casefold()]) > 1:
                raise BundleError(f"{self.name}: names differ only in letter case: {known[path.casefold()]}")
        touched = set(paths)
        for path in paths:
            parts = path.split("/")
            for i in range(1, len(parts)):
                if "/".join(parts[:i]) in touched:
                    raise BundleError(f"{self.name}: replacing a file with a folder is not supported: {path}")

    def apply_to_fresh_copy(self, folder, settings, patch_file):
        """Apply the finished patch to the baseline and compare the result as a Git tree."""
        folder.mkdir()
        env = dict(self.env, GIT_CEILING_DIRECTORIES=str(folder.parent))
        opts = options(settings)
        run(folder, ["init", "-q", "--template=", f"--object-format={self.format}"], env)
        run(folder, ["read-tree", self.base], env)
        base = fields(run(folder, ["ls-files", "-z"], env).stdout)
        attributes = [p for p in base if p.rsplit("/", 1)[-1] == ".gitattributes"]
        touched = {c["path"] for c in self.changes}
        for group in (attributes, [p for p in base if p in touched and p not in attributes]):
            if group:
                run(folder, [*opts, "checkout-index", "-q", "-z", "--stdin"], env, joined(group))
        apply = [*opts, "apply", "-p1"]
        run(folder, [*apply, "--check", str(patch_file)], env)
        if run(folder, [*apply, "-R", "--check", str(patch_file)], env, ok=None).returncode == 0:
            raise BundleError(f"{self.name}: the patch also applies in reverse to the baseline, so its direction is unclear")
        run(folder, [*apply, str(patch_file)], env)
        run(folder, [*apply, "-R", "--check", str(patch_file)], env)
        run(folder, [*opts, "update-index", "--add", "--remove", "-z", "--stdin"], env,
            joined(c["path"] for c in self.changes))
        tree = run(folder, ["write-tree"], env).stdout.decode().strip()
        if tree != self.final:
            changed = run(folder, ["diff", "--name-only", tree, self.final], env).stdout.decode("utf-8", "replace")
            raise BundleError(f"{self.name}: applying the patch gave different files: {' '.join(changed.split())}")

    def check_source(self, folder, patch_file):
        folder = Path(folder).resolve()
        env = clean_env(GIT_CEILING_DIRECTORIES=str(folder.parent))
        result = run(folder, ["apply", "--check", "-p1", str(patch_file)], env, ok=None)
        if result.returncode:
            raise BundleError(
                f"{self.name}: the patch does not apply to the current source, which may have changed: "
                + result.stderr.decode("utf-8", "replace").strip()
            )

    def copy_results(self, applied, target, warnings):
        """Copy the applied files and return the ones that are executable."""
        executable = set()
        total = 0
        for change in self.changes:
            if change["change"] == "deleted":
                continue
            path = change["path"]
            data = (applied / path).read_bytes()
            total += len(data)
            if len(data) > MAX_FILE or total > MAX_TOTAL:
                raise BundleError(f"{self.name}: changed files exceed 32 MiB each or 256 MiB in total: {path}")
            if data != (self.work / path).read_bytes():
                warnings.append(f"{self.name}: {path} has other line endings in the scratch copy than in a real checkout")
            out = target / path
            out.parent.mkdir(parents=True, exist_ok=True)
            out.write_bytes(data)
            if self.git("ls-tree", self.final, "--", f":(literal){path}").startswith(b"100755"):
                executable.add(out)
        return executable


def write_zip(staging, out, executable):
    names = sorted(p.relative_to(staging).as_posix() for p in staging.rglob("*") if p.is_file())
    names.sort(key=lambda n: (n != REPORT, "/" in n, n))
    partial = out.with_name(out.name + ".partial")
    try:
        with zipfile.ZipFile(partial, "w", zipfile.ZIP_DEFLATED) as archive:
            for name in names:
                path = staging / name
                info = zipfile.ZipInfo.from_file(path, name, strict_timestamps=False)
                info.compress_type = zipfile.ZIP_DEFLATED
                info.create_system = 3
                info.external_attr = (stat.S_IFREG | (0o755 if path in executable else 0o644)) << 16
                archive.writestr(info, path.read_bytes())
        with zipfile.ZipFile(partial) as archive:
            stored = archive.namelist()
            if stored != names or len({n.casefold() for n in stored}) != len(stored):
                raise BundleError("the ZIP has missing, repeated or colliding entries")
            for name in stored:
                if unsafe(name) or archive.read(name) != (staging / name).read_bytes():
                    raise BundleError(f"the ZIP entry is wrong or unsafe: {name}")
        os.replace(partial, out)
    finally:
        if partial.exists():
            partial.unlink()


def add_check(data, name, result, note=None):
    entry = {"name": name, "result": result}
    if note:
        entry["note"] = note
    data["checks"] = [entry] + [c for c in data["checks"] if not (isinstance(c, dict) and c.get("name") == name)]


def build(args, tmp):
    with open(args.report, "r", encoding="utf-8-sig") as stream:
        data = json.load(stream)
    if not isinstance(data, dict):
        raise BundleError("the report must be a JSON object")
    for key in ("repositories", "commits", "checks"):
        if not isinstance(data.setdefault(key, []), list):
            raise BundleError(f"report: {key} must be an array")
    folders = dict(args.repo)
    entries = [r for r in data["repositories"] if isinstance(r, dict)]
    if len(folders) != len(args.repo) or sorted(folders) != sorted(str(r.get("name")) for r in entries):
        raise BundleError("--repo names must be unique and match the report's repositories")
    sources = dict(args.source)
    if set(sources) - set(folders):
        raise BundleError("--source must name one of the repositories")

    staging = tmp / "staging"
    staging.mkdir()
    warnings, files, crlf_failures, executable = [], [], [], set()
    multi = len(entries) > 1
    for number, entry in enumerate(entries):
        name = entry["name"]
        patch_name = entry.setdefault("patch", f"{name}.patch")
        if unsafe(name) or "/" in name or unsafe(patch_name) or "/" in patch_name:
            raise BundleError(f"not usable as a file name: {name!r}, {patch_name!r}")
        if (staging / patch_name).exists():
            raise BundleError(f"two repositories use {patch_name}")
        scratch = tmp / str(number)
        repo = Repository(name, folders[name], patch_name, scratch)
        repo.collect()
        patch_file = staging / patch_name
        patch_file.write_bytes(repo.patch)
        repo.apply_to_fresh_copy(scratch / "applied", repo.settings, patch_file)
        other = "false" if repo.settings.get("core.autocrlf") == "true" else "true"
        try:
            repo.apply_to_fresh_copy(scratch / "crlf", dict(repo.settings, **{"core.autocrlf": other}), patch_file)
        except BundleError as error:
            crlf_failures.append(str(error))
        if name in sources:
            repo.check_source(sources[name], patch_file)
        executable |= repo.copy_results(scratch / "applied", staging / "changed-files" / (name if multi else ""), warnings)
        for item in repo.listed:
            files.append(dict(item, repo=name) if multi else item)

    if len(data["commits"]) == 1 and len(entries) == 1 and isinstance(data["commits"][0], dict):
        data["commits"][0].setdefault("patch", entries[0]["patch"])
    data["files"] = files
    data.setdefault("schema", 1)
    data.setdefault("generated", datetime.now().astimezone().isoformat(timespec="seconds"))
    if crlf_failures and not args.allow_crlf_failure:
        raise BundleError(
            "the patch fails with the other line ending setting (core.autocrlf). Fix it, or pass "
            "--allow-crlf-failure to record it in the report: " + "; ".join(crlf_failures)
        )
    if crlf_failures:
        add_check(data, CRLF_CHECK, "failed", "It only applies with the line ending settings it was made with.")
    else:
        add_check(data, CRLF_CHECK, "passed")
    add_check(data, APPLY_CHECK, "passed")

    scripts = [(render_report.DATABASE_FOLDER, file) for file in args.database]
    for folder, file in args.script:
        if folder in ("changed-files", render_report.DATABASE_FOLDER):
            raise BundleError(f"--script cannot use {folder}; use --database for database scripts")
        scripts.append((folder, file))
    for folder, script in ((folder, Path(file)) for folder, file in scripts):
        target = staging / folder / script.name
        if unsafe(folder) or "/" in folder or unsafe(script.name) or target.exists():
            raise BundleError(f"script name is unsafe or used twice: {folder}/{script.name}")
        content = script.read_bytes()
        if folder == render_report.DATABASE_FOLDER:
            for copy in (staging / "changed-files").rglob(script.name):
                if copy.read_bytes() != content:
                    raise BundleError(f"{script.name} differs from its copy in changed-files")
        target.parent.mkdir(exist_ok=True)
        target.write_bytes(content)

    html, result = render_report.render(data, staging)
    for warning in warnings + result.warnings:
        print(f"WARN  {warning}", file=sys.stderr)
    if result.errors:
        raise BundleError("report:\n  " + "\n  ".join(result.errors))
    (staging / REPORT).write_bytes(html.encode("utf-8"))

    out = Path(args.out).resolve()
    out.parent.mkdir(parents=True, exist_ok=True)
    write_zip(staging, out, executable)
    if args.report_copy:
        folder = Path(args.report_copy)
        folder.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(staging / REPORT, folder / REPORT)
    print(f"Wrote {out} ({out.stat().st_size:,} bytes)")
    for entry in entries:
        own = [f for f in files if not multi or f["repo"] == entry["name"]]
        print(f"  {entry['patch']}: {len(own)} file(s), +{sum(f.get('added', 0) for f in own)} -{sum(f.get('removed', 0) for f in own)}")
        for f in own:
            print(f"    {f['change']:<8} {f['path']}")


def main():
    render_report.use_utf8_output()
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("report", help="report data as JSON, without the file list")
    parser.add_argument("out", help="ZIP to write")
    parser.add_argument("--repo", nargs=2, action="append", required=True, metavar=("NAME", "WORKDIR"))
    parser.add_argument("--source", nargs=2, action="append", default=[], metavar=("NAME", "DIR"),
                        help="also check that the patch applies to this original, without changing it")
    parser.add_argument("--database", action="append", default=[], metavar="FILE",
                        help="add a database upgrade script to database-upgrades/")
    parser.add_argument("--script", nargs=2, action="append", default=[], metavar=("FOLDER", "FILE"),
                        help="add another script to run by hand, in a folder named after its purpose")
    parser.add_argument("--report-copy", metavar="DIR", help="also write __README.html to this folder")
    parser.add_argument("--allow-crlf-failure", action="store_true",
                        help="deliver a patch that fails with the other core.autocrlf setting and say so in the report")
    args = parser.parse_args()
    try:
        with tempfile.TemporaryDirectory(prefix="code-patcher-") as tmp:
            build(args, Path(tmp).resolve())
    except (BundleError, OSError, ValueError) as error:
        print(f"ERROR {error}", file=sys.stderr)
        print("No ZIP was written.", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
