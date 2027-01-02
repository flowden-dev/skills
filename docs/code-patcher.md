# code-patcher

code-patcher organizes your work with `.patch` files. The agent writes the code, and you apply and commit it yourself. Each patch comes with a short summary of what was done, what you still need to do, and commit messages ready to copy and paste.

The agent works in a scratch copy and never writes to your repository. You get one ZIP per task:

```text
__README.html                        report with to-dos and commit messages
shop-api.patch                       one Git patch per repository
changed-files/                       complete versions of the changed files
database-upgrades/                   SQL or migration scripts, only if a live database has to change
```

If a task needs another script that you run once, it gets a folder named after its purpose, for example `settings-migration/`. The to-do list says when to run it.

![The report: status, to-do list, commit message and a summary of the change](images/report.png)

## Use it

Ask for a change as usual. The agent picks the skill on its own when you want something changed in a project:

> Pending orders should expire after 30 minutes and release their stock.

A new repository comes as a patch too. Create an empty repository, without a README or license, and apply it there.

If it ever doesn't start, begin with "Use code-patcher". For a different format or direct edits, say so in your request.

The agent needs to be able to read the repository, for example as a ZIP upload, a local folder or a GitHub link. If a live database is involved, it asks which version you run.

## Apply the result

[FlowCodr](https://github.com/flowden-dev/FlowCodr) opens the ZIP directly on Windows. It finds the matching repository, shows every change side by side, and takes the commit message and to-do list from the report. You can then apply, commit and push with one click.

With plain Git, unpack the ZIP and run this in your repository:

```sh
git apply --check path/to/shop-api.patch
git apply path/to/shop-api.patch
```

Then copy the commit message from the report. If you prefer to copy files by hand, use `changed-files`. The report's file list names files to delete.

## What is checked

`build_bundle.py` creates the patch with Git and applies it to a fresh copy of the baseline before anything is packed. The result has to match the agent's edits, including binary files, deletions and file modes. It repeats this with the other line ending setting, because many Windows checkouts convert them. If your original files are available, it also checks that the patch still fits them. When a check fails, no ZIP is written.

Tests of your own project are up to the agent. The report lists what it ran, what failed and what it could not check.

## Limits

- Symlinks, submodules and renames that only change letter case are not supported.
- A patch can have up to 2,000 files and 32 MiB, and each file up to 32 MiB.
- The scripts need Git 2.32 or newer and Python 3.8 or newer.

The report also contains its data as JSON in the `report-data` script element, so other tools can read it. The fields are described in [SKILL.md](../skills/code-patcher/SKILL.md#fields).
