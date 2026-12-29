---
name: ui-designer
description: Design interfaces for desktop apps. Use for any GUI work on a desktop program, such as windows, dialogs, settings, mockups and small UI edits. Not for websites, web apps, HTML pages or reports, phone apps or widgets.
license: MIT
metadata:
  version: "1.0.0"
---

# UI designer

This skill is for desktop programs, whatever they are built with, such as Qt, WPF, WinUI or Electron. It has no rules for websites, web apps, HTML pages and reports, phone apps or widgets yet. If the job is one of those, say so in one line and work without this skill, including its colors and components. An HTML mockup of a desktop window still counts as desktop.

The result should look like the work of a professional product team: stylish, calm, well organized and fast to use. Three faults come up most often: too much text, too many elements that look equally important, and the same function or fact in two places. Watch for them from the start.

These rules are good judgment, not law. Break one when it makes a screen worse, and be able to say why. Priority: the user's request, then the project's existing look, then this skill.

## 1. Workflow

Pick the size of the job first:

| Job | Steps |
| --- | --- |
| Small edit, such as a button or label | Put it in the right group, match its neighbors, do step 5 |
| New window or view in an existing tool | Steps 1, 2, 4, 5 |
| New tool or redesign | All steps |

1. **Look at what exists.** Read the theme file, fonts, icon set and shared components, and view a screenshot. Reuse them, so no second button style or nearly identical color appears. Report real faults in the old look instead of silently restyling.
2. **Understand the task.** Who uses it, how often, what do they want to finish, and what must they see to decide? Name the one main action. Go through what happens before, after and when it fails, not only the main path. Walk its path, count clicks and mouse travel, and remove every step the tool can safely do alone.
3. **Look around.** Check online how two or three professional products solve the same job: layout, what stands out, what they leave out. Learn from them, do not copy them. If the direction is still open and the user is around, show two or three mockups that differ in layout, not only in color.
4. **Build** with the house style (section 2) and the rules in sections 3 to 6. Keep colors, sizes and spacing in one theme file. Read an extra file only if the job needs it:
   - `references/dashboards.md` for dashboards, monitoring and any chart
   - `references/management.md` for admin tools, lists of entries, larger forms, permissions and server control
   - `references/app-frame.md` for new tools, title bar, login, updates, app icon and themes
   - `references/code-views.md` for code views, looking up names in code, and comparing code or pictures
5. **Review** with section 7 before showing anything.

Load the humanizer skill for visible text if it is installed. Labels still follow section 4 and never grow into sentences. If another design skill is loaded, this one decides on layout and amount of text.

## 2. House style

Use this for new tools and redesigns without a look of their own. In an existing project, bring it in only through a redesign, never on single screens. These choices come from side by side comparisons, so do not swap them for your own taste.

Dark is the main theme, so design it first. Tools follow the setting of the system, so light must be just as finished. If the system does not say or only one theme is needed, use dark:

| Role | Dark | Light |
| --- | --- | --- |
| Bars: title, rail, action, status | `#242427` | `#e9e9ec` |
| Lists, sidebars, details | `#1f1f22` | `#f3f3f5` |
| Content | `#161618` | `#ffffff` |
| Raised: dialog, menu, card, hover | `#2c2c2f` | `#ffffff`, hover `#dedee2` |
| Divider | `#38383b` | `#d2d2d6` |
| Input line and control outline | `#7d7d82` | `#7c7c82` |
| Text | `#f2f2f3` | `#1b1b1d` |
| Quiet text | `#a3a3a8` | `#5f5f64` |
| Accent | `#3fdcf5` | `#006f84` |
| Text on accent | `#06222a` | `#ffffff` |
| Selected row, with accent text | `#143a42` | `#cdeef5` |
| Green | `#4bd79b` | `#0f6e43` |
| Amber | `#f5b84d` | `#8f5500` |
| Red | `#ff7088` | `#b3223f` |
| Blocked button, its text | `#333337`, `#7f7f85` | `#dcdce0`, `#85858b` |

For another audience, keep the shapes and choose colors that fit the purpose, the people and how long they look at it.

