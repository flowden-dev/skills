---
name: code-patcher
description: 'Deliver code changes as a ZIP with validated Git .patch files, the complete changed files and a one-page HTML report with to-dos and copy-and-paste commit messages, plus live database upgrade scripts when needed. ALWAYS load this skill before the first edit in a project or repository, whether attached, uploaded, connected, already in the chat or newly created, even if the user only says "implement", "build", "fix", "add", "change", "update" or "go ahead" and mentions neither patches nor this skill, and also when a question, plan or review turns into a change. Covers new repositories, features, one-line fixes, follow-up changes and audit fixes, in code, scripts, configs, SQL and docs. A request for "a patch" means this ZIP. Never hand over a bare .patch file, loose files, a plain source ZIP or a pasted diff instead. Not for questions or reviews without changes, standalone snippets, or when the user asks for another format or direct edits. Use alongside applicable development and review skills.'
license: MIT
compatibility: Needs Git 2.32 or newer and Python 3.8 or newer. No packages or network access.
metadata:
  version: "1.3.0"
---

# Code Patcher

Use this skill as a delivery contract. Solve the requested problem with the relevant enabled tools, plugins and skills, follow repository conventions, and produce the bundle below. Do not impose a separate investigation method or install dependencies solely because this skill is active.

## When it applies

- Use it for every change to a project, whatever its size and whether or not the user names the skill or asks for a patch.
- A chat can start as a question, a plan or a review. Once the user says to implement something, this skill applies, even if nothing has been said about delivery.
- A new repository is delivered as a bundle too, because patch tools can't open a ZIP of plain source files. Use an empty folder as the baseline, mark every file with `git add --intent-to-add`, and write "empty repository" as `baseline`. Add a `required` to-do: create an empty repository with this name, without a README or license, and apply the patch there. After that delivery the project counts as existing, so every later change is a patch against the last version you delivered. Send a plain source ZIP only when the user asks for one or the patch limits are exceeded, and say so.
- Notes, prompts, repository rules and other skills that ask for "a patch" or "a .patch file" mean this bundle. A packaging command of the repository doesn't replace it. Put what that command makes into the bundle where it belongs.
- If you keep a task list or progress file, add this as its last step when you start: "Load code-patcher, build the ZIP with `build_bundle.py`, deliver it". Long work can push these instructions out of the conversation, and the step brings them back.
- It stays active for the whole conversation. A follow-up fix gets a complete new bundle with its own report, never only a patch or a pasted diff. If these instructions are no longer in context, read this file again before you deliver.
- If the user has not applied the previous bundle yet, deliver one cumulative bundle that replaces it. If that is unclear, compare with the current source when you can read it, and say in the reply which state the new bundle builds on.
- Skip it when nothing in a project changes, such as a question, a review without fixes or a standalone snippet, or when the user asks for another format or direct edits.

## Protect the source

- Treat every supplied repository, attached checkout and connected remote as read-only. Do not edit files, change permissions, stage, commit, stash, reset, clean, fetch into it, create branches or worktrees, push, open a pull request, or apply patches there. Do not change source Git metadata or configuration.
- Read source instructions, manifests, relevant code, tests, attributes and history as needed. Use `GIT_OPTIONAL_LOCKS=0` for local read-only Git commands; avoid commands or integrations that refresh or mutate the source implicitly.
- Make all edits and run builds, formatters, generators and tests only in an independent disposable copy outside the source. Give it separate Git metadata, caches and output paths. Never share writable files through hard links, follow source symlinks into another location, or reuse the source index. Use scratch indexing for patch generation; do not create commits in either source or scratch.
- Use connected repository tools only for reads. Resolve a branch to one immutable revision and retrieve files consistently at that revision. For an uploaded archive or dirty checkout, use its actual supplied bytes as the baseline, preserving existing local edits. Do not mix files from different revisions or substitute remembered code.
- Record the baseline internally. If the intended repository, revision or required file is unavailable or ambiguous, ask only for the missing information and continue independent work. Do not invent source context or claim compatibility with an unseen newer checkout.

