# script-builder

script-builder builds scripts with a guided console interface.

![A setup script built with script-builder](images/script-builder.png)

## What it does

- Guides through the setup with pages, choices and an overview. Nothing changes before you confirm.
- Shows every step, the time and the progress of downloads.
- Offers to try again, to keep the state or to undo the changes after an error.
- Can run again at any time without breaking what is already there.
- Keeps the way into a server open until the new one works.
- Has the agent run each script on a system close to the real one and tell you what it could not test.

Scripts use what the system already has, usually PowerShell on Windows and Bash on Linux. Without a terminal they print plain lines, and `-Yes` or `--yes` takes the defaults.

The full rules are in [SKILL.md](../skills/script-builder/SKILL.md). Extra files cover [Bash](../skills/script-builder/references/bash.md), [PowerShell](../skills/script-builder/references/powershell.md), [safety](../skills/script-builder/references/safety.md) and [testing](../skills/script-builder/references/testing.md).

## Use it

For a new script:

> Use script-builder. Make a setup script that installs this app on a fresh Debian server.

For an existing one:

> Use script-builder to rework `install.ps1`. Every option has to stay.

The skill is not meant for single commands or for scripts that nobody watches, such as CI jobs.

To change the look, edit `assets/ui.sh` and `assets/ui.ps1` in the skill's folder. Every new script starts with a copy of one of them.

## Use it with code-patcher

[code-patcher](code-patcher.md) delivers the script as a patch that you apply yourself:

> Use script-builder and code-patcher. Add a setup script to this project.
