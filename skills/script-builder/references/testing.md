# Testing

- [Where](#where)
- [What](#what)
- [Pictures](#pictures)
- [Windows](#windows)
- [Report](#report)

## Where

Use the first one that is possible, and say which one it was:

1. A throwaway copy of the real system: same system, version and start state. A fresh virtual machine, or a server that can be deleted.
2. A container with the same system and version. Good for packages, files and most services. It cannot prove firewall, kernel, boot, remote access or, without systemd, services.
3. Your own workspace, if it is close enough, with folders and ports moved to a test place.
4. Only the interface, with steps that pretend.

A script that changes remote access, the firewall, rights or services needs level 1 before anybody relies on it. If you cannot do that, tell the user before they run it, and give them the steps for a test on a machine they can lose.

Stand-ins must answer like the real thing, also with an error, with nothing or too late.

## What

| Test | Must happen |
| --- | --- |
| Code check | `bash -n` and `shellcheck`, or PSScriptAnalyzer with `PSUseCompatibleSyntax` for the oldest PowerShell in use. No finding without a reason |
| Fresh system | Everything works, checked from outside: sign in, open the address, read the file |
| Second run | Same result, nothing doubled, own changes of the user still there |
| Changed by hand | One value changed between two runs is still there |
| A step fails | Real cause on the screen, script stops there, Try again works after the cause is gone |
| Error inside a step | Break a command on purpose. The step must fail, not turn green |
| Undo | After the first run the system is as before. After a failed second run the first installation still works. Compare files, services, users and rules |
| Cancel | Ctrl+C at a question and in a step: typed text is visible again, no program left, next run finishes the job |
| No rights | Asks for them, or stops with one clear line |
| No terminal | Plain lines, no waiting, right exit code. Without `--yes` it stops |
| No network, full disk, port in use | A clear cause instead of a strange error, when the script depends on it |
| Restart | Services come back by themselves |
| Remote access | Sign in over a new connection, old way closed, rescue timer works |

For a tiny script take the lines that apply. Never skip the second run and the error inside a step.

## Pictures

Look at every screen before you call it finished. `scripts/terminal.py` runs the script in a real terminal, presses keys and makes a PNG. It needs tmux, and Chrome or Chromium for the PNG.

Take pictures of each question, a wrong answer, the overview, a running step, a download, the error, the result and the text that stays after closing. Do it at 120 x 30 and 80 x 24, and check the error screen in the small one. Look for cut text, frames that do not close, lines that wrap, double information and text nobody needs.

## Windows

PowerShell on Linux runs most of a script and shows its screens. Set `ProgramFiles` and other missing variables to a test folder. It is a different version than the one built into Windows and does not prove administrator rights, services, tasks, the registry, the firewall or the old console.

GitHub has real Windows machines that are thrown away after the run and include the built-in PowerShell. Suggest them when a script changes rights, services or the firewall. Ask first, because private repositories use up Actions minutes and the user has to add and start the workflow.

Look up the current machine names and the current version of `actions/checkout`, and pick the Windows versions the script is for.

```yaml
name: Script test
on: workflow_dispatch
jobs:
  test:
    strategy:
      matrix:
        os: [WINDOWS_VERSIONS]
    runs-on: ${{ matrix.os }}
    timeout-minutes: 30
    steps:
      - uses: actions/checkout@VERSION
      - name: Fresh
        shell: powershell
        run: .\Setup.ps1 -Yes
      - name: Second run
        shell: powershell
        run: .\Setup.ps1 -Yes
```

Add steps that check the result from outside and one that undoes it. These machines run as administrator and have no window, so this tests the `-Yes` way only. The screens and the question for rights remain for a test by the user.

## Report

Tell the user in a few lines what ran where, what went wrong and was fixed, and what is untested. Never call something tested that only ran in a stand-in.