## Prepare and verify the patch

Read [patch-format.md](references/patch-format.md) before setting up the scratch copy.

1. Create the disposable copy and stage the unedited baseline in its index before you edit anything. Then edit working files only. Mark each new file that belongs to the change with `git add --intent-to-add -- <path>`.
2. Preserve existing encodings, BOMs, line endings, file modes and final-newline state unless the change specifically requires otherwise. Respect the repository's attributes and lockfile/build conventions. Include every necessary new or generated tracked file, without unrelated formatting or local modifications.
3. Run the meaningful checks required by the change and applicable repository instructions in isolation. Do not add redundant tests just for packaging. Remove what they leave behind in the scratch copy.
4. Build the bundle with the script in Assemble the ZIP. It creates the patch with Git, applies it to a fresh copy of the baseline and compares the result with your edits. After a fix, run it again. Never edit a patch by hand or wrap it in Markdown.

Each repository gets its own cumulative patch. List the commit messages in application order, and add an attention item when the order matters across repositories. Use several numbered patches for one repository only when necessary; the script builds one per repository, so follow the manual steps in patch-format.md for that.

Do not label an untested operation as passed. If a required environment or check is unavailable, record the specific limitation as a `limitation` problem in the report and mention it in the final reply. If a patch fails applicability or has an unresolved compatibility problem, fix it or obtain the missing input before delivering it as ready.

## Handle database deployments

When work touches a database repository or deployable database behavior, establish whether an existing live database needs updating. Reuse reliable session context; if unknown, ask whether a live system exists and collect only the missing engine/version and current schema or migration state. Continue unrelated work while awaiting the answer.

Read [database-upgrades.md](references/database-upgrades.md) for changes to schemas, stored routines, views, triggers, events, permissions or persistent data. Supply an upgrade script for each affected live database. Do not substitute a fresh-install dump for an upgrade or assume the live schema equals the repository. If changes have no deployable database effect, do not manufacture an empty migration.

Deliver scripts for the user to execute; do not run them against a live system. Do not claim all unknown database states are covered.

## Assemble the ZIP

Write the report data first, as described in Write the operator report. Then build and verify everything with one command:

```sh
python3 scripts/build_bundle.py report.json <name>.zip --repo <repository> <scratch copy> --source <repository> <original>
```

- Repeat `--repo` for every repository. Its name must match the `repositories` entry in the report.
- `--source` checks, without writing, that the patch still applies to the original files. Use it whenever the original is available on disk. For a connected remote, compare the current branch revision with your baseline instead. If the source changed, establish the intended baseline before you deliver.
- `--database <file>` adds a database upgrade script to `database-upgrades`. Repeat it for each script.
- `--script <folder> <file>` adds any other script the operator has to run once. Name the folder after its purpose, such as `settings-migration`.
- `--report-copy <folder>` also writes `__README.html` next to the ZIP.
- The script fills in the file list, the time and two patch checks, renders the report and re-reads the finished ZIP. It writes nothing when a check fails. Fix every error and rerun. Read each warning and fix it unless it is clearly wrong for this task.
- Use `--allow-crlf-failure` only when the target never uses Windows line ending conversion, or after telling the operator why it cannot be fixed.

If Python or a supported Git is unavailable, build the same bundle by hand with the steps in patch-format.md.

The ZIP has these entries at its root, with unused ones left out:

```text
__README.html
<repository>.patch
changed-files/<repository-relative paths>
database-upgrades/<repository>-upgrade.sql
<purpose>/<script>
```

