# repo-entry-cache

A private repository that keeps what agents would otherwise search for, download or build again in every conversation. Every agent with read access can use it.

## Contents

| Path | What |
| --- | --- |
| `ENTRY.md` | Which repository belongs to which kind of task, and facts the code does not show. The first line says that it is for the repo-entry skill |
| `tools/<name>/` | A tool that is slow to build or cannot be downloaded in the sandbox, with a `README.md` that gives its source, version, system, checksum and how to start it |
| `scripts/` | Setup that is needed again and again |

Leave out folders nobody needs.

## Rules

- No passwords, keys, tokens or personal data, also in a private repository.
- No copies of other repositories or of their docs. They get old, and an agent would work with the old version. Link to them.
- Put a fact into `ENTRY.md` only when an agent would lose time or make a mistake without it and could not see it in the repository concerned.
- Keep `ENTRY.md` short enough to be read in every conversation, about 1,500 tokens. Put longer topics into a file of their own and link it.
- GitHub refuses files over 100 MB, and over 25 MB when they are uploaded in the browser. Pack and strip tools. Use a release for larger ones.
- A cached tool runs with the rights of the agent, so take it from its official source and record the checksum of the file.

## Changes

Agents change the cache only the way the user wants changes delivered. Suggest an addition at the end of a task when something took long and will be needed again, and a correction when a fact turned out wrong.

To set one up, collect the repositories the user works with, check each one instead of trusting older overviews, and write the map from what the task tables and agent instructions there say. The user creates the private repository.
