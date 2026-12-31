# ui-designer

ui-designer helps an agent design interfaces for desktop apps.

![A desktop app designed with ui-designer](images/ui-designer.png)

The picture shows [FlowCodr](https://github.com/flowden-dev/FlowCodr), a Windows app that was redesigned with this skill.

## What it does

- Builds around the one main action of a window and keeps the way to it short.
- Uses names of one to three words, with details in tooltips.
- Shows each function and each fact once per window.
- Covers what happens while the app loads, works or fails, and when there is nothing to show.
- Works in the look your app already has. New apps and full redesigns get the house style: dark and light theme, a cyan accent, thin lines and an icon rail.

| Too much | Right |
| --- | --- |
| Commit right after applying the patch | Commit (under "After applying") |
| Open files with | Default editor |
| Remove missing folders | Remove missing |

The full rules are in [SKILL.md](../skills/ui-designer/SKILL.md). Extra files cover [views and lists](../skills/ui-designer/references/views.md), [controls and editing](../skills/ui-designer/references/controls.md), [development tools](../skills/ui-designer/references/dev-tools.md), [dashboards](../skills/ui-designer/references/dashboards.md), [management pages](../skills/ui-designer/references/management.md), the [app frame](../skills/ui-designer/references/app-frame.md) and [code views](../skills/ui-designer/references/code-views.md).

## Use it

For a full redesign:

> Use ui-designer. Redesign the whole app with its house style. Every function has to stay.

For a small change:

> Use ui-designer. Add a button that exports the list.

For a review:

> Use ui-designer to review the settings window and fix what you find.

The skill is only for desktop apps. It has no rules for websites, web apps or phone apps yet.

To use other colors or controls, change the tables under "House style" in `SKILL.md`.

## Use it with code-patcher

[code-patcher](code-patcher.md) delivers the new interface as a patch that you apply yourself:

> Use ui-designer and code-patcher. Redesign the settings window.
