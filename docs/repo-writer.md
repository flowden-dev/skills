# repo-writer

repo-writer creates and maintains Git repositories.

## What it does

- Writes the README and docs as short technical documentation, with the most important information first.
- Adds `AGENTS.md`, `CLAUDE.md`, `.gitignore`, `.gitattributes`, a license, tests and CI where the project needs them.
- Suggests a GitHub description and topics to copy and paste.
- Looks for secrets, private paths and email addresses before anything is published.
- Updates the docs after a code change. Other problems are reported and not changed.

| Too much | Right |
| --- | --- |
| One tool, two functions | Functions |
| Configuration, options and defaults | Configuration |
| A stylish and professional tool to edit image files with ease | A tool to edit image files |

The agent does not commit or publish anything unless you ask for it. New repositories get the MIT license unless you name another one.

The full rules are in [SKILL.md](../skills/repo-writer/SKILL.md). Extra files cover the [README and docs](../skills/repo-writer/references/readme.md) and the [other repository files](../skills/repo-writer/references/repo-files.md).

## Use it

For a new repository:

> Use repo-writer. Set up this project as a GitHub repository.

For an existing one:

> Use repo-writer to rework this repository.

For changes to code, the agent should pick up the skill by itself. Mention it once if it does not.

repo-writer works best with [humanizer](https://github.com/blader/humanizer), which removes typical AI wording from the texts. It also works without it.

## Use it with code-patcher

[code-patcher](code-patcher.md) delivers the changes as a patch that you apply yourself:

> Use repo-writer and code-patcher. Rework the README and docs.
