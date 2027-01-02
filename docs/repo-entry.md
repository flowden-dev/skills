# repo-entry

repo-entry optimizes working with repositories. The agent reads everything that matters for the result and leaves out what doesn't, such as loading the same thing twice.

## What it does

- Starts light for a question and in full for a change.
- Turns the request into a list and checks the result against it.
- Connects the repositories a task needs and looks at the other side of a protocol, format, limit or shared library.
- Loads other skills when their part of the work begins.
- Compares with the remote during the work and moves to your new commits at once.
- Asks its questions at the start. When you leave or go to sleep, it says when you can go and doesn't wait for an answer after that.
- Keeps notes and patches of long work, so that an interruption costs little.
- Reads the complete diff before delivery and says what was not tested.

The full rules are in [SKILL.md](../skills/repo-entry/SKILL.md).

## Use it

Ask as usual. The agent picks the skill on its own for questions about a repository and for changes:

> Why does the export leave out archived orders?

> Raise the upload limit to 50 MB. I'm going to bed, I need it in the morning.

If it ever doesn't, start with "Use repo-entry".

## Your own cache

Agents start every conversation without knowing how your repositories belong together. A private repository named `repo-entry-cache` tells them. The skill works without one.

1. Create a private repository with the name `repo-entry-cache` in your account or organization.
2. Ask the agent for its content:

   > Use repo-entry. Set up my repo-entry-cache for these repositories.

3. Check the files, upload them and give your agent read access.

| Path | What |
| --- | --- |
| `ENTRY.md` | Which repository belongs to which task, and facts the code does not show |
| `tools/` | Tools that are slow to build or that the agent cannot download, with their source and checksum |
| `scripts/` | Setup that is needed again and again |

Keep passwords, keys and copies of other repositories out of it. If you don't want another repository, put `ENTRY.md` into the files of your project.

[cache.md](../skills/repo-entry/references/cache.md) has the rules for its content.

## Use it with other skills

[code-patcher](code-patcher.md) delivers the change, [repo-writer](repo-writer.md) keeps the docs correct. Both start on their own when their part begins.
