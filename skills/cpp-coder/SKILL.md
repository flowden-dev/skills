---
name: cpp-coder
description: Write clean, well-organized C++ with a consistent style and a clear file structure. Keeps comments to a minimum and preserves behavior when formatting or restructuring. Use whenever producing or modifying C++ code, including features, fixes, refactors, existing-code cleanup, ordering, headers, implementations, templates, tests, and answer snippets. Check member names, logical block spacing, wrapping, tab-aligned columns, compact one-liners and prominent exits. Harmonize mostly matching projects, ask before converting a differently styled project, and use justified branch hints when supported. Apply alongside review and patch-delivery skills. Use for C++ project setup, file placement, project documentation, agent instructions, and decisions about reorganizing a growing project.
license: MIT
metadata:
  version: "1.0.0"
---

# C++ Coder

Produce simple, correct C++ that is easy to scan and review. Generate new code and harmonize existing first-party code, including tests, using the scope and preservation rules below. Balance horizontal and vertical readability: neither expand every construct nor compress every statement. Treat purposeful compact forms, wrapped expressions, and aligned columns as parts of one consistent style.

## Establish the context

1. Read applicable instructions, formatter configuration, the relevant declaration and implementation, and nearby callers. Establish the supported C++ standard for each target, build constraints, ownership model, and error-handling convention.
2. Assess the prevailing style from representative first-party headers and implementations across the relevant project or independently governed component. Compare indentation, braces, naming, include groups, and function organization. Do not judge the project from one outlier or a line count dominated by vendor/generated files.
3. Honor explicit user instructions, mandatory project constraints, and comments that require a particular style or layout to persist. Use user-identified examples and history when available. Do not treat generated contributions, vendor code, decompiled evidence, or every recent edit as style authorities. Do not claim to identify AI authorship from appearance or commit authorship alone.

For standalone code, use these defaults without requesting a repository. State an assumed language version only when it materially affects the solution. Do not create extra files for a request that only needs a snippet.

For project setup, new file placement, changes to project guidance, or a proposed reorganization, read [references/project-structure.md](references/project-structure.md). Place new work with its owner. Get the user's approval before reorganizing existing files unless they already requested those moves. Document new user-facing behavior and update affected instructions alongside the code.

Before writing or reformatting C++, read [references/formatting.md](references/formatting.md) once per task. It defines the compact/multiline choices and visual grouping that a generic formatter cannot decide reliably. Read [references/examples.md](references/examples.md) for paired files, restructuring, and serialization. The examples are generic, not dependencies or required abstractions.

## Choose the formatting scope

| Existing project style | Action |
| --- | --- |
| Mostly follows this skill, with inconsistent areas or files | Automatically harmonize encountered first-party code within the task scope. Do not ask for routine cleanup or preserve an outlier merely because that file is internally consistent. |
| Coherently follows a different style | Ask once whether to convert existing code to this style before applying a conversion. Explain the affected scope. Merely invoking the skill is not consent to restyle a differently styled project. |
| Mixed, with no clear prevailing style or authoritative direction | Ask which style to apply before broad normalization. Continue independent work in the established local style while that decision is pending. |
| User already explicitly requested conversion to this style | Proceed within the authorized scope without asking again. |
| New standalone code | Apply these defaults without asking. |

- For ordinary implementation work, harmonize the affected files as complete units and their necessary declaration/implementation counterparts, not just the lines containing the functional change. Repair actual ordering, spacing, include grouping, comments, and layout inconsistencies. Preserve existing layout that already satisfies the contextual rules below. Do not treat every compact block, two-line guard, or intentional line break as an inconsistency.
- For an explicit module-wide or project-wide cleanup, cover all first-party C++ in that requested scope, including tests. Reading a distant file for context does not by itself expand a small task into a repository-wide rewrite. State the actual coverage and any remaining exceptions.
- Preserve user-specified exceptions, governed subcomponents, vendor files, reproducibly generated files marked not to edit, required layouts, and protected regions such as `clang-format off/on` or comments saying to retain a style. Apply each exception only to its stated region. Do not delete a preservation marker to enable formatting. Ordinary first-party AI-authored code remains eligible for harmonization.
- In a differently styled project, continue requested functional work in its existing style while conversion is undecided or declined. Do not silently introduce a third style. Once the user chooses conversion, apply it consistently within the agreed scope.
- Use formatting tools only with reviewed settings that implement these rules and respect protected regions. Preview a representative sample and inspect the full diff for unwanted expansion, flattening, lost alignment, or shifted includes. Correct those results before delivery. Do not blindly apply a generic preset or let a column-limit setting overrule the examples.