- Use short, descriptive, filesystem-safe filenames, and name the ZIP after the task. With several repositories, `changed-files` has one folder per repository. Use matching repository names consistently.
- `changed-files` holds the complete final version of every added, modified and renamed file. Deleted files are only listed in the report.
- `database-upgrades` is only for scripts that change a live database. Leave the folder out when the task has none.
- Include database upgrade scripts only when required. Use `.sql` for SQL engines and the deployment system's native migration format otherwise. Keep repository-owned migration files in the patch and `changed-files`. Any duplicate executable copy in `database-upgrades` must be byte-identical. Add a required to-do item that names the script, the target database and when to run it, with the script path in `command`. If the script ships through both routes, say in its `detail` to run only one of them.
- Add another script only when the operator has to run it once and it does not belong in the repository. Put it in a folder named after its purpose, never in `database-upgrades` or a vague folder such as `scripts`. Add a `required` or `recommended` to-do item that names the script, where to run it and when. Scripts that belong to the project go in the patch.
- Keep `.git`, unrelated source files, secrets, caches, build outputs, internal notes, test logs, extra reports and your own helper scripts out of the ZIP. Include actual source tests when they are part of the requested change.
- Save and expose the final ZIP using the environment's normal artifact-delivery mechanism. When the environment shows delivered files one by one, also deliver the `--report-copy` file beside the ZIP so the operator can read it without unpacking. Do not replace the ZIP with pasted diffs.
- Before you send anything, check that `build_bundle.py` made the ZIP and that the entries above are in it. Never add files to the finished ZIP by hand. Use `--database` or `--script` and build again. Patch tools take the commit message and the to-do list from `__README.html`. If you already sent a change in another form, build the bundle now and send it as the replacement.
- Keep the final chat reply short: link the ZIP, give the task status and the number of required actions in one line, and mention only limitations or deployment requirements the operator must know before opening the report.

## Write the operator report

The operator may handle hundreds of these tasks. Within a few seconds of opening the report they should know whether the task is done, what they still have to do, and be able to copy the commit message. The report is one self-contained `__README.html` built from the [HTML template](assets/__README.html). It makes no network requests and opens in dark mode unless the data says otherwise.

Do not write the HTML yourself. Write the report data as JSON outside the scratch copies and pass it to `build_bundle.py`. To render or check a report on its own, use `scripts/render_report.py report.json <staging>/__README.html --bundle <staging>`. If Python is unavailable, copy the template, replace the single `__REPORT_DATA__` token with the JSON (write every `<` as `\u003c`), and check the field rules below by hand.

