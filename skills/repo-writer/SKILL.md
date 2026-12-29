---
name: repo-writer
description: Create and maintain Git repositories to one professional standard. Covers README, documentation, headings, AGENTS.md and CLAUDE.md, .gitignore, .gitattributes, license, tests, CMake support, screenshots, and the GitHub description and topics. Use whenever a GitHub or other Git repository is created, published, edited, reworked or cleaned up. This includes code fixes and features in an existing repository, because its documentation and agent files must stay correct when the code changes. Also use for requests such as "write a README", "put this on GitHub" or "make this repo look professional", even when nobody says repository. Use alongside coding, review and patch-delivery skills. Do not use for questions about code or for reading a repository without changing it.
license: MIT
metadata:
  version: "1.0.0"
---

# Repo Writer

A visitor should know within seconds what the project is, what it can do and how to use it. An agent should find what it needs without reading everything. Both only work when the text is short, correct and in the right place, so treat a repository as technical documentation and never as a sales page.

This skill decides what belongs in the repository and how it reads. Other skills keep their jobs: coding skills write the code, patch-delivery skills hand over the result, design skills handle interfaces. If one of them has a different default for the README, docs or agent files, follow this skill.

## Choose the mode

| Task | What to do |
| --- | --- |
| Small edit: a fix, a feature or a text change in an existing repository | Follow "Small edits" below. Do not load the reference files unless one of their topics comes up |
| New repository | Read [readme.md](references/readme.md) and [repo-files.md](references/repo-files.md), then follow every section |
| Rework or cleanup of a whole repository | Same as new, plus "Existing agent files" in repo-files.md |

A repository that belongs to someone else, such as a fork or an upstream project, keeps its own conventions. Apply only the accuracy and safety rules there.

### Small edits

1. Make the change with the conventions the repository already has.
2. Search the README, docs, changelog and agent files for the names, options, commands, paths and defaults you changed. Correct every place that is now wrong. Add new text only when it passes the test in "What earns a mention". Most changes need no new text, and then the docs stay as they are.
3. Check the files you touched for broken links, secrets and private data.
4. Fix what your change caused. List other problems in one or two lines of your reply and leave them unfixed, so the diff stays easy to review. A leaked secret is the exception: report it first and clearly.

## Learn the project first

- Look at the project itself: entry point, features, build files, tests, supported platforms. The request that started it says what someone wanted. The code says what exists.
- Name the target group for yourself, such as end users, developers or server admins. It decides what counts as obvious. Skip what this group knows, and explain what it cannot know.
- Apply what you know about the user from memory, preferences and instructions when it affects the repository.
- When the user wants a topic, name or project kept out, follow that silently. Never write the rule itself into a file, a commit message or an example, because "do not mention X" reveals X.
- Ask only when a wrong guess is expensive: what may become public, who the project is for, or a decision that is hard to undo. Settle the rest yourself and say what you chose.

## Write the text

- Put the most important information first in the README, in each document and in each section.
- Describe the project for what it is. Adjectives from the request, such as stylish, professional or easy to use, are instructions to you and rarely belong in the text. "A tool to edit image files" works. "A stylish and professional tool to edit image files with ease" does not.
- Describe only what exists. Put planned features in a roadmap, and only when the user named them.
- Headings are an index. Use one to three plain words, such as Features, Install, Usage or Configuration. No commas, and no colon, dash or slogan to get around that. A comma usually means that the heading explains something the section should explain. If you believe that one is needed, look for the shorter name first.
- Prefer a table for options, a numbered list for steps and a code block for commands. Use a sentence for everything else.
- Give each fact one home and link to it from other places.
- Write in English unless the repository or the user uses another language.

Run every sentence of prose through the humanizer skill if one is installed (for example `humanizer:humanizer`, in embedded mode). It must leave commands, paths, code and names unchanged. In small edits, use it only on text you changed. If it is missing, recommend it once in your reply with the link https://github.com/blader/humanizer and continue with these rules: short sentences with one fact each, everyday words, no dashes as connectors, no "not just X but Y", no groups of three for rhythm, no bold labels on list items, no emojis, no closing line that repeats the point.

### What earns a mention

