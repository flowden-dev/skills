# Repository files

- [Agent files](#agent-files)
- [Existing agent files](#existing-agent-files)
- [.gitignore](#gitignore)
- [.gitattributes](#gitattributes)
- [License](#license)
- [Tests and CI](#tests-and-ci)
- [CMake](#cmake)
- [Changelog](#changelog)

## Agent files

`AGENTS.md` is the single source for Codex and other ChatGPT tools and for Claude. `CLAUDE.md` contains this line, so Claude Code loads the same rules in every version:

```text
@AGENTS.md
```

A sentence such as "Read AGENTS.md" is weaker, because the agent has to decide to open the file. Do not use a symlink, since Git on Windows often checks it out as a plain text file.

The file loads in every session and costs tokens each time. Include only what an agent would otherwise have to search for or would get wrong:

```markdown
# Repository instructions

Command line tool that backs up game servers. Python 3.11, no dependencies.

## Map

- `backup/cli.py`: entry point and arguments
- `backup/targets/`: one file per storage target
- `docs/configuration.md`: every option with its default

## Commands

- Test: `python -m unittest discover -s tests`
- Package: `python scripts/package.py`

## Rules

- A new option needs a default in `backup/config.py` and a row in `docs/configuration.md`.
- Archives from older versions must stay readable.
```

- Aim for less than 60 lines and stay below 200. Codex stops reading instruction files at 32 KiB in total by default.
- Point to files and do not copy their content. A copy costs tokens and gets outdated.
- Leave out what the code or a linter already makes clear, and general advice such as "write clean code".
- Write neutral project rules that a new team member could follow too.
- In a large repository, put rules for one area into an `AGENTS.md` inside that folder. Add a `CLAUDE.md` with `@AGENTS.md` next to it.
- Never put private rules, local paths or credentials in these files.

Agents also save tokens when the repository itself is easy to search: folders named by purpose, files with one topic, and headings with the words people look for.

## Existing agent files

When you rework a repository or change something these files describe, check every statement against the current state:

- Do the paths, commands, versions and names exist? Run the commands.
- Does the code follow each rule? If not, find out which side is outdated. Ask when it is unclear, because the code may be the part that is wrong.
- Is the same rule in both files, or do they contradict each other? Merge shared rules into `AGENTS.md` and keep rules that only concern Claude below the import in `CLAUDE.md`.

Correct what is clearly outdated and tell the user what you changed and why. Never remove or weaken a rule without saying so.

## .gitignore

Write it for the tools this project uses. The templates at https://github.com/github/gitignore are a good start, but delete what does not apply and check the rest, because broad patterns hide source files:

| Pattern | What it can hide |
| --- | --- |
| `[Ll]og/`, `lib/`, `[Bb]in/` | Source folders with these names |
| `*.lib`, `*.dll` | Libraries that ship with the project |
| `[Rr]elease/`, `build/` | Release or build scripts |
| `*.exe`, `*.zip` | Test files and bundled tools |

- Anchor a pattern to its place when possible, such as `/build/`.
- Cover build output, caches, dependencies, local editor files, logs, local databases and secret files such as `.env`. Keep `.env.example` tracked with `!.env.example`.
- Commit lock files for applications.
- A file that is already tracked stays tracked when you add a pattern. It also needs `git rm --cached`, which deletes the file for others on their next pull. Mention that.
- Check with `git status --ignored` and `git check-ignore -v <path>`. After a clean clone, the project must still build.

## .gitattributes

A starting point:

```gitattributes
* text=auto
*.sh text eol=lf
*.bat text eol=crlf
*.cmd text eol=crlf
*.png binary
```

- Add only file types the project has or will soon get.
- Shell scripts fail on Linux with Windows line endings, so they need `eol=lf`.
- Git treats UTF-16 files, such as some Windows `.rc` files, as binary. To get readable diffs, use `working-tree-encoding=UTF-16LE-BOM`, but only for files that really have that encoding.
- Files whose exact bytes matter, such as test fixtures and `.patch` files, need `-text`.
- Mark bundled third-party code with `linguist-vendored`, so GitHub's language statistics show the project's own code.
- Use Git LFS only after asking, because everyone who clones the repository needs it installed.
- New rules in an existing repository can change the line endings of many files. Keep that in a separate commit and tell the user before you do it.

## License

Use MIT when nothing else is specified. Check first:

- Existing licenses in the repository stay. Only the copyright holder can change them.
- Copied or bundled code can require another license or a notice. GPL code is the common case. Tell the user before you choose.
- Use the current year and the account or organization name as the holder. Ask if you do not know it.
- When the user wants no license, leave the file out and mention once that others then have no general permission to use the code.

## Tests and CI

- Test what users rely on. A few tests for real behavior are better than many for trivial code.
- One command runs everything, and it is in the README under Development and in `AGENTS.md`.
- Do not invent tests for a project with nothing to test, such as a pure text repository.
- Keep helper scripts in `scripts/` or `tools/`, each with a clear name and a purpose for other people. Throwaway scripts stay out.

For CI, keep one small workflow that runs the same commands as the docs. Set `permissions: contents: read`, a timeout and fixed action versions. Use only the platforms the project supports, since Windows and macOS runners use up more of the included minutes in private repositories. Add a status badge only when the workflow really runs.

## CMake

For C and C++ projects made in Visual Studio:

| Code | Build files |
| --- | --- |
| Uses Windows APIs throughout | Visual Studio only |
| Platform independent, or with small separate platform parts | Visual Studio and CMake |
| Already has CMake | Keep it as it is and do not add a solution next to it |

- Both must build the same targets with the same language standard, definitions and source files.
- Add `CMakePresets.json` when it makes the documented commands shorter.
- Build on each platform you claim to support. If you only built on Linux, tell the user that Windows is untested, and the other way round.
- Add a rule to `AGENTS.md`: new source files go into both the project file and `CMakeLists.txt`.

## Changelog

Start `CHANGELOG.md` with the first release. Newest version on top, then what changed for users in short lines. Leave out internal cleanup. State clearly when something breaks existing setups and what to do about it.