## Preserve behavior when restructuring

- Treat style cleanup as behavior-preserving work. Retain algorithms, conditions, evaluation order, side effects, return values, exceptions, synchronization, and resource lifetimes. Keep requested functional changes distinguishable from cleanup during review.
- Reorder ordinary out-of-line definitions to match declarations only where dependencies permit. Preserve name lookup, overload visibility, preprocessor regions, and initialization order. Do not reorder data members, bases, virtual declarations, or global/static registrations for appearance.
- Keep macros, continuation backslashes, string/raw-string contents, semantic tool directives, and required comments intact. Preserve include configuration dependencies and any use of line locations as a functional contract. Braces and helper extraction must retain scope, dangling-else association, cleanup timing, and lock lifetimes.
- Preserve public/external names, signatures, calling conventions, linkage, ABI, serialized layouts, and constants' values. Normalize in-scope implementation names when their references can be resolved safely. Do not move definitions across translation units or between headers and sources merely to tidy the layout.
- Do not silently add `noexcept`, change types, alter initialization forms, replace algorithms, or fix unrelated logic under a formatting request. One conversion is part of this style and allowed while harmonizing: removing a redundant `const` from a local under the rule in [Naming and types](#naming-and-types). Keep that `const` if the variable is used in a constant expression or its removal changes overload resolution or a deduced type. Treat deeper refactors as justified changes requiring their own correctness checks. Branch hints are allowed under the dedicated rules below unless the user requested whitespace-only changes.
- When a transformation's equivalence is uncertain, keep that construct intact, format the safe surrounding code, and explain the specific limitation. Compilation alone or a whitespace-insensitive diff does not prove behavioral equivalence.

## Layout and whitespace

### Choose shape by complexity and purpose

- Use tabs for nesting. Use Allman braces when a block needs multiple lines, not as a reason to expand a readable one-line block. Retain other indentation under the project-style decision or an explicit preservation exception.
- Keep a short single-return lambda inline, including the enclosing algorithm call when its complete line is comparable to the compact examples. Do not break before a tiny lambda merely because calls are nested or a formatter prefers a lower column limit. Keep a short lambda with one simple `if`, a trivial accessor, a small helper, or a forwarding overload compact. This includes out-of-line definitions such as `bool Token::Generate(std::string& Out) { return RandomId(Out); }`. Judge the complete signature and body: one return containing nested conditions or a long conversion chain still merits a multiline function. Only when an enclosing call is substantially wider or more complex, wrap its arguments while keeping the short lambda intact and avoiding an isolated closing argument below it.
- Keep routine short guards inline: `if (!Buffer) return false;`. A destructor whose whole job is one guarded release fits on one line, e.g. `~Trace() { if (m_File) std::fclose(m_File); }`. Keep a familiar log, disconnect and return sequence compact when it reads as one operation. Expand substantial operations, nested decisions, or genuinely unwieldy lines. Preserve every check, log argument, cleanup action, and their order.
- Keep an important loop `continue`, `break`, or completion `return` on the line below its condition when that makes the loop's decisions visible. Preserve this deliberate emphasis even when it could fit on one line. Do not collapse all single-statement guards by rule.
- Keep a short `for` with one straightforward action on one line when it fits the surrounding logical block. Keep setup such as `resize()` beside the loop it prepares. Expand loops with substantial or multiple operations.
- Format each `try` and each `catch` independently. A short return or simple conditional can stay inline. Expand a body with several meaningful operations or `if/else` logic, while retaining a short adjoining `catch (...) { return false; }`. Leave an empty catch without a note unless its reason passes the comment test. Preserve either existing rationale form: `catch (...) { /* reason */ }` or `catch (...) { } // reason`. Use exactly one space inside empty braces, never `{  }`, and one space before an isolated trailing comment.
- Keep a namespace containing exactly one short forward declaration inline: `namespace Parser { struct State; }`. Use multiple lines for multiple declarations. Start the first declaration directly below a namespace's `{` and put its `}` directly below the last one, with no blank line at either end. This covers nested and unnamed namespaces. Keep one blank line between sibling declarations as usual, and between an opening brace and a preprocessor conditional that begins the body. Class padding is separate and described below. Keep a short template/class heading together: `template<typename T> class Holder`. Wrap longer parameter lists, constraints, and headings when useful.
- Keep readable signatures, straightforward formatting calls, and cohesive guards on one line, even with several arguments. If a write and its short-write check read as one condition, keep them together and put the fallback action on the next indented line when needed. Remove arbitrary wraps that strand a final argument. Wrap genuinely unwieldy expressions and preserve meaningful groups in multi-field validation.
- Keep a readable final `return` joining short success flags and one straightforward call on one line, even across a nominal column limit. Keep the setup operations in their original phase and preserve the order and short-circuit behavior of the return.

### Preserve visual groups

- Keep each lookup, acquisition or operation with its immediate checks. Separate an opening eligibility guard from the setup it gates, and completed validation from the work it permits, with one blank line. Group consecutive checks on the same result. Apply this inside constructors, methods and substantial loop bodies. Keep setup used only by a loop or switch beside its header when they form one operation.
- Use one blank line between independent lock scopes, a local cleanup type and the work it protects, or a loop and a separate post-loop decision. Preserve scopes, lock lifetimes and execution order. A short success path that copies a result, consumes it, tidies its storage and returns belongs together. A single update stays beside its return. A return that summarizes a separate batch of updates can have its own group.
- Do not give a region marker macro, such as the begin and end of a protected or profiled section, its own blank-line island. When blank lines set off the region's body from its markers, attach the begin marker to the short setup line directly above it and the end marker to a lone `return` directly below it. When the markers hug a single statement, keep the blank lines outside the trio. Never move a statement across a marker to achieve this.
- In a short handler, such as a catch body or a failure branch, keep a log line and the one reaction that follows it together with no blank line between them. They are one operation. Separate an early-exit guard inside the handler from the general handling after it.
- In a function that prepares, executes and evaluates, such as binding statement parameters, running the query and checking its result, give each phase its own group and put the final `return` of the success path on its own after a blank line when the lines above it are a separate check. Leave one blank line between a `try`/`catch` sequence and a fallback `return` after it.
- Separate phases with one blank line, not with a comment. When an existing or justified comment opens a block, put the blank line before the comment and keep the comment attached to its code. Keep ordinary function definitions one blank line apart, allowing closely related tiny helpers to form a compact group.
- In a class with multiple member groups, leave one blank line before the first access label and before the closing `};`. Keep this padding for classes even though namespaces have none. Start leading `static_assert` or `friend` declarations immediately after the opening brace, then separate them from the next section. Align access labels with the class brace and indent members once. Omit outer padding for a single-method class or a small data-only struct. Preserve access and member order.
- Match every closing brace to its opening brace and indent statements one level inside it. In an indented constructor initializer/body layout, keep the `: ...` continuation and body braces at the same indentation and indent body statements once more. Never leave statements level with an indented opening brace or dedent its closing brace to the signature. Retain compact empty constructors.
- Use spaces around binary operators and after commas. Attach pointers/references to the type: `Buffer* buffer`, `const Entry& Value`. Use `template<typename T>`. Put one space before a braced initializer and spaces within it: `State state { };`, `State { }`, `Delay { 1000 }`, `{ Id, Size }`. Do not change the initialization form or overload selection merely for spacing.
- Use exactly one space before a solitary, ungrouped single-line trailing `//` comment. Use real tabs for useful comment columns across related declarations or for aligned continuation lines, with the project's tab stops, defaulting to four columns. Preserve a meaningful column across blank lines between related settings or comparable records. Choose a suitable stop after the longest ordinary entry in that group without letting a wide outlier force excessive padding. Keep readable enum/member notes inline, including explanations using `->`. If a note truly needs wrapping, align each continuation's `//` with its original trailing `//` and keep the continuation directly below it. Move a note above code only when inline/continued layout is genuinely unsuitable, not merely because a nominal line limit is exceeded.
- Preserve tabs within comments for labeled notes, indentation, and continuation alignment. Do not flatten `// todo:\t...` or an indented `//\t...` continuation into single-space prose. Use spaces inside ordinary prose and actual tabs for the intended columns.
- In a table of trailing comments, align each repeated field as well as the `//` markers. Treat an ID and its label as one field when written together, then align filenames and optional names at their own tab stops. Use as many real tabs as each row needs. Check the rendered columns from the start of the line at the project's tab width. End each row at its last populated field.
- Align case labels with the switch braces. In a lookup or dispatch table, start the first label immediately after `{` and end the last row immediately before `}`. A switch over grouped raw numeric IDs or with scoped `{ }` case bodies gets one blank line after `{` and one before `}` instead. Keep one named label per row, stacking shared-outcome labels. Only raw numeric IDs may share label rows. A short mapping or repeated one-action arm fits on one row with its label, including its terminal `break;`.
- Align the first action or `return` in adjacent compact rows with real tabs, including a returning `default` in the same table. Check the rendered column at the project's tab width, even across stacked labels. Keep a separate `default: break;` compact. Give a crowding label or substantial body its own indented action below. Use spacing between distinct groups, with columns local to each group. Preserve fallthrough, scoped `} break;` and nested exits.
- Use one additional indentation level for continuation blocks, not a long run of padding to line up with an opening parenthesis or the first initializer's far-right position. Start a multiline adjacent-string initializer on the next line after `=`, with all fragments at that continuation indent. Keep a single short initializer on its declaration line. Preserve every literal's bytes and escapes.
- Place the declaration immediately after `#pragma pack(push, ...)`. Keep a blank line between the completed declaration and its `static_assert` group, and place `#pragma pack(pop)` immediately after the final assertion or declaration without an extra blank line. Preserve packing scopes and stack balance.
- Use editor-aware wrapping rather than a rigid 80/100-column rule or unlimited flattening. A familiar short expression may be wider than a nominal limit, while a dense chain needs grouping even if it technically fits. Preserve intentional good wraps, remove trailing whitespace, and retain file encoding and line endings.

## Naming and types

Choose each first-party name by what the declaration represents.

| Declaration | Spelling | Example |
| --- | --- | --- |
| Class-owned runtime state, including static data members | `m_PascalCase` | `m_File`, `m_Mutex`, `m_Lines` |
| Mutable namespace or file-scope state, including unnamed namespaces | `g_PascalCase` | `g_MessagePending` |
| Local variables, including function-local statics | lower camel case | `lock`, `lastWrite`, `static TraceLog log;` |
| Types, parameters, public record fields, named constants (including class constants) and application functions | PascalCase | `Report`, `Stage`, `row.Id`, `MaxLines`, `Write` |

- Apply the storage prefix at declaration and at every use, including out-of-class static definitions such as `Trace::m_Active`. A private field in a helper class follows the same rule. Preserve established API families, external identifiers, overrides, required callback names, and acronym spelling.
- Use `auto` when the initializer makes the type clear or avoids distracting iterator/template spelling. Spell out types when width, signedness, ownership, or overload selection matters.
- Prefer `=` when initializing `std::string`, `std::wstring`, and the other `std::basic_string` types, because it reads easily: `std::string name = "default";`, `std::wstring exe = Platform::ExePath();`. It calls the same constructor as `std::string name("default");`, so neither form is an optimization. Use another form when the code needs it, such as a count and fill character, an iterator range, or an explicit conversion from `std::string_view`. Initialize with the value directly instead of declaring an empty string and assigning it on the next line. Do not convert existing strings between valid forms.
- Do not put `const` on a local variable or by-value parameter of arithmetic, enum, pointer, handle, or string type when it only says that the value is not reassigned. This applies to every line you write, even when neighboring existing lines carry such a `const`. Do not copy it from them, and do not remove it from them unless you are harmonizing that code. Write `bool busy = ...`, `DWORD wait = ...`, and `std::wstring folder = ...`. Use it there only for a gain you can name, such as a constant expression (prefer `constexpr`) or a function-local static computed once. Keep `const` on references, pointed-to data, member functions, and shared constants, where it is part of a contract. Leave it as found on other class-type locals.
- In new or functionally changed code, use `nullptr` and initialize state deliberately. Apply `noexcept`, `constexpr`, and `[[nodiscard]]` only when justified by actual behavior. Do not treat these three as automatic formatting transformations.
- Follow local `std::` qualification and fixed-width integer spelling. Add aliases for useful domain roles or repeated complex types, not merely to abbreviate an ordinary integer or simple container.
- In a function-pointer alias, attach the parenthesized pointer declarator to its return type: `using Handler = HandleResult(*)(TContext&);`. Do not insert a space before `(*)` or alter calling conventions, qualifiers, or parameter types.

## Includes and file organization

- Put includes at the top, after required guards, configuration definitions, or precompiled headers. Use `#pragma once` for new headers unless the project requires another scheme.
- Put global `<...>` includes before local `"..."` includes, separated by one blank line. Within that order, keep standard-library and distinct external/system groups, followed by other-directory project headers and same-directory headers. Keep the matching `.hpp` in the final local group by default. A local header named `Compilation.hpp` or `Config.hpp` does not by itself justify moving it above global includes.
- Alphabetize by include path within each group, keeping meaningful directory subgroups together. Use consistent case-insensitive alphabetical order for mixed-case names. Never append an include below declarations or in the wrong group.
- Allow an exception to global-before-local order only for an explicit project requirement, required precompiled header, or verified configuration-before-library dependency. Preserve conditional blocks and sort within compatible blocks. Do not invent such dependencies from header names. Explain an otherwise unexpected necessary exception briefly.
- Include what each file directly uses. Make headers self-contained. Use appropriate forward declarations without introducing incomplete-type errors.
- Default to paired `.hpp` declarations and `.cpp` implementations. Honor an existing `.h` convention, requested single-file example, module layout, or genuine header-only requirement. Keep template definitions visible in headers unless the project deliberately uses explicit instantiation. Avoid empty `.cpp` files for purely inline/template code.
- Keep out-of-line definitions in the same relative order as declarations, including overload groups. Group each class's definitions together. Put file-local helpers in an anonymous namespace near their use or before the class implementation. Do not rearrange ABI-sensitive fields for appearance.
- Use this separator sparingly between substantial class implementations or distinct sections in a shared file:

  ```cpp
  // ---------------------------------------------------------------- //
  ```

  Do not put it between every function or replace ordinary blank lines with banners.

## Comments

Treat a comment as a liability. The compiler never checks it, the next edit can make it false without any warning, and a later agent will still trust it and solve the wrong problem. Ordinary code gets no comments. Most features, fixes, and new files should add none.

### Before adding one

Express the fact in something that gets checked or read with the code: a name, a type, an enum, a named constant, a `static_assert`, or a test. Rename or restructure new code when that removes the need for a note. Put the reason for a change in the commit message or handoff, and project-wide constraints in the project's documentation.

Add a comment to ordinary code only when all of these hold:

- a later agent who reads the code and its callers would probably make a wrong change without it
- no name, type, assertion, or test can carry the fact
- the fact comes from outside this code, such as a protocol document, a platform or library defect, or a schema in another language, or is a constraint that stays true while the surrounding code changes

When in doubt, leave it out. These rarely pass, so do not write them:

- descriptions of what the next lines, a function, or a parameter do
- labels for phases, sections, or groups of declarations
- values, limits, counts, timings, callers, or file locations that the code already states elsewhere
- the history of a change, the previous behavior, or the request that caused it
- header documentation for self-explanatory declarations

A class or module summary has to pass the same test. Keep it to one line about a responsibility that the name and members do not show, without describing the current implementation. A rationale in an empty catch, a companion-edit note, and a `// todo:` follow the test too. Required legal notices always stay.

### Reverse engineering and recompilation

In recompilation, decompilation, and binary-interop code, keep recording facts about the original binary: class and structure sizes, member offsets, padding, vtable indices and counts, function addresses, references between functions, and original symbol names. These describe a fixed binary, so later edits here do not make them stale. Add them wherever the project's convention expects them and follow its existing notation. Correct the comment when analysis disproves it, and mark an unconfirmed value as unconfirmed. Ordinary helper code in the same project follows the normal rule.

### Existing comments

- Treat an existing comment as a claim. Check it against the code, callers, and tests before relying on it. If they disagree, establish which one is right. The comment may be stale, or it may describe the intended behavior that the code breaks. Report a conflict that affects the task.
- After changing code, recheck every comment that describes it, including those on declarations and callers in other files. Delete one that is no longer true. Rewrite it only if the corrected version passes the test above.
- In code you modify, also delete comments that only narrate it. Leave other comments in place and do not sweep untouched code unless the user asks for a comment cleanup.

### Form of the comments that remain

- Use one line where possible, limited to the essential fact. Write concise English fragments. Start lowercase except for identifiers, acronyms, proper names, or capitalization needed for readability. Do not end an ordinary note with a period.
- Never use `;` in a comment's prose. People do not write comments that way. Join two clauses with a comma or a word such as `so`, `because` or `but`, or give the second thought its own comment line. Write `// every query is a fixed CALL text, the bound keeps a mistake from exhausting max_prepared_stmt_count`, or put `// failed connections of the whole pool` and `// a database restart breaks every connection at once, so ...` on two lines. Semicolons inside quoted code in a comment, such as `` `return;` ``, are fine.
- Place a note directly above the code it explains without a blank line between them, or one space after an isolated statement. Preserve existing compact trailing notes, their aligned continuations, and connected explanations such as `success -> wait for pending work`.
- Use `// todo:` only for a concrete unresolved action, retaining useful indentation.
- Preserve required legal notices, verbatim quotations, identifiers, URLs, and literal technical syntax. Apply these rules to explanatory source comments, not user-visible messages, log formats, or documentation prose.

## Constants, literals, and serialization

- Name a value when it expresses policy, a non-obvious unit or sentinel, a reusable limit, or a contract shared across sites. Reuse existing authoritative constants.
- Keep constants at the narrowest useful scope. Prefer `constexpr` where supported. Avoid a forest of one-use constants, primitive aliases, or configuration knobs for obvious local values.
- For a user-adjustable limit, default or specification, trace its uses and any independently maintained constraints. If changing it requires a companion edit that the compiler can see, derive one value from the other or add a `static_assert`. Only when the other side is out of the compiler's reach, such as a database column or a separately built client, put one short comment beside the declaration naming that dependency and when it must change. Verify the relationship in the project. Independent settings and consumers that automatically follow the value need no coordination note.
- Lay out a multiline homogeneous scalar table with braces on their own lines and regular rows. Choose an even full-row width appropriate to the values, preferably 4, 8, 16, or 32 elements, without exceeding 32 or forcing excessive horizontal width. Leave the final partial row short. Preserve every value, order, and initialization form. Keep small tables local. For new code or authorized restructuring, organize genuinely large datasets as dedicated constant-data/asset files using project conventions. Do not split off tiny tables or move existing definitions across files during a formatting-only task. Do not impose scalar-grid rules on small named record/schema declarations that remain readable inline.
- For a multiline array of records, keep each compact record on its own row and put the outer opening/closing braces on separate lines. Preserve nested aggregate braces: for an existing double-braced `std::array`, use an opening `{ {`, then the record rows, then a closing `} };`. Do not attach the first record to the opening line or the last record to the closing line, add/remove brace levels, or change string contents and escapes.
- Keep ordinary `0`, `1`, straightforward loop bounds, and clear one-use packet lengths as literals when naming adds no information. A packet size literal is acceptable when the field writes or reads beside it make its verified layout obvious. Otherwise name it, as with any shared, repeated, or independently meaningful size. Never guess a protocol length or derive it from `sizeof` a padded C++ struct.
- State the exact wire type for every numeric packet insertion, even if the variable already has that type: `w << static_cast<uint32_t>(value);`. Keep one field per line. Apply this to constants, enums, results, and packet fixtures too. Do not apply wire casts to ordinary text/log streams.
- An explicitly typed writer such as `w.write<uint32_t>(value)` already states the width. Avoid redundant casts unless needed for a real conversion. Validate range and meaning before narrowing. Preserve field order, signedness, byte order, and byte count. Give raw strings and byte blocks their protocol length.

## Simple, correct implementation

- In new or deliberately refactored logic, prefer early validation and bounded scopes over deep nesting. Extract a helper when it names a coherent operation, removes meaningful duplication, or exposes an invariant. Do not rewrite control flow or combine expressions merely to shorten a formatting-only change. Avoid one-use wrapper layers and speculative generic frameworks.
- Preserve ownership, synchronization, error-handling, and allocation contracts. Use RAII for resources and locks. Do not copy ownership mistakes or unsafe casts merely because neighboring code contains them.
- Keep implementation details out of public headers when practical. Use the supported standard library and existing dependencies. Do not upgrade the language standard, add dependencies, or introduce platform-specific code for style.
- Preserve behavior outside requested functional changes. Apply the formatting scope above rather than limiting consistency fixes to newly added lines.

## Use branch hints selectively

- In C++20 or newer code, proactively use `[[likely]]` and `[[unlikely]]` where the target toolchains support them and branch behavior justifies them. Existing code need not already contain hints. Respect explicit project/user prohibitions, protected regions, and whitespace-only requests.
- Check the configured standard of every target consuming a shared header. Do not assume the newest standard, rely on older-mode compiler extensions, upgrade the project, or add portability macros merely to introduce hints. Omit them for C++17 or older targets.
- Base likelihood on representative profiles, documented workload behavior, or a well-supported expected invariant. Mark an exceptional failure guard `[[unlikely]]` or a strongly favored path `[[likely]]` when that bias is credible. Do not assume every error, cache miss, user choice, or attacker-controlled validation failure is rare. Leave unknown or balanced branches unannotated.
- Prefer a single useful annotation for a branch decision. Avoid blanket decoration, redundant opposite-branch hints, conflicting attributes, or hints on every loop and switch arm. Preserve the condition and all failure handling exactly. Never replace a hint with an assumption, an unreachable assertion, or removal of a check.
- For `if` branches, place the attribute after the condition: `if (!Buffer) [[unlikely]] return false;`. Use `else [[likely]]` when the else branch is the justified favored path. On switch labels, use `[[likely]] case Value:` or `[[unlikely]] default:` and account for fallthrough. Do not place branch hints on function declarations or arbitrary statements inside a branch.
- Treat the attributes as optimization hints, not guarantees of faster code. Do not invent profiling results or claim a measured gain without a representative benchmark. Preserve valid existing hints unless contrary evidence or policy justifies changing them.

## Review before delivery

- Check the actual code before delivery, including snippets. Walk each affected class's data declarations and match its owned fields to their constructor initializers, method bodies, cleanup, and out-of-class definitions. Fix stray bare or misprefixed names at every resolved use. Distinguish shadowing locals, public record fields and external names.
- Read complete affected functions for phase breaks, compact success paths and prominent loop exits. Render aligned switch and comment tables at the project tab width and correct any shifted column, including `default`. Search every comment the diff adds or edits for `;` and rewrite each hit. Search every local declaration the diff adds for `const` before an arithmetic, enum, pointer, handle, or string type and remove each one without a named gain. Check include groups, definition order, attached comments, handler grouping, unpadded namespaces, class padding, marker macros, string initialization, redundant `const`, constructor indentation, function-pointer aliases, scalar rows, record-array braces and preservation exceptions. Explain actual formatting coverage.
- List the comments that the diff adds to ordinary code and delete each one that fails the comment test. Recheck every existing comment that describes changed behavior, including those in files the change did not touch. If an added comment remains, name it and its reason in the handoff.
- Compare behavior before and after structural edits, including bounds, narrowing, initialization, lifetimes, failure paths, and concurrency. Check that hints match evidence and every supported language mode. Keep formatting and functional changes distinguishable in the diff or handoff.
- Use existing baseline builds/tests where feasible, then run proportionate checks on the changed targets. Add focused behavior checks for meaningful restructuring where needed, not for mechanical spacing alone. For new paired files, check header self-containment and register the `.cpp` in applicable build files. Report validation limits honestly.
- Follow the user's authorized workflow and any read-only or patch-only delivery rules. Use a patch-delivery skill when appropriate. This style skill does not authorize commits, pushes, or repository writes by itself.
