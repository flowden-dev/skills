# Existing database upgrades

## Establish the deployment state

- Determine whether a live database exists using reliable session evidence; ask if unknown. For an existing system, establish the actual engine/version, target schema, migration level and definitions/data constraints relevant to the change. Distinguish MySQL from MariaDB. Reuse available read-only connectors or supplied schema exports before asking for information they already provide.
- Do not treat fresh-install SQL, seed files or repository migration history as proof of live state. When needed, request read-only version/schema/migration queries; never request credentials or a full sensitive data dump merely to discover structure.
- Ask for missing facts that change migration correctness, including conflict policy for existing customized values. Continue independent code work, but do not present an assumed migration as ready for an unknown deployment.
- Follow the existing migration framework and version ordering. Keep fresh-install definitions and upgrade paths consistent. Include a directly runnable standalone upgrade when the live SQL database needs one; do not create a second competing migration history or apply the same change twice.

## Preserve existing data and behavior

- Deliver an incremental upgrade for the known supported starting states. Preserve user data, stable IDs, local configuration, unrelated objects and grants. Avoid database/table recreation, `TRUNCATE`, unconditional reseeding and broad deletes or updates unless explicitly required by the requested change.
- Merge reference/seed data using stable unique keys and explicit column lists. Update only intended fields with an established conflict policy. Avoid `REPLACE`, destructive delete/reinsert patterns, blind `INSERT IGNORE`, or upserts that overwrite user-customized values. Detect duplicates or incompatible existing rows instead of guessing which to retain.
- Check for missing objects, existing but incompatible definitions, NULLs, duplicate keys, orphaned references, numeric overflow, truncation, charset/collation differences and dependent views/routines before relevant changes. Preserve indexes, foreign keys, triggers, defaults and auto-increment behavior deliberately.
- Make retries safe: either verify and skip exactly completed steps or stop clearly on an unsupported/partial state before further changes. Existence alone is not proof of a compatible definition. Do not repeat increments, payouts, inserts or other data effects on a rerun. Mark a migration complete only after verifying its postconditions.
- Order changes around dependencies and application compatibility. For long-running or incompatible changes, state the actual maintenance/concurrency requirement and backup/recovery action in concise script-header comments. Use engine-supported transactions and locks where appropriate; bound operations where size matters. Do not silently change global settings or bypass integrity checks.
- Keep all database writes inside the guarded execution path. Ensure failed preconditions or exceptions cannot fall through into later changes, even when the SQL client continues after an error. Restore changed session settings, release locks and clean up owned helper objects on both success and failure where the engine permits it.

## MySQL and MariaDB SQL delivery

- Produce a complete `.sql` file runnable in a normal SQL editor, such as HeidiSQL, without shell commands, ORM-only placeholders or external `SOURCE` files. Use supported syntax for the verified engine/version and quote identifiers correctly.
- Select and verify the intended schema explicitly; never guess a production schema. If the user must supply a target value, validate it before any persistent mutation and identify it in the header. Include concise supported-version, starting-state, execution-order and rerun behavior comments in the script itself.
- Use `DELIMITER` correctly for compound routines and restore the normal delimiter. Verify delimiter support in the intended client. Do not assume an earlier top-level `SIGNAL` prevents a client from executing later statements; gate every mutation through verified control flow.
- Account for implicit commits around DDL. Do not advertise a surrounding transaction as whole-script rollback protection. Preflight before destructive object replacement; design safe restart or recovery for partial completion and connection loss.
- Preserve stored-object `DEFINER`, `SQL SECURITY`, routine characteristics and required privileges intentionally. Check that relevant accounts and grants exist. Do not hardcode an administrator account, invent a definer, silently switch to invoker security, or grant global privileges to make deployment succeed. Retain routine-specific grants when replacement affects them.
- For temporary deployment routines/objects, use collision-resistant names, confirm ownership before removing anything, and handle leftovers from interrupted runs. Do not overwrite a user object just because its name resembles a helper name.

## Verify and package

- Test on disposable databases matching the supported engines/versions when available: normal upgrade, already-upgraded rerun, interrupted/partially completed state, and relevant conflicting/null/duplicate/boundary data. Verify preserved data, constraints, security semantics and application-facing results.
- Verify that precondition failures leave no unintended changes and that migration history remains accurate. Never test by applying to a connected live database.
- If only static checks are possible, identify the remaining deployment uncertainty as a `limitation` problem and in the final reply. Do not claim complete edge-case coverage or production safety for untested or unknown states.
- Put executable upgrades in `database-upgrades/` with the `--database` option of `scripts/build_bundle.py`. When they also belong in the repository, include identical files in the patch and `changed-files`. Add a required to-do item to the report that names the script and when to run it. Keep detailed preconditions and recovery steps in the script comments.
