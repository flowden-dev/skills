import importlib.util
import os
import re
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

SKILL = Path(__file__).resolve().parents[1] / "skills" / "script-builder"
LINUX = sys.platform.startswith("linux")
POWERSHELL = shutil.which("powershell" if os.name == "nt" else "pwsh")
sys.dont_write_bytecode = True

BASH_STEPS = r"""
first() { [[ -d $DIR/app ]] || { mkdir "$DIR/app"; undo rmdir -- "$DIR/app"; }; }
second() { backup "$DIR/it's.conf"; echo "$VALUE" >"$DIR/it's.conf"; backup "$DIR/app/new"; echo "$VALUE" >"$DIR/app/new"; }
third() { if [[ $MODE == fail ]]; then false; fi; echo reached; }
ui_start
if [[ $MODE == remove ]]; then step Remove run_undo; else step First first; step Second second; step Third third; fi
run_all Test && exit 0
[[ $MODE == fail ]] || exit 9
clear_steps
step Undo undo_last
run_steps Undo || exit 8
exit 5
"""

POWERSHELL_STEPS = r"""
function Get-SafeUndo([string]$Path, [string]$Programs) { $Path }
$Choice = @{ Dir = $env:SB_DIR; Value = $env:SB_VALUE; Mode = $env:SB_MODE }
Invoke-Script {
    if ($Choice.Mode -eq 'remove') { Add-Step 'Remove' { Invoke-Undo } }
    else {
        Add-Step 'First' {
            $app = Join-Path $Answers.Dir 'app'
            if (-not (Test-Path -LiteralPath $app)) { $null = New-Item -ItemType Directory -Path $app; Add-Undo "Remove-Item -LiteralPath '$app'" }
        }
        Add-Step 'Second' {
            foreach ($file in (Join-Path $Answers.Dir "it's.conf"), (Join-Path $Answers.Dir 'app/new')) { Backup-File $file; [IO.File]::WriteAllText($file, "$($Answers.Value)`n") }
        }
        Add-Step 'Third' {
            if ($Answers.Mode -eq 'fail') { Get-Item -LiteralPath (Join-Path $Answers.Dir 'missing') }
            Log 'reached'
        }
    }
    if ((Invoke-All 'Test' $Choice) -eq 'done') { return 0 }
    if ($Choice.Mode -ne 'fail') { return 9 }
    $UiSteps.Clear()
    Add-Step 'Undo' { Invoke-Undo -Last }
    if (-not (Invoke-Steps 'Undo')) { return 8 }
    return 5
}
"""


def template(guide, base):
    text = (SKILL / "references" / guide).read_text(encoding="utf-8")
    start = "#!/usr/bin/env bash" if base == "ui.sh" else "[CmdletBinding()]"
    block = next(b for b in re.findall(r"```\w+\n(.*?)```", text, re.S) if b.startswith(start))
    mark = f"# Insert assets/{base} here\n"
    assert mark in block
    return block.replace(mark, (SKILL / "assets" / base).read_text(encoding="utf-8"))


class Undo:
    """The same life of an installation for both bases: install, failed update, update, remove."""

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name).resolve()
        self.dir = self.root / "data dir"
        self.dir.mkdir()
        self.conf = self.dir / "it's.conf"
        self.conf.write_bytes(b"original\n")
        self.prepare()

    def state(self):
        files = (p for p in self.dir.rglob("*") if p.is_file())
        return {p.relative_to(self.dir).as_posix(): p.read_text().strip() for p in files if ".before-" not in p.name}

    def go(self, mode, value, code):
        done = self.start(mode, value)
        self.assertEqual(done.returncode, code, done.stdout + done.stderr)
        return done.stdout + done.stderr

    def test_life(self):
        self.go("fail", "one", 5)
        self.assertEqual(self.state(), {"it's.conf": "original"})
        self.assertFalse((self.dir / "app").exists())
        installed = {"it's.conf": "one", "app/new": "one"}
        self.go("install", "one", 0)
        self.assertEqual(self.state(), installed)
        self.assertNotIn("reached", self.go("fail", "two", 5))
        self.assertEqual(self.state(), installed, "undo of a failed update must keep the installation")
        self.go("install", "two", 0)
        self.go("install", "two", 0)
        self.assertEqual(self.state(), {"it's.conf": "two", "app/new": "two"})
        self.assertFalse(list(self.dir.rglob("*.before-run")))
        self.go("remove", "", 0)
        self.assertEqual(self.state(), {"it's.conf": "original"})
        self.assertEqual([p.name for p in self.dir.iterdir()], ["it's.conf"])
        self.assertFalse(list(self.root.glob("*.undo*")))


