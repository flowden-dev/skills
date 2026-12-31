# Controls and editing

For checkboxes, switches, sliders, dates, secrets, hotkey fields, suggestions, search results, renaming, dragging and table values. The house style in SKILL.md still applies. Where this file differs, it wins.

| Element | Default |
| --- | --- |
| Checkbox | Round, 16 px. On: filled with the accent and a check. Off: outline only |
| Switch | Filled with the accent when on, gray when off: `#6a6a70` in dark and `#85858b` in light. The knob has the color of text on the accent when on, and white when off |
| Slider | Thin line, filled up to the knob. Plain number with its unit at the right |
| Date | Field with a calendar icon that opens a calendar. Typing works too |
| Secret such as a key | Dots, with an eye and a copy icon at the right |
| Suggestions while typing | Icon and name below the field, no further details |
| Found word | Background in the accent with the text color for the accent. Yellow `#ffd84a` with dark text if there is no accent or it does not fit there |
| Search results | Grouped by file with the number of matches. Line number and text below, each group can be closed |
| Path | Parts with arrows between them, each one clickable, the last one in the normal text color |
| Facts about an item | Small gray name above the value, in two or more columns. Add an icon where it is recognized faster than the word |
| List or tiles | One icon that shows the view a click leads to, with a tooltip such as "Show tiles" |
| Pictures in tiles | Name below each picture |
| Close button of a tab | Always visible |
| Edge between two areas | The line lights up in the accent under the mouse and while dragging, and the pointer changes |
| Changing the order | The row itself moves with the mouse, and the others make room at once |
| Renaming | Small dialog with the old name selected |
| Value in a table | Double-click opens the cell |
| Setting a hotkey | Click the row, "Press keys" appears in it, press the keys |

## Rules

- Round checkboxes always contain a check when they are on, never a dot. A dot would look like a choice of one, and for that there is the dropdown.
- The eye switches the secret on with one click and off with the next. Never ask people to hold a button to keep something visible. The copy icon works while the secret is hidden, and the secret is hidden again when the page opens the next time.
- Tabs that are hardly ever closed, such as fixed pages, have no close button or show it only on the active tab. Showing it only under the mouse is a rare exception for editors with very many tabs. The middle mouse button closes a tab too.
- A match that is selected right now stands out from the other matches, for example with an outline in the text color.
- A path that does not fit loses its middle parts first. They open from a "…".
- Renaming: Enter confirms, Esc cancels, the ending of a file name is not selected. A name that is taken or not allowed is reported below the field before anyone confirms.
- Table values: Enter and Tab save, Tab goes on to the next cell, Esc brings the old value back. A line under the value on hover shows that the cell can be edited. A wrong value stays open with the reason below it.
- Dragging: Esc puts the row back. Near the edge the list scrolls along. The row starts at its drag dots.
- Setting a hotkey: Esc cancels, Backspace removes the keys. If they are taken, name the other action and offer to move them.
- A slider also takes the arrow keys and the mouse wheel while it has the focus. If people need an exact number, use a number field instead.
- Choose the format of a date from the system. For a period, such as in statistics, offer ready choices such as "7 days" first.