Keeping a repository updated means that nothing in it is wrong. It does not mean that every change gets a sentence. Before you add something, ask who would do something differently after reading it:

- README: someone who wants to use the project. New features, options, requirements and changed steps pass. Internal work does not, such as CI jobs, release automation, refactoring, tooling or file moves.
- `AGENTS.md`: an agent that would otherwise make a mistake. What it can read in the code, a workflow file or a build file stays out.
- Changelog: a user who updates.

If nobody would, leave it out of the repository and tell the user in your reply. For example, a workflow that now publishes releases by itself needs no text at all, because readers only see the release and agents can read the workflow file.

### Mentions of AI

Leave AI out of the README, docs, comments and commit messages, unless the project itself is about AI or the text needs it to make sense. That includes "generated with" footers and AI co-author lines, unless the user, the project or the environment requires them. Text that is specific to the project reads as the work of an experienced engineer. Generic text gives itself away, with or without a label.

Leaving it out is a style choice, so never claim the opposite. Do not write "made by hand", do not remove a disclosure that an employer, contest or project requires, and answer honestly when someone asks.

## Set up the files

| File | When |
| --- | --- |
| `README.md` | Always |
| `LICENSE` | Always. MIT unless the user or existing code says otherwise. The holder is the account or organization name, never a real name the user did not provide for this |
| `.gitignore` | Always, written for this project's tools |
| `.gitattributes` | When line endings, binary files or vendored code need it. That covers nearly every project used on Windows |
| `AGENTS.md` and `CLAUDE.md` | Always. `AGENTS.md` holds the rules and `CLAUDE.md` contains the line `@AGENTS.md` |
| `docs/` | When the README gets long or covers separate topics. Small projects keep everything in the README |
| Tests | For code projects with behavior worth testing. They must run with one documented command |
| CI | When there are tests or a build that can run on a hosted machine |
| `CHANGELOG.md` | Once there are releases |
| CMake files | For C and C++ code that builds on more than one platform. Add them in new projects. Ask first in existing ones, because two build systems have to be kept in sync |

Do not add empty standard files, such as a contributing guide nobody asked for. Each file has to help someone.

## Secrets and private data

Check this before anything is published, and again before you deliver.

- Look for keys, tokens, passwords, connection strings, internal hosts, private paths, customer data and personal information about the author. Check the code, configuration, examples, screenshots, file names and the Git history.
- A secret in the Git history stays readable after the file is deleted. Stop, tell the user which file and commit, and recommend replacing the key first. Rewriting history comes second and needs their approval.
- Replace real values in examples with obvious placeholders, and provide a file such as `.env.example` when the project needs configuration.
- Commit author names and email addresses become public too. Mention it when they contain personal data.
- If you are not sure whether something may become public, ask before it is online.

Do not commit, push, publish or create a remote repository unless the user asked for that step. Create new remote repositories as private unless the user said public.

## Check the result

Use the tools you already have, such as Git and text search. Do not add a check script to the repository for this.

- Every relative link, image and section link has a target, with the same upper and lower case as the file name.
- Headings follow the rules above, and the required files exist.
- `CLAUDE.md` contains the line `@AGENTS.md`.
- No tracked file is a secret, build output or something `.gitignore` excludes. `git ls-files -ci --exclude-standard` lists the last kind.
- `.gitignore` does not hide sources or assets by accident.
- Names the user wants kept out appear in no file, file name or commit.
- Before the first publication, search all commits for secrets and private data too, for example with `git log --all -p`. Look at the author addresses with `git log --all --format='%an <%ae>'`. Never print a secret you found in your reply.
- Every command from the README and docs works in a clean copy. If you could not test one, say so in your reply.

Then read the README once as the target group. After the first screen, is it clear what this is, what it does and how to start? Cut every sentence that would not be missed, starting with the ones you just added.

## Report to the user

Keep it short. Include only what applies:

- For a new repository, a GitHub description and topics in separate code blocks, ready to copy. For a rework, only when the current ones no longer fit.
- Every change to `AGENTS.md` or `CLAUDE.md`, with what was outdated.
- Decisions you made for them, such as the license.
- What is missing or untested, such as a screenshot or a platform you could not build on.
- Problems you saw and left alone.
