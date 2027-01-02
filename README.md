# Skills

Skills for coding agents such as Claude and Codex. Each one is a folder with a `SKILL.md` that the agent reads when a task calls for it.

| Skill | What it does |
| --- | --- |
| [code-patcher](docs/code-patcher.md) | Organizes work with `.patch` files. Each patch comes with a short summary of what was done, what you still need to do, and commit messages ready to copy and paste |
| [cpp-coder](docs/cpp-coder.md) | Writes clean, well-organized C++ with a consistent style and a clear file structure. It also keeps comments to a minimum |
| [ui-designer](docs/ui-designer.md) | Designs interfaces for desktop apps |
| [repo-writer](docs/repo-writer.md) | Creates and maintains Git repositories |
| [script-builder](docs/script-builder.md) | Builds scripts with a guided console interface |
| [repo-entry](docs/repo-entry.md) | Optimizes working with repositories |

## Install

### Claude app

Download the ZIP of a skill, such as `code-patcher.zip`, from the [latest release](https://github.com/flowden-dev/skills/releases/latest) and upload it as a skill. Claude's help center [shows where](https://support.claude.com/en/articles/12512180). Code execution has to be turned on.

### Claude Code

```text
/plugin marketplace add flowden-dev/skills
/plugin install code-patcher@flowden-skills
/plugin install cpp-coder@flowden-skills
/plugin install ui-designer@flowden-skills
/plugin install repo-writer@flowden-skills
/plugin install script-builder@flowden-skills
/plugin install repo-entry@flowden-skills
```

### Codex and other agents

```sh
npx skills add flowden-dev/skills --skill code-patcher
npx skills add flowden-dev/skills --skill cpp-coder
npx skills add flowden-dev/skills --skill ui-designer
npx skills add flowden-dev/skills --skill repo-writer
npx skills add flowden-dev/skills --skill script-builder
npx skills add flowden-dev/skills --skill repo-entry
```

You can also copy a skill's folder from `skills/` into your agent's skills folder.

## Development

```sh
python -m unittest discover -s tests
python scripts/package.py
```

The tests need Python and Git. The second command checks each skill and packs it into `dist/`.

## License

[MIT](LICENSE)
