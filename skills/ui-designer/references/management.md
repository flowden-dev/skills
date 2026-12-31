# Management pages

For desktop admin tools that list, edit and control things: users, servers, entries, permissions. The house style in SKILL.md still applies. Where this file differs, it wins.

| Element | Default |
| --- | --- |
| Overview | Cards of equal size: circle or icon, name, one quiet line, state. A table in the cases below |
| Person | Profile picture in a circle, initials only if there is none, name, role as quiet second line |
| State | Colored word such as "Active", "Locked", "Invited" |
| Opening an entry | Own page with a back arrow and the path, such as "Users / Ben" |
| Editing | Dialog with Cancel and Save, title such as "Edit Ben" |
| Actions of one entry | Menu behind three dots |
| Selecting several | Checkbox appears on hover |
| Actions for several | Floating bar at the bottom center with count and icons |
| Adding | Row "Add" at the end of the list. With cards, a last card with a plus |
| Many entries | Pages, with the total count |
| Filter and sort | In the column header, filter icon in the accent while active |
| Form | Two columns, small label above each field |
| Wrong input | Red line and short red text below the field |
| Page edited directly | Bar at the bottom after the first change, with "1 change", Undo and Save |
| Long form | Step by step with numbered steps |
| Permissions | One role per user in a dropdown |
| Risky actions | In the menu, last, red, below a line |
| Final delete | Dialog that names the item and says "Cannot be undone", with Cancel and a red Delete |
| Change history | Timeline with icon, change, person and how long ago |
| Server control | Icons in each server row: start or stop, restart, console |

## Cards or table

Cards suit up to about 30 entries that people recognize by name, such as a team or servers. Use a table when people compare values, sort, handle many entries or need more than three facts each. Offer both only if both are really used. Column filters need a table. With cards, put the filter icon into the rail. Everything else in this file works for both.

## Rules

- Do not make people pay twice for one edit. The Edit action is in the menu of the overview and on the entry's page, and both open the same dialog.
- Use dialogs for up to about six fields, in one column if the dialog is narrow. For more, use the entry's own page with the change bar. Use steps when creating something long. When editing it later, show all sections at once so nobody clicks through steps for one field.
- Going back keeps page, filters, sorting and scroll position. Leaving with unsaved changes asks first.
- As soon as one entry is selected, show all checkboxes. Shift selects a range, Esc clears. Checkboxes also appear on keyboard focus and are always visible on touch screens.
- "Select all" says whether it means this page or all results. The floating bar never covers the last entry, so leave space below the list.
- Check input when the user leaves the field, not while typing. Saving with errors jumps to the first one. Keep everything typed if saving fails.
- If an entry can be restored, delete at once and offer Undo. The final delete dialog is only for what is really gone. Focus starts on Cancel. For several entries it shows the count and the names. Say what else is lost, such as "Also deletes 12 backups".
- Stop and restart ask first if people are connected, such as "Stop Web 1? 48 users online". While it runs, the row shows a spinner and "Stopping", and its icons are blocked.
- Hide actions a person may never use. Disable actions that are only blocked right now, with the reason in the tooltip.
- If someone else changed the entry in the meantime, say so before saving and do not overwrite it silently.
- The history shows old and new value in the details of a change.
