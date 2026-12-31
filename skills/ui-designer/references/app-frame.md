# App frame

For new tools and redesigns, and whenever a job touches the title bar, first start, login, updates, app icon or theme. The house style in SKILL.md still applies. Where this file differs, it wins.

| Element | Default |
| --- | --- |
| Title bar | Own bar in the app color, the only line at the top: app icon, tabs or page name, page actions such as refresh, window buttons |
| Menu line | None. The rail replaces it |
| Rail | Top: menu, side panel, tools for the whole window. Bottom: the views in the order of work, with the history last. Settings at the very bottom |
| Settings | Gear icon, opens a window of its own |
| First start | Straight into the tool. The empty screen offers the first action |
| Hotkeys | Page in the settings, each one can be changed |
| Login | Form centered in the window: app icon, name, password, one filled button. No picture |
| Update available | Download icon with a green dot above the settings icon in the rail, version in the tooltip |
| Working in background | Progress bar on the taskbar icon |
| Finished in background | Small green mark on the taskbar icon, no popup |
| Theme | Follows the system, can be changed in the settings |
| App icon | Cyan symbol on a dark rounded tile |

## Rules

- An own title bar must behave like the system one: drag to move, double-click to maximize, snapping and the snap menu of Windows 11, right-click menu, correct button size at every scaling. If the framework cannot do that reliably, use the system bar in the matching dark color and put tabs or page name with the page actions in one line below it.
- If the tabs do not fit, they scroll or collect behind an arrow, they do not get a second line. The window title still carries the file name for the taskbar.
- When a menu line is removed or left out, no command may get lost. List all commands and give each one a home: pages in the rail, actions on the page they belong to, actions for one item in its context menu, settings behind the gear at the bottom of the rail, and hotkeys, updates and About inside the settings.
- If a tool really has more commands than fit this way, such as an editor, add one menu icon at the top of the rail instead of a menu line.
- Ask for a missing setting at the moment it is needed, not in a setup. Find paths and programs automatically where possible.
- Login: Enter submits, the first field has focus, password managers and pasting work, the password can be shown. A failed login keeps the name and does not say which of the two was wrong.
- An update never interrupts and never installs without a click. Clicking the icon shows what is new and an Install button.
- Mark the taskbar icon red if a background task failed. The mark goes away when the window is opened.
- Build both themes from the start with the values in SKILL.md, and switch live when the system changes, without a restart.
- Draw the app icon separately for 16 and 32 px with fewer details, and check it on a light and a dark taskbar.
- Start the main window maximized if the work needs the space. Other windows with lists, code or long text can be resized, start large enough to read in, and remember size and position. The column people read is wider than the list they choose from.
