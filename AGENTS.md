# Repository instructions

Each skill is one folder under `skills/` that works on its own when copied elsewhere.

- `SKILL.md` holds the instructions. The `name` in its frontmatter matches the folder name.
- Scripts use the Python standard library only and never write to the repositories they read.
- Keep private project names, personal data, local paths and credentials out of every file, example and test.
- `code-patcher` and [Patch2Repo](https://github.com/flowden-dev/Patch2Repo) share the bundle layout and the `report-data` JSON inside `__README.html`. Additions must not break older readers. Change `schema` for anything that does.
- Update `metadata.version` in `SKILL.md` and `CHANGELOG.md` with every release.
- Run `python -m unittest discover -s tests` and `python scripts/package.py` before you deliver a change. Agents never commit to or publish this repository.