| Element | Default |
| --- | --- |
| Window | Tool rail at the far left, list beside it, content in the middle, details of the selection at the right, action bar at the bottom, status bar below it |
| Depth | Content is the darkest area, or the brightest in light. Bars stand out most. Only these shades, no shadows except under things that float, such as dialogs, menus or a folded-out list |
| Areas | Flat, straight edges, divided by thin lines from edge to edge. No floating rounded panels, except a bar for selected items |
| Controls | 24 px high, 12 px text on buttons, corners rounded by 4 px |
| Main button | Bottom right, the only one filled with the accent. Variants behind an arrow beside it |
| Button that does everything at once | Yellow `#ffd84a` with dark text, at the top right, only if a mistake would cost something. It asks once, names what it leaves out, and Enter confirms |
| Blocked button | Gray, tooltip says why |
| Focus | Thin accent line around the control. On the filled button a line in the text color with a small gap |
| Other buttons | Gray text, no frame, soft background on hover. Rare actions go into a menu |
| Toolbar | Vertical rail, icons only with tooltips. It is the only main navigation, so there is no menu line such as File, Edit, View |
| Search | Icon in the rail that opens the field |
| Icons | One outline set with medium strokes, about 1.75 at 24 px. Several colors, each for one kind of thing |
| Color amount | Lively, not gray: colored app, folder and file icons and syntax colors in code. Surfaces and labels stay neutral |
| Headings | Small and gray above their group, sentence case |
| Tabs | Accent underline |
| Lists | Roomy, name first, quiet second line, numbers aligned right |
| Folder tree | Arrow, folder icon, name. Indented, no guide lines |
| Section that closes | Name at the left, arrow at the right, whole line clickable |
| Item state | Small colored icon with tooltip before the name, such as plus, pencil or minus |
| Tables | Plain, one line under the header, row highlight on hover |
| Input | Only a line below |
| Number field | Small up and down arrows at the right, always visible |
| File or folder field | Path with a folder icon at the right. Pasting and dropping work too |
| Changing the order | Drag dots at the left of each row |
| Long names | Cut in the middle, so start and ending stay visible. Full name in the tooltip |
| Time | How long ago, such as "5 min ago", exact time in the tooltip |
| One of several | Dropdown, also for three options |
| Settings | Categories as icons with tooltips in a left sidebar, category name above the options. One row per option with icon and name, switch at the right edge |
| Dialog | Centered with a shadow, window behind it not darkened. Buttons at the bottom right in platform order |
| Tooltip | Light text on `#3a3a3e`, in both themes |
| Explaining an option | Small gray info icon after the name with a tooltip, only if a better name is not enough |
| Status bar | State at the left, a few quiet facts at the right, such as count or branch |
| Scrollbar | Thin, always visible, no track |
| Unsaved work | `*` after the name, on the tab and in the window title |
| Known progress | Ring with name and percent |
| Context menu | Icon, name, hotkey on the right. Destructive entries last, red, below a line |
| Hotkeys | Quiet plain text such as `Ctrl+O`, no key caps |
| Text | Inter, bundled if the license allows, else the system font. 13 px body, three or four sizes, two weights |
| Code font | IBM Plex Mono for code, file names, paths, hashes, hotkeys |
| Motion | Fade, 100 to 250 ms |

Limits that keep these picks usable:

- Keep the text on a toolbar button if no icon explains it or it is hard to undo. If several need text, give the whole group text. Never mix both kinds in one group, and when space runs out the whole group switches to icons.
- Small controls do not mean cramped: rows in lists stay roomy, at least 8 px lie between controls, and the clickable area may be larger than what is visible. On touch screens it is at least 44 px.
- When the window gets narrow, the details go first and open from an icon. Then the list folds away and lies over the content when its rail icon is clicked. A choice, a click beside it or Esc closes it. The main button and the status always stay visible.
- Tables, logs and very long lists use compact rows. Leave out the second line in a list when it says nothing useful.
- A switch works at once, so settings need no Save or Cancel. If changes must be saved together, use checkboxes and Save. A few options need no sidebar.
- Red icons only mean error, removal or a destructive action. Icons without a clear kind stay gray.
- Show names beside the icons in a sidebar with more than about seven categories or when icons would be guesswork. A tool with one or two actions needs no rail.
- Use exact times in logs, tables people compare and anything older than a week.
- The main button says what a click does now, such as "Apply and push", and the arrow menu changes it.
- Dragging also needs a keyboard way, such as `Alt+Up`.
- Keep search open when finding things is the main task or the list is very long.
- If a dialog blocks the window behind it, clicks there must give a visible reaction, because nothing is darkened.

## 3. Layout

