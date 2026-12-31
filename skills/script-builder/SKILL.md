---
name: script-builder
description: Build scripts with a guided console interface. Use whenever a script is written or changed that a person starts, such as an installer, a server or VPS setup, an update, backup, repair or removal script, in Bash, PowerShell or another language, even if the user only says "make me a script". Not for single commands or short command chains that the user runs by hand, and not for helper scripts, build steps or CI jobs that nobody watches.
license: MIT
metadata:
  version: "1.0.0"
---

# Script builder

A script from this skill looks like the setup of a professional product, says only what matters and never leaves a computer half changed or locked. Scripts that worked but were hard to read, and scripts that closed their own way in, are the two faults this skill prevents.

Priority: the user's request, then the look and rules a project already has, then this skill.

## 1. Fit

| Job | What to do |
| --- | --- |
| One command or a short chain | No script. Give the command |
| Runs unwatched: CI, cron, build step, your own helper | Only section 4 and plain output. No interface |
| Up to four steps, few or no questions | The base from section 3 without pages |
| More steps, choices, changes to a system | The base with pages, overview and undo |

## 2. Before writing

Find out, from the chat, the project and the system itself, before you ask:

- **Where it runs.** Every system and version the script may be used on, fresh or in use, over SSH or on a desktop.
- **Which language fits.** Prefer what these systems already have, so the script starts without an installation. Check which version that is and write for the oldest one in use. This is usually Bash on Linux and the built-in PowerShell on Windows. Choose something else when the project or the systems call for it.
- **What rights it needs**, and for which steps. Ask for them at the start and only when needed.
- **What it changes** and how each change is taken back.
- **What can lock somebody out:** SSH, firewall, remote desktop, VPN, users, groups, rights, passwords. If there is anything, read `references/safety.md` first.
- **What the user must decide.** Everything else gets a sensible default. Read real values from the system instead of asking for them.

Ask only what changes the script. Look up versions, package names and download addresses instead of writing them from memory. Version numbers in this skill and its guides can be out of date, so check them too.

## 3. Build

Start from the finished base. It holds the look, keys, progress, error screen, log, undo and the plain mode, and is tested. Copy it into the script unchanged and write only the steps and questions yourself.

| System | Base | Guide with template |
| --- | --- | --- |
| Linux | `assets/ui.sh` | `references/bash.md` |
| Windows | `assets/ui.ps1` and `assets/start.cmd` | `references/powershell.md` |

Read the guide before you write. Make the header with `python scripts/logo.py WORD`, one word of about ten letters from A to Z.

The script needs no extra program for its looks, so it also runs on an empty server. For another language, keep the same screens, colors and rules, and take the values from the base.

### Look

These choices come from side by side comparisons of full windows. Do not swap them for your own taste.

| Element | Style |
| --- | --- |
| Header | Big cyan letters, centered, nothing beside them. In a small window the name in one line |
| Width | Full window with a small margin |
| Sections | Thin gray frame with the title in it |
| Setup pages | List at the left with checks for finished pages |
| Question | Cyan frame that pulses while the script waits |
| Selected entry | Cyan row |
| Text field | Framed, default in gray, fault in red below |
| Hotkeys | One gray bar below the question, cyan keys, three at most |
| Before the start | Overview of the choices with two buttons |
| Steps | All visible from the start, current one highlighted, time at the right edge |
| Output of programs | Last three lines below the current step, the rest in the log |
| Progress | Solid bar at the top from five steps on, a bar with size, speed and time left for downloads |
| Error | Red frame with cause, last lines, log and three choices: try again, keep, undo |
| End | Green bar, then the few facts the user needs. Enter closes |
| Danger | Overview of what is lost, Cancel selected |

- Normal text keeps the color of the terminal. Cyan marks what is active and values, green what worked, amber what needs attention, red only errors. No other colors.
- Show the time left only when it is known. Otherwise show the time that has passed.

### Text

- Every line must earn its place. No greeting, no intro, no explanation of what is visible anyway, no "successfully".
- Step names are nouns of one to three words, such as `Certificate`. Questions are one short sentence.
- A cause says what is wrong in a few words, such as `Port 80 is used by apache2`. A fault in an answer shows a right example.
- Results name address, folder, log and the next command, not what the script did.
- No semicolons in texts. Load the humanizer skill for texts if it is installed.

## 4. Behave

- **Nothing changes before the yes.** Checks and questions come first. Check everything that can be known early: rights, version, space, ports, network, a second copy running.
- **A second run is safe.** Each step looks first and changes only what is missing. It keeps existing settings, keys and access. A run after a crash finishes the job.
- **Order:** create, then set rights, then start and check, then close old ways in.
- **A step ends when its result is there**, not when the command returns. Check the service, the port or the file.
- **Every change has a way back** that is noted right after the change. Back up a file before its first change.
- **An error stops.** Never hide one with `|| true` or an empty `catch` unless it is expected, and then say why in a comment.
- **Already installed?** Offer Update, Repair and Remove.
- **Without a terminal** the script prints plain lines and never waits. `--yes` or `-Yes` takes the defaults, and dangerous choices stay off.
- Secrets never go into the log, the command line or the result. Write them into a file only its owner can read and show the path.
- Downloads have a fixed version and a checksum, or a signature that is checked.

For servers, services, users, firewalls and remote access follow `references/safety.md`.

## 5. Test

A script is not finished until it ran. Follow `references/testing.md`: check the code, run it on a system as close to the real one as you can get, look at a picture of every screen, then run it again, break it, cancel it and undo it. Use `scripts/terminal.py` for the pictures.

Never run a setup against a computer or server that somebody uses to test it.

## 6. Deliver

- For a script on its own on Windows, send a ZIP with `Name.cmd` and `Name.ps1`. The `.cmd` is `assets/start.cmd` under the same name, so a double-click works. On Linux send one `.sh` file.
- In an existing project, its rules and a patch-delivery skill such as code-patcher decide how the change is handed over. Follow that format and send no second ZIP. The rest of this section still applies, and what was tested goes into its report.
- When scripts go into a repository, keep `.sh` files executable with LF line endings and `.cmd` files with CRLF. Set this in `.gitattributes` if it is missing. The BOM of a `.ps1` file has to survive.
- Say how to start it in one line, show a picture of the main screens, and list what was tested where. Name what you could not test, such as the real system. For scripts that touch access, say what the way back is.

When the user corrects something, find the rule behind it. A look changes in both bases, behavior in this file. If the skill lacks the rule, offer to add it.
