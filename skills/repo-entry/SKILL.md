---
name: repo-entry
description: Optimizes working with repositories. ALWAYS load this skill first, before connecting, cloning or opening a Git repository, for every question about its code, docs or history and every fix, feature, review, refactoring, release or docs change, also when the user names only a project, a feature or a bug. Use alongside coding, patch-delivery and documentation skills. Not for general programming questions without a repository, or for creating a new one.
license: MIT
metadata:
  version: "1.0.0"
---

# Repo Entry

Quality comes before savings. A missed detail costs the user more than any amount of reading, so cut only what cannot change the result: loading the same thing twice, output nobody looks at, skills for work that never comes. Never use this skill as a reason to skip relevant code, callers, tests, contracts, docs or checks. When unsure whether something matters, read it.

## Start

| Task | Start |
| --- | --- |
| Question | Light: read `ENTRY.md`, then only the repository and files that a correct answer needs. Check the answer in the code, because docs can be outdated. Skip the patch skill and sections 3 to 5 |
| Change | Full: everything below. A question that becomes a change gets it from that moment |

**Requirements.** Turn the request into a short list of everything it asks for, small remarks included. Add what the user sends while you work.

**ENTRY.md.** It says which repository belongs to which kind of task and holds facts the code does not show. Look once, in this order, and take the first you find: a private repository of the user named `repo-entry-cache`, then a file named `ENTRY.md` in the project notes or the workspace. Ask for exactly these names instead of listing everything. The cache can also hold tools and setup scripts, so look there before you download or build one, and check its checksum. Without either, go on and don't mention it. Read [cache.md](references/cache.md) only to set up or change a cache.

**Questions.** Ask everything you can foresee now, in one go, and trigger every approval early, such as access to repositories and tools. Look ahead for it: read the places the task will touch and ask yourself where you would have to guess. Settle what is cheap to undo yourself.

## 1. Repositories

- Connect what the task needs, and another one as soon as the code points to it. If connecting returns long instructions each time and you need more than about five, let one helper agent connect them and clone them yourself.
- A change that crosses a boundary, such as a protocol, database procedure, file format, limit, setting or shared library, has another side. Search there for the old name and the old value, also written differently, such as 1500, 1_500 and 1,500. Find out how that side notices a change, for example by a version or by a field you remove. Its tests can stay green because they use recorded answers of the old kind, so try it against the new one. Programs already installed at users are another side too, so think about the order of the releases.
- Check size and default branch before cloning. Take the default branch unless the repository or the user says otherwise. Clone a very large repository partially (`--filter=blob:none --sparse`) and fetch heavy folders only when needed.
- Clone repositories you only look things up in outside the working and home folder, for example below `/tmp`. Some environments load the agent instructions of every clone they find there.
- Follow the agent instructions (`AGENTS.md`, `CLAUDE.md`) of each repository you change. In one you only look things up in, read them when its rules affect your work.
- If sources contradict each other, trust the code and tell the user.

## 2. Reading and skills

- Search first, then read the whole relevant section with its surroundings. A search hit alone hides conditions and exceptions. Open large docs, changelogs and source files by section.
- In a search across repositories, list the files first (`-l`), leave out data and generated files, then open the hits.
- Unfiltered output is the largest waste. Send test suites, checkers, builds and everything of unknown length to a file (`> /tmp/x.log 2>&1`), then read the summary and every error and warning. Count repeated ones of the same kind instead of printing them all.
- Don't read an unchanged file again while its content is still in the conversation. Keep searches through old chats and notes narrow.
- Load skills one at a time, each right before the work it covers: patch delivery before the first edit, a language skill before writing that language, a UI skill before UI work, the humanizer before text that is kept, such as docs, reports and commit messages. A chat reply doesn't need it. When the user names a skill, load it when its part begins, and leave it out if that part never comes.

## 3. Newest version

Note the starting commit. Compare it with the remote (`git ls-remote`) before the first edit, at sensible points in long work and right before delivery. If there is a newer one, move to it at once: save your work as a patch, update, apply it again. A patch that applies cleanly can still be wrong, so read what the new commits changed, look for new users of what you touched, repeat the affected checks and tell the user briefly.

If an earlier delivery of yours should be included, check that all of it arrived, deleted files too.

## 4. Time and interruptions

When the user says that they are leaving, going to sleep or that the task runs overnight, tell them right away that questions may still come. Use the first five minutes to look for open questions in every part of the task, the last one included. Then ask them, or say clearly that they can leave.

After that, never stop to wait for an answer, because hours would be lost. Choose the safest option that can be undone, write the decision down and go on. Prepare a part that truly needs the user as far as possible and finish everything else. Their absence permits nothing destructive, irreversible or outside the request.

For long work keep a short progress file outside the repository with requirements, decisions, state and next step, and save the work regularly as a patch. Read the file again after a restart or when the conversation was shortened.

## 5. Before delivery

1. Compare with the remote one last time.
2. Read the complete diff as if somebody else had written it. Look for missed callers, edge cases, the other side of a boundary, docs that are now wrong, and everything the repository's own rules want changed together.
3. Run the checks the repository asks for. Compare a failure with the unchanged version before you call it old.
4. Go through the requirements one by one.
5. Say what you decided, what was not tested, and which outdated or contradictory docs you came across. Don't shorten docs just to save tokens.