@unittest.skipUnless(LINUX, "needs Linux")
class BashTests(Undo, unittest.TestCase):
    def prepare(self):
        self.script = self.root / "test.sh"
        base = (SKILL / "assets" / "ui.sh").read_text(encoding="utf-8")
        self.script.write_text(f"#!/usr/bin/env bash\nset -uo pipefail\nNAME=Test LOG=$SB_LOG DIR=$SB_DIR VALUE=$SB_VALUE MODE=$SB_MODE\n{base}{BASH_STEPS}", encoding="utf-8")

    def start(self, mode, value):
        env = {**os.environ, "SB_LOG": str(self.root / "test.log"), "SB_DIR": str(self.dir), "SB_VALUE": value, "SB_MODE": mode}
        return subprocess.run(["bash", str(self.script)], env=env, capture_output=True, text=True, stdin=subprocess.DEVNULL, timeout=60)

    def test_foreign_undo_file(self):
        planted = self.root / "test.log.undo"
        planted.write_text("touch planted\n")
        planted.chmod(0o666)
        self.assertIn("can be changed by others", self.go("install", "one", 1))
        self.assertEqual(self.state(), {"it's.conf": "original"})

    def test_link(self):
        target = self.root / "real.conf"
        self.conf.rename(target)
        self.conf.symlink_to(target)
        self.go("fail", "one", 5)
        self.assertTrue(self.conf.is_symlink())
        self.assertEqual(target.read_text(), "original\n")

    def test_template(self):
        script = self.root / "template.sh"
        script.write_text(template("bash.md", "ui.sh"), encoding="utf-8")
        subprocess.run(["bash", "-n", str(script)], check=True)
        done = subprocess.run(["bash", str(script), "--wrong"], capture_output=True, text=True, stdin=subprocess.DEVNULL)
        self.assertEqual(done.returncode, 2)


@unittest.skipUnless(POWERSHELL, "needs PowerShell")
class PowerShellTests(Undo, unittest.TestCase):
    def prepare(self):
        self.script = self.root / "test.ps1"
        base = (SKILL / "assets" / "ui.ps1").read_text(encoding="utf-8")
        text = f"param([switch]$Yes)\n$AppName = 'Test'\n$AppLogo = @()\n$LogFile = $env:SB_LOG\n{base}{POWERSHELL_STEPS}"
        self.script.write_bytes(b"\xef\xbb\xbf" + text.replace("\n", "\r\n").encode("utf-8"))

    def run_file(self, script, **extra):
        command = [POWERSHELL, "-NoProfile", *(["-ExecutionPolicy", "Bypass"] if os.name == "nt" else []), "-File", str(script)]
        return subprocess.run(command, env={**os.environ, **extra}, capture_output=True, text=True, errors="replace", stdin=subprocess.DEVNULL, timeout=120)

    def start(self, mode, value):
        return self.run_file(self.script, SB_LOG=str(self.root / "test.log"), SB_DIR=str(self.dir), SB_VALUE=value, SB_MODE=mode)

    def test_template(self):
        script = self.root / "template.ps1"
        script.write_bytes(b"\xef\xbb\xbf" + template("powershell.md", "ui.ps1").encode("utf-8"))
        check = self.root / "check.ps1"
        check.write_text("$bad = $null; $null = [Management.Automation.Language.Parser]::ParseFile($env:SB_FILE, [ref]$null, [ref]$bad); $bad | ForEach-Object { $_.Message }; exit $bad.Count\n")
        done = self.run_file(check, SB_FILE=str(script))
        self.assertEqual(done.returncode, 0, done.stdout + done.stderr)


class LogoTests(unittest.TestCase):
    def test_logo(self):
        spec = importlib.util.spec_from_file_location("logo", SKILL / "scripts" / "logo.py")
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        rows = module.logo("Setup 1!")
        self.assertEqual(len(rows), 3)
        self.assertEqual(len({len(r) for r in rows}), 1)


if __name__ == "__main__":
    unittest.main()