The template handles all presentation. It shows a one-line header with the status and title, then To do, Commit message, What changed, Issues (only when there are any), Checks (one summary line plus anything that didn't pass) and a collapsed file list. Status colors, sort order, tab title and favicon come from the data. It also adds copy buttons (for a commit with a body: Header, Description and Copy all; for a one-line commit: a single Copy), number-key shortcuts that copy whole commit messages, checkboxes on to-do items that stay ticked, and a theme toggle. Your job is to put each fact in the right field at the right level, in as few words as possible.

### Fields

```json
{
  "schema": 1,
  "title": "Expire stale pending orders",
  "theme": "dark",
  "repositories": [{ "name": "shop-api", "baseline": "main @ 4f2c9a1", "patch": "shop-api.patch" }],
  "status": { "state": "done" },
  "attention": [{ "level": "required", "text": "Run `shop-api-upgrade.sql` on the live shop database before you deploy shop-api.", "detail": "Safe to run twice.", "command": "database-upgrades/shop-api-upgrade.sql" }],
  "summary": [{ "label": "shop-api", "text": "Orders stuck in `Pending` now expire after 30 minutes and release their stock." }],
  "problems": [{ "state": "limitation", "text": "The database script was tested on MariaDB 10.11 only. Your live version is unknown." }],
  "checks": [{ "name": "Unit tests (214)", "result": "passed" }],
  "commits": [{ "patch": "shop-api.patch", "message": "Expire pending orders after a timeout\n\nBody when needed." }]
}
```

Text fields show plain text. Wrap paths, identifiers and commands in backticks to render them as code. Markdown, HTML and line-leading bullets do not render. Leave optional fields out instead of filling them with empty strings.

- `title`: what the task is about, in one line of at most 70 characters, so the operator recognizes it among hundreds. It is the only header text, so make it specific ("Expire stuck orders and add checkout retry", not "Bug fix").
- `theme`: `dark` by default. Use `light` only when the user asks for it or the report is meant for printing. `accent` (optional hex color) changes buttons and labels only, never status colors.
- `repositories`: one entry per repository with `name`, `baseline` (branch and short commit, or a short description such as "uploaded archive") and `patch` (defaults to `<name>.patch`). The header shows the names; the baseline only appears inside the file list.
- `status.state`: `done` when the requested work and its required checks are complete, `incomplete` when part of it remains, `blocked` when nothing more can happen without the operator. For anything but `done`, `note` says in one line what remains or what you need from the operator; it appears under the header. For `done`, leave `note` out.
- `attention` (shown as To do): only what the operator must do or know beyond applying the patches and committing. Never list applying, committing or pushing itself. One action per item, starting with a verb and naming the exact file, target or order. `required` means skipping it breaks something or is unsafe; patch tools may stop and wait for it, so do not use it for advice. `recommended` is shown as optional. `info` becomes a short note without a checkbox: no action, but they should know it before deploying (a new default value, a changed behavior). Put anything they will paste, such as a command or script path, in `command`, never in `text`. Use `detail` for one short supporting line only when needed. Use an empty array when there is nothing to do.
- `summary` (shown as What changed): one to five items, one sentence each where possible. Describe the result the operator will notice, and the cause when it helps them judge the change. `label` names the repository or area when there are several. Skip step-by-step history, tool output and internal names the operator wouldn't recognize.
- `problems` (shown as Issues): material failures and unavailable checks. `open` means it still matters, `limitation` (shown as Not verified) means something could not be checked, `fixed` means it went wrong and was resolved. Say what happened and why in one or two sentences in `text`; use `resolution` only when the fix needs its own line. Actions go in `attention`, not here. Use an empty array when nothing went wrong; the section is then hidden.
- `checks`: the meaningful checks you ran or needed, named so a non-specialist understands them ("Unit tests (214)"). Each is `passed`, `failed` or `skipped`; every failure or skip needs a short `note` saying why. Never mark an untested operation as passed. `build_bundle.py` adds the patch checks itself.
- `files` and `generated` (ISO 8601 time with offset): leave them out, `build_bundle.py` fills them in. By hand, list every path with `change` set to `added`, `modified`, `deleted`, `renamed` (plus `from`) or `mode`, the `added` and `removed` counts from `git diff --numstat` or `binary: true`, `mode` as `100755` or `100644` when it changes, and `repo` when there are several repositories.
- `commits`: one entry per patch, in application order, with the exact `patch` filename and the exact `message`. Follow the repository's commit convention, or use a short imperative subject of at most 72 characters. Add a body after a blank line only when it explains something the subject can't. Write each body paragraph as one unbroken line and separate paragraphs with one blank line; never hard-wrap at 72 or any other width, because the operator pastes the body into Git clients that wrap it themselves. Only list items and trailers take one line each. The message holds only commit text: no labels, quotes, fences, commands or invented issue IDs.

### Writing the text

If a humanizer skill is available (for example `humanizer:humanizer`) and the user hasn't asked otherwise, use it in embedded mode on every prose field (`title`, `status.note`, attention `text` and `detail`, `summary`, problem `text` and `resolution`, check names and notes), on commit message bodies and on the final chat reply. Run it on the drafted JSON values before rendering. It must leave paths, commands, identifiers, numbers, inline code and the commit subject's convention unchanged.

With or without a humanizer skill, keep the report minimal: everyday words a tired reader understands at a glance, short sentences with one fact each, and nothing the operator doesn't need. Leave out preamble, filler, praise, closing summaries, jargon the operator wouldn't use, em or en dashes as connectors, bold or decorative emphasis, and any sentence that repeats what another part of the report already shows. Without a humanizer skill, apply these rules yourself and continue.

Write field contents in the user's language. The template's own labels stay in English.

If no change is necessary, explain that in chat instead of producing an empty patch bundle.
