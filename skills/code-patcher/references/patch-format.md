# Portable Git patch delivery

## Baseline and isolation

Use the exact current baseline selected for the task. Inspect affected paths and applicable `.gitattributes`, encoding/EOL settings, tracked status and file modes. For connected repositories, retrieve the full bytes at one pinned revision; partial search snippets are not a baseline.

Create an independent working copy and retain an untouched baseline outside the source. Copy only needed project files and metadata required for faithful behavior; do not carry credentials, hooks or executable Git configuration into the copy. Do not create a linked worktree or a shared index. Check source symlink/submodule boundaries before copying.

Use a separate scratch Git index to hold the baseline without creating a commit. One approach for ordinary files is:

1. Initialize Git in the disposable copy. Configure its EOL/encoding behavior to match the intended target. Preserve relevant attributes; inspect external filters before invoking Git on affected paths.
2. Stage the selected original baseline files **before** editing. Preserve originally tracked files even when ignore rules match them; do not blindly stage ignored secrets or unrelated untracked files.
3. Edit only the disposable working files. Mark each intended newly added file with `git add --intent-to-add -- <path>`. Do not stage final edits over the baseline index.
4. Run `scripts/build_bundle.py`. It covers everything under Diff format and Applicability and content checks except your own build and tests. Follow those sections by hand only when the script cannot be used, for example for several numbered patches in one repository.

Run commands with explicit working directories and argument arrays or proper shell quoting. Keep inherited Git environment/configuration from redirecting commands to the source or executing external diff/text-conversion/filter programs. Set file modes deliberately when the host cannot reproduce the target's mode semantics.

## Diff format

Use the equivalent of this command in the disposable copy; write its raw stdout to the `.patch` file:

```sh
git diff --binary --full-index --no-color --no-ext-diff --no-textconv \
  --no-renames --src-prefix=a/ --dst-prefix=b/ --unified=3 --
```

- Keep ordinary `diff --git a/path b/path` headers with repository-relative forward-slash paths. Use Git's own path quoting for spaces and Unicode. Keep new/deleted file modes, `/dev/null` markers, hunk counts and missing-final-newline markers intact.
- Use one final block per affected path, not a mail series or combined merge diff. Keep normal context; do not use zero-context patches. Do not force binary files to text; require real `GIT binary patch` payloads for binary changes.
- Preserve payload bytes. Do not decode/re-encode the entire patch as UTF-8 or normalize its line endings: source contents may use legacy encodings or CRLF even though diff headers are textual.
- Avoid incidental EOL or file-mode changes. When attributes intentionally normalize repository blobs, verify the actual applied working-tree result using the target settings rather than comparing normalized blobs to raw files.
- Default to ordinary files with modes `100644` or `100755`. Do not silently flatten symlinks, submodules or external-filter/LFS content into ordinary files. These require a separately agreed supported delivery route. Preserve unrelated such entries without touching them.
- Reject absolute paths, parent traversal, `.git` components, Windows-reserved names, trailing dots/spaces and case-colliding paths. Flag case-only renames and file-to-directory replacements as requiring a different supported operation; splitting them into misleading delete/add blocks does not make them portable.
- Use conservative per-patch limits: at most 2,000 file blocks and 32 MiB patch bytes; at most 32 MiB per affected before/after file; at most 256 MiB of affected file bytes and expanded binary payloads. Split oversized sets into numbered, independently checked parts where feasible. An oversized single file requires a different agreed delivery route, not truncation.
- Do not embed owner names, machine paths, repository URLs, account names or credentials in generated headers. Preserve legitimate existing source identifiers; do not anonymize code being patched.

## Applicability and content checks

On a **fresh independent baseline copy**, run both:

```sh
git apply --check -p1 /absolute/path/to/change.patch
git apply -p1 /absolute/path/to/change.patch
```

Use the same attributes and relevant Git settings as the intended target. For normalized text in repositories supporting Windows, also check the expected CRLF checkout where repository attributes permit it; never normalize binary or `-text` content. Verify each exit status. Reject a patch that requires `--reject`, whitespace repair, ignored context, unsafe paths or a three-way merge to apply to its claimed baseline. Do not use such options to mask a stale or malformed patch.

Before application, a reverse check should fail; after application, a reverse check should succeed. If both directions apply to the same state, resolve the ambiguity with sufficient context and a regenerated diff before delivery. Mode-only patches can remain ambiguous; agree on a supported manual mode-change route instead of adding unrelated content to force applicability. Use reverse **checks**, not automatic reversal.

Compare the applied result to the intended result for every affected path, including new and deleted paths, binary bytes, encodings, line endings, final newlines and modes. Confirm no unrelated paths changed. Build `changed-files` from this applied result so the manual copy and patch routes agree.

For multiple parts, validate the whole sequence from a fresh baseline and clearly identify its order. Do not reuse a previously patched or test-modified tree as evidence for the final artifact. Run the project's relevant build/tests on the resulting disposable tree; distinguish patch-application success from behavioral test success.

If the target platform or filter setup is unavailable, disclose the precise gap; do not claim cross-platform compatibility from a single-host test. If the supplied application exposes a parser/review interface, use it on disposable fixtures as an additional check without making that application a dependency of the skill.

## Build the bundle by hand

Only when `scripts/build_bundle.py` cannot be used:

1. Write the validated patch files to a staging folder and copy the applied files to `changed-files/<path>`, or to `changed-files/<repository>/<path>` with several repositories. Never put the repository name into paths inside a patch. Leave out deleted and unchanged files, placeholders and excerpts.
2. Fill in `files` and `generated` in the report data, add a check for patch applicability, and render with `scripts/render_report.py report.json <staging>/__README.html --bundle <staging>`.
3. Create the ZIP with file modes preserved. Reopen it and check the entries for absolute paths, parent traversal, duplicates and case collisions. Compare every entry with the staging folder byte for byte.
