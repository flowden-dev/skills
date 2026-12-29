# README and docs

## README layout

Use this order and leave out what the project does not need:

1. Title: the project name, nothing else
2. Description: one sentence
3. Badges: two or three
4. Screenshot or a short example of the output
5. Features
6. Requirements
7. Install
8. Usage
9. Configuration
10. Documentation: links to `docs/`
11. Development: build and test commands
12. Roadmap: only for plans the user named
13. License: one line with a link

Use Build in place of Install when there is no ready download. Someone who only wants to use the project should be done before Development. Move Requirements up when a missing one stops people early, such as a paid account or one specific platform.

Example for a small tool:

````markdown
# ImageTool

A tool to edit image files on Windows.

![Release](https://img.shields.io/badge/release-1.2-blue) ![License](https://img.shields.io/badge/license-MIT-blue) ![Platform](https://img.shields.io/badge/platform-Windows%2010%2B-blue)

![Cropping a photo in ImageTool](docs/images/main-window.png)

## Features

- Crop, rotate and resize
- Convert between PNG, JPEG and WebP
- Apply the same steps to a whole folder

## Install

1. Download `ImageTool.zip` from the [latest release](../../releases/latest).
2. Extract it and start `ImageTool.exe`.

## Usage

Drag an image into the window, edit it and press `Ctrl+S`. The original stays next to it as `<name>.bak`.
````

## Description

Say what the thing is and what it is for, in one sentence. Take it from the project and not from the request.

| Request | Weak | Good |
| --- | --- | --- |
| "Make a professional, stylish tool to edit images, easy to use" | A stylish and professional tool to edit image files with ease | A tool to edit image files |
| "I need a fast and robust script that backs up my game server every night" | A fast and robust backup solution for your game server | Backs up a game server's database and files on a schedule |

A quality belongs in the description only when it sets the project apart and can be checked, such as "without dependencies" or "works offline".

The first README sentence and the GitHub description should say the same thing.

## Headings

| Avoid | Use |
| --- | --- |
| One tool, two functions | Functions |
| Getting started: your first backup | Quick start |
| How it works, and why | How it works |
| Configuration, options and defaults | Configuration |
| Everything you need to know before installing | Requirements |

Use sentence case, no emojis and no final punctuation. Follow the level order, so no `####` directly under `##`.

## Badges

Use a badge only for a fact that helps someone decide: release, license, platform, build status. Skip counters, technology logos and anything the text already says.

Dynamic badges from shields.io read the public GitHub API, so they fail in private repositories. Use static ones there, as in the example, and only with values that are true. A static version badge has to change with every release. Leave it out if nobody will maintain it.

## Screenshots

For graphical software, put one screenshot below the badges. It should show the tool doing its main job with realistic content, so no empty window and no settings page. Several pictures are fine when they are small or show clearly different things. For a command line tool, a short code block with real output does the same job.

- Run the program and take the picture yourself when you can. If you cannot, ask the user for one and say what it should show. Never draw or generate a fake one, and never leave a broken image link behind.
- Check for private data: user names, file paths, project names, email addresses, open tabs, tokens.
- Store it in `docs/images/` under a name that describes it, with alt text. Keep it below about 1 MB.
- Replace it when the interface has visibly changed. If you cannot, tell the user that it is outdated.

## Install and usage

- Start from a clean machine. List what must be there first, with version numbers when they matter.
- One action per step, with the exact command or button name. Say what the user should see when a step can fail quietly.
- Name and link known tools. Do not explain how to install Git to developers. Do explain it when the target group may not have it.
- Put warnings directly before the step they belong to, such as data that gets overwritten.
- Copy commands from a terminal where they worked.

## Docs folder

Move a topic into `docs/` when it interrupts readers of the README or when only some of them need it. A README of about 150 lines is a good moment to check.

- One topic per file, named after it: `docs/configuration.md`, `docs/building.md`, `docs/commands.md`.
- Start each file with what most readers came for, such as the shortest working steps or the full option table. Background, edge cases and design reasons go below or into their own file.
- When a topic needs a long explanation, put the simple version first and link to the detailed one.
- Link every file from the README. An index file is worth it from about six files on.
- Keep files small and focused. That helps people and lets an agent load one topic instead of everything.

## GitHub description and topics

Give both in code blocks so the user can paste them:

```text
A tool to edit image files on Windows
```

```text
image-editor batch-processing windows desktop-app csharp
```

- Description: one sentence, about 120 characters at most, no emojis and no final period.
- Topics: five to ten that people search for. Cover purpose, language, platform and framework. Lowercase letters, numbers and hyphens, 50 characters each, 20 at most.
- Topic names are public even in a private repository, so keep internal names out of them.
