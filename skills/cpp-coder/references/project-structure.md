# C++ project structure

## Source roots and project size

Find each build target's source root from the files it compiles. For example, with `Tool.sln` above `Tool/Tool.vcxproj`, the application's entry point belongs in `Tool/main.cpp`. A small project can use the repository root as its source root.

Put each application's entry point in its own source-root `main.cpp`. Use the appropriate entry point for the target, such as `main` for a console tool, `WinMain` or `wWinMain` for a Windows GUI, and `DllMain` for a Windows DLL that defines one. Keep startup code focused on handing control to the application. Several services in one executable share its entry point. Keep the existing entry-point model for libraries and frameworks that supply or omit one.

| Project size | File placement |
| --- | --- |
| Tiny tool | Keep `main.cpp` and any related files flat. A single-file tool can stay a single file. |
| Typical or growing project | Group files by purpose. Keep pairs together, e.g. `network/Connection.hpp` and `network/Connection.cpp`. Use `.hpp` and `.cpp` for ordinary C++ unless the project specifies otherwise. Header-only components can stand alone. |
| Exceptionally large project | Split substantial components internally, e.g. `network/header/Connection.hpp` and `network/source/Connection.cpp`. Use matching names on each side. A header-only area such as `const/Compilation.hpp` can stay flat. |

Add a folder when it gives a real responsibility a clear home or makes a crowded area easier to browse. Use the files that exist and those needed by the requested feature to judge this. A dependency or a database integration can earn its own folder immediately. A handful of unrelated one-file folders makes a small tool harder to navigate.

## Choose the owner

| Folder | What belongs there |
| --- | --- |
| `const/` | Project-wide constant objects, immutable tables and shared static data. Use `const/Compilation.hpp` as the main place to select compile-time modes when the project has them. Honor build-system settings that already supply those values. |
| `config/` | Runtime options, defaults, parsing and validation for the application and its services where they share configuration. |
| `database/` | Database access, connections and persistence code. |
| `lib/` | External libraries and dependencies carried in the source tree. Retain the project's package manager for dependencies it already supplies. |
| `log/` | Logging implementation, sinks, formatting and rotation. |
| `network/` | Connections, transport, packet framing and shared dispatch. |
| `server/` | Server-side services and their application rules, such as authentication and permissions. |
| `client/` | Client-side behavior, state and presentation. |
| `util/` | Helpers and utility classes useful across otherwise independent parts of the project. |

Trace one nearby feature from its caller or registration to the code that owns its behavior. In a server where `network/Connection.cpp` handles the connection, `server/LoginService.cpp` and `server/LoginPolicy.cpp` might own the login rules. Extend those rules beside the existing ones so other services can reuse the transport independently. Keep a feature-private constant or helper beside its consumer. Use a more specific domain folder when that is where contributors would look for the next related feature.

## Reorganizing an existing project

Place new files in their natural home within the current layout. If growth warrants moving, renaming or regrouping existing files, show the user the affected paths, the benefit, what could break and how to check it. Wait for their decision before making those changes. An explicit request covering those moves already gives approval. Continue any independent feature work in the current layout.

For approved moves, update includes with exact path casing, build definitions for every affected target, IDE project files and filters where used, and any public include paths, runtime asset lookups or docs affected by the move. Build and run the relevant checks through the normal entry points. Keep moves reviewable apart from behavior changes.

## Repository and documentation

- Prepare new projects for a clean checkout on GitHub or the user's chosen Git host. Include working build definitions, a project-specific `.gitignore`, a short `README.md` and a root `AGENTS.md`. Keep generated build outputs and machine-local settings out of version control. Follow the user's workflow for publishing.
- Use the README for what the application does and the shortest working build/run instructions. A tiny project can keep all user documentation there. Add focused pages under `docs/` as topics grow. Use descriptive names such as `docs/building.md` or `docs/server-commands.md` and link directly to the relevant page or heading.
- For ChatGPT/Codex and Claude, default to one root `AGENTS.md`. Give the path where a contributor should start, link to the README's build steps, and list the relevant checks and easily missed constraints. Current Claude Code versions read `AGENTS.md` only when the project has no `CLAUDE.md`. If one exists or an older version is in use, put `@AGENTS.md` on its own line in `CLAUDE.md` and preserve any Claude-specific instructions.
- Give each fact one home. When a change affects setup, behavior, file locations or how to extend a feature, update the responsible page in the same change and check its links and examples. Write in plain, precise language. A reader working on one feature should be able to go straight to its code and documentation.