- Group by object or by step. Space between groups is larger than inside them, and spacing alone usually separates groups within an area.
- Follow the order of work. Controls that load or choose come first, information about the result below them. Order buttons and tabs by workflow or frequency, constructive before destructive, raw data and logs last.
- Keep the next likely action close to the last one. A button people click repeatedly keeps its place even when its label changes. When a task ends, show what is left and put the closing action there.
- Show each function once per window. Rail, sidebar, toolbar, action bar and status bar count together, so an action that appears at the bottom has to leave the sidebar. No second way to the same pages, and no Close button if the title bar has one, unless closing is the natural last step. Hotkeys and context menus are not duplicates.
- Count the bars. A window has one rail, one line at the top and one status bar, plus an action bar only if the page has a main action. Do not stack two lines at the top. Every further bar needs a job no existing one can do.
- Show each fact once per window too. A counter sits next to the buttons that change it, such as "2 / 5" beside Previous and Next.
- When a control is hidden, the others move up. The last visible control of a group on the right sits at the edge, so no gap stays behind.
- A value belongs in its field, such as the path that was found, not into a line of text below. A fact such as the version of a program has one home, usually About.
- Put the actions for a selected item above its details. A list of files or entries has rows, it is never one block of text.
- Fill the rows of a grid. If small tiles wrap, choose a number that gives full rows, such as 26 as two rows of 13.
- Minimal means fewer elements, not fewer functions. Whatever you remove must stay easy to reach.
- Use one spacing scale: 4, 8, 12, 16, 24, 32. Controls in a row share one height, columns share edges, icons sit exactly in the middle.
- Balance the window. No crowded corner beside a large empty area, and dialogs fit their content.
- Start the main window maximized if the work needs the space. Other windows with lists, code or long text can be resized, start large enough to read in, and remember size and position. The column people read is wider than the list they choose from.
- Details people come back to, such as search results or a definition, open as tabs beside the content, not as popups that cover it. Each tab can be closed and has back and forward with its own history. Offer both the same tab and a new one.
- Skip stat tiles nobody asked for, all-caps labels, gradients, glow and cards, except for overviews of people or servers on management pages.

### Options

- Offer the values that really exist. Read them from the project or the system, so custom ones are there too, and never hardcode a list the user can extend.
- Every option starts with a sensible default, so the tool works without a setup.
- If a choice depends on the item or on the step, let people set it for each one, with one setting for all as the default.
- Give a general setting an exception for a single run where the work happens, such as in the arrow menu of the main button.
- An optional feature gets its own settings page and a switch. When it is off, its tabs and buttons are gone too.

## 4. Text

Let placement, icons and defaults explain the interface. Write only what is still unclear.

- Use one to three words, a few more in settings if needed. No sentences and no ",", ";", middle dot or final period in labels, buttons, headings, checkboxes, tooltips and status texts.
- Let the heading carry the context, so the items below stay short. Without that heading, such as in a menu, an item may need one more word.
- No hints about obvious things, no intro text, no label that repeats the title, no description line under a switch, checkbox or list. If a name needs one, find a better name.
- Write status as a state with one fact. Put details in a tooltip or log.
- Drop fillers such as "from", "saved" and "your", and prefixes such as "Info:".
- One word for one thing everywhere, and the word the user would use.

Real corrections that show the direction:

| Too much | Right |
| --- | --- |
| Commit right after applying the patch | Commit (under "After applying") |
| Tick the review box for me when I have seen all changes | Auto-confirm review |
| Show "Open with ..." when you right-click | Context menu installation |
| Where the app keeps its files | App data |
| Open files with | Default editor |
| Saved repositories: 12 | Repositories: 12 |
| Forget selected | Remove |
| Remove missing folders | Remove missing |
| About App Name | About |
| The main button will read Apply patch. | No text |
| Every action also has a button | No text |
| from archive.zip | archive.zip |
| Already applied, committed and pushed. Nothing left to do. | Already applied and pushed |

Two kinds of text must stay clear even if they get longer: warnings about loss or cost, and errors, which say what failed and what to do.

A placeholder such as "Search files" replaces the label when a field stands alone and stays obvious once filled. In forms with several fields keep a short label, because the placeholder disappears.

## 5. Tooltips, hotkeys and access

- Write tooltips of controls as `Name (Hotkey)`, for example `Next change (F8)`. Icon-only controls always get one. Others get one only if it adds something, such as a hotkey or the full version of a shortened name.
- Hotkeys are optional. In tools people use often, give frequent actions one that follows platform conventions. Everything stays reachable by mouse. Hotkeys the user chose win over any convention.
- The most frequent actions get the shortest keys, such as F1 to F12. Going through items, files or matches starts over at the end, with a short quiet note that it did.
- With more than a handful of hotkeys, add a shortcut window: grouped by task, most used first, short name left, hotkey right, no intro or closing text. Update it with every hotkey change.
- Contrast is at least 4.5:1 for text and 3:1 for icons and control outlines. Dividers may be fainter.
- Status never depends on color alone, so add an icon or word. Show keyboard focus only when the keyboard is used, give every control an accessible name and respect reduced motion.

