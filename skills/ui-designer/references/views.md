# Views and lists

For every main view, overview, list with details, side panel and tool with several views. The house style in SKILL.md still applies. Where this file differs, it wins.

| Element | Default |
| --- | --- |
| Views | One for each kind of work, switched in the rail. The active one has the accent, and clicking it again does nothing |
| Own window | Only settings and dialogs. A history or a list of results is a view |
| Action bar | At the top of the view, icon above a short name. Main action first and filled, then by frequency. A line before actions that only open something |
| Counters | At the right end of the action bar: icon, number, small gray name. A click filters the list, zero is gray |
| Side panel | The list the view works with, at the left. Its header can be dragged to dock it at another edge or let it float |
| List over time | A line with the name of the day and the date above each day. It stays in sight while scrolling |
| Person | Profile picture from the service in use, initials only if there is none, name beside it |
| Row for something people manage | From left to right: state dot, colored tile with the first letter, name with a quiet second line, tag of its group, number of new things |
| State dot | 8 px at the far left. Gray if all is fine, accent for something new, amber or red if it needs attention |
| Favorite | Yellow star after the name, in a group of its own at the top of the list |
| Group such as a project | Tag with its name in its own color on a faint tint of it |
| Heading inside a list | Small and gray with the number of items, then a thin line to the edge |
| Filter | Filter icon in the header of the list with a menu: all, one or several groups. Star beside it for favorites. Accent while active |
| New entry in a list over time | Small label "New" in the accent at the right, such as for commits |
| Branches in a commit list | Colored lines at the left with the profile picture of the person as the point |
| Adding | Row "Add" with a plus at the end of the list |
| Details | At the right, filled with a single click |

## Rows and colors

- The tile has the color of the item's group, so tile and tag belong together. It is gray without a group. In a list that has no groups at all, each item keeps a color of its own.
- Pick group colors automatically and keep them away from the accent and the state colors. Start with blue, violet and pink: `#5b9dff`, `#b48bf2`, `#ff8fc7` in dark and `#1b57b5`, `#7a3bb0`, `#a8286a` in light. Tag and tile have a background of 12 percent of that color on the color of the list. It is solid, so the text stays readable on a selected row. Give further ones the same brightness and the largest distance to those in use.
- The dot never stands alone. The second line or a tooltip says the state in words. Gray dots have the color of control outlines.
- The badge with the number needs a different background on a selected row, otherwise it vanishes there.
- When the panel gets narrow, the tag goes first and the tile keeps the color. The name goes last.
- "Add" stays visible at the bottom edge when a long list scrolls. Dropping files or folders on the list adds them too.
- A filter that is on must be noticed. The heading counts what is shown, such as "3 of 12", and the tooltip of the icon names the filter.
- "New" goes away once the entry was selected or the view was left. For things people manage, the state dot and the number already say it, so they get no label.
- Branch lines need a picture of at least 18 px and rows of equal height. The picture in the line replaces the one beside the name. Name the branch in a tag where it begins. If there is only one branch, leave the lines out.
- Files, commits, logs and tables have rows of their own. Tiles and dots are for things people manage, such as repositories, projects and servers.

## Use the full potential

A view that works but only shows the minimum gets sent back. Before building, write down two short lists and give every entry a place:

1. **Questions.** What does someone want to know on opening the view? For a list of repositories: which have updates, who changed what, what is not pushed yet, where is a problem.
2. **Actions.** Everything someone may want to do with one item, with several and with all. For a project: build, rebuild, clean, choose the configuration, run the result, open the folder.

- A single click on an item answers the most common question about it. A commit shows its message, person, date and changed lines. If only file names appear and the content needs a double click, the space is wasted.
- Right-click offers everything the item allows, the main action first. A menu with nothing but "Remove" is unfinished.
- The view opens on something worth seeing. Tabs go from result to setup, such as Output, Problems, Project, Setup. An empty tab is never the first one.
- Numbers of the whole list, such as updates and problems, make an overview quick to read. Leave out numbers that lead to no action.

## Actions in the right place

- Actions sit beside what they act on: for the whole window in the rail, for the list or the view in the action bar, for one file above that file, for a line or a selection in the right-click menu.
- A main action at the bottom left, or in a corner far from the list it belongs to, is easy to miss.
- No collecting button such as "Options" or "More" beside real actions if the right-click menu already has its entries.
- A button whose result depends on a choice shows the current choice next to it, with an icon for each one. An arrow alone hides that there is a choice.
- Manage items where they are used. Adding, removing and limits of a list belong to its view, and the old page in the settings goes.

## Ways in and out

- Go through every way a page can be opened: at the start, from a list, from the history, by another tool. The button at the end leads back to where the user came from and says "Back". It says "Close" and ends the tool only if the tool was started for this item.
- A click in the list always brings that item to the front, also when another tab was open.
- Details people come back to, such as search results or a definition, open as tabs beside the content, not as popups that cover it. Each tab can be closed and has back and forward with its own history. Offer both the same tab and a new one.
- Starting without a file opens the overview. Starting with a file opens the file.
- The side panel is open at every start, whatever was hidden last time. Its size and place are remembered, an icon in the rail hides it, and "Reset layout" restores the default.

## News and missed events

- Something that happened in another view puts a dot on the icon of that view in the rail: red for a failure, amber for attention, accent for news. The tooltip says what it is, such as "Builds, 1 failed". It goes away when the view was opened. There is no bell and no collection of messages.
- After an update, a dot in the accent marks each new function where it is. It goes away with the first use, and at the latest with the next update. A new function inside another view also marks the icon of that view. No window at the start.
- If an icon has several reasons for a dot, show the most serious one.

## Running tasks

- A task people want to follow, such as a build or patching several repositories, gets its own screen in the view it belongs to, with steps, progress and errors.
- Tasks that only have to be named, such as fetching in the background, stand as "2 tasks" at the right of the status bar. A click opens a short list with name and progress.
- Never show the same task in both ways at once in one view.

## Many items

- Plan for ten times the items there are today. Search, filters and groups keep a long list usable. Draw only the visible rows and load the rest in the background.
- A compact map, such as small squares for each item, keeps a fixed number and shows the most relevant ones. Order them by a rule that can be said in one sentence, and tell the user that rule.
- Work on several items gets its own tab: ring with percent, one row per item with its steps, the failed one with a button that leads to the cause. If the tool closes afterwards, count down visibly, such as "Closes in 5 s", with a way to stop it.

## Lists that look cheap

A list came back as cheap because the same colored icon stood in every row. Check the screenshot for that and for faults of the same kind:

- The same colored icon in every row, above all a green check for "nothing to do"
- A fact twice in one row, such as an arrow at the left and the same arrow in a badge at the right
- Headings with only one item below them
- Code font for words that are no code, such as "3 h ago"
- Everything equally bright, so the name does not stand out