## 6. States

Design all of them: empty, loading, working, done, warning, error, disabled and very long content.

| State | Show it like this |
| --- | --- |
| Empty | Icon, two or three words and a button for the first action, centered. A dashed border around the area if files can be dropped, and the whole area accepts them |
| Loading content | Accent spinner in the middle of the area that loads, only after about 0.3 seconds. The rest stays usable |
| Working | Spinner, a word such as "Pushing" and the elapsed time in the bottom status bar. An x beside it cancels. A ring with percent if the total is known, steps if the work has clear stages. The main button is blocked meanwhile |
| Done | Green check and a word in the status bar. Output of a task stays closed behind an "Output" link there and opens at the bottom, by itself only if the task failed. On a page made for the task, such as builds, show the output if all went well and the problems if there are any |
| Error with nothing to show | Icon, few words and the helpful button in the middle |
| Any other error, also an unexpected one | Red icon and short cause in the status bar with a "Log" link, or the "Output" link if a task has output. It stays until the user acts or the next action starts |
| Warning before an action | Amber icon and a few words directly beside the main button, such as "1 commit behind" |
| Closing with unsaved work | Ask "Save main.cpp?" with Discard at the left, Cancel and Save at the right |
| Copied | The copy icon turns into a green check for about 1.5 seconds |
| Delete that can be undone | Do it at once, then offer Undo in the status bar, such as "3 files deleted". Undo must restore everything |
| Delete that cannot be undone, or costs | Ask first, say what is lost and name the items |

- Never leave a dead end. If a changed setting or file makes a result outdated, check again by yourself and keep what the user already entered or ticked. A blocked main button with "Check required" is a fault.
- If an action is not possible, looking still is. Items that are done or do not fit open read-only with the same tools for reading.
- Show the first item as soon as it is ready and load the rest in the background. Settings, other tabs and closing work meanwhile. Only writing may keep the window open. Closing cancels everything that only reads.
- A result names its item, such as "maps pushed", and stays visible when the tool moves on. Otherwise a warning of the next item looks like the result of the last one. Move on to the next item that can be worked on, not just to the neighbor.
- If one detail cannot be read, show the rest and name the detail with its cause. An empty page or a bare "Could not be read" helps nobody.
- Cancelling says what already happened, such as "Cancelled after 3 of 12 files". If a step cannot be stopped safely, hide the x for that time.
- The log entry holds the full error text and a copy icon. If an error loses work or blocks the whole tool, use a dialog instead.
- React to every click at once and keep the window responsive.
- Never show success before the work is finished, and never report a problem while a check is still running.
- Green means it worked, amber needs attention, red failed. "Ready" and "in progress" are not green. This is about states. Added and removed items may use green and red, and icons such as folders keep their own color.
- Animate only what informs: progress, a panel appearing, a change.
- Controls look like what they do. Hidden arrows on a number field or clickable text without any sign of it are faults even if they work.

## 7. Review

Render the interface and look at screenshots, never judge it from code. Include a small window, a large one, long names and, on desktop, 150 and 200 percent scaling where possible. Fix what each pass finds:

1. **Count.** List every visible control and fact of the whole window with its area, such as "Copy: sidebar, action bar". Checking each area alone misses duplicates. Anything listed twice goes.
2. **Cut.** What breaks without this text, button, line or bar? If nothing, remove it.
3. **Focus.** Is the main action the first thing you see?
4. **Path.** Do the main task with the mouse. Any extra click or long trip? Then do it with several items, one that is already done and one that fails, and change a setting halfway. Does the user always know what happened and what is next?
5. **Align.** Zoom in on edges, gaps, heights and icon centers. Repeat this with optional buttons hidden and shown.
6. **Match.** Same buttons, icons, words and colors across the whole tool?
7. **States.** Check empty, working, error and long content.

Then ask if it would pass design review at Apple, Microsoft or Adobe. Fix the weakest spot and look once more.

Show the user a screenshot with a few short sentences. Name changes they did not ask for and anything you could not test, such as the target platform.

When the user corrects something, find the rule behind it and apply it to the whole tool. If this skill lacks it, offer to add it: a general look goes into section 2, behavior into the section it belongs to, rules for one kind of page into its reference file. Replace the old rule instead of adding a second one, and keep this file short.
