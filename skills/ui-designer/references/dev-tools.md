# Development tools

For apps that work with patches, Git, GitHub, builds, tests and code editing. Code views and commit lists have more rules in `code-views.md` and `views.md`. The house style in SKILL.md still applies. Where this file differs, it wins.

| Element | Default |
| --- | --- |
| New patch or file arrives | Line at the top of the window: icon, "New patch for launcher", Open and an x. After that a dot on the view it waits in |
| Waiting patches | List "Waiting 3" at the top of the side panel, oldest first, with the time |
| To-dos after applying | List that opens when the patch was applied, with round checkboxes and a "Run" where the tool can do it |
| Branches | Tree in the side panel below their repository, current one in the accent |
| Conflicts | List of all conflicts at the left, both versions of the selected one at the right with a checkbox each |
| Own commit | Changed files with checkboxes in the side panel, message and Commit below them |
| Part of a file | Click on line numbers, chosen lines get the accent and a check |
| Who changed a line | In the hover card only: picture, name, time, title of the commit |
| Old versions of a file | Menu beside the file name with the time of the version shown |
| Checks on the server | One icon at each commit, beside the time |
| Issues | Board with columns such as Open, In work, Done |
| Error in the code | Wavy red line under the exact spot, text in a card on hover |
| Test results | Tree by file with "2 / 3" at the right of each file |
| All files of a repository | Folder tree in the side panel |
| Editing code | Full editor in a tab of its own |
| Steps of one click | List with switches, order by dragging |
| Publishing a version | One page with version, name, notes and files |
| Assistant or terminal | View of its own in the rail |

## Patches

- The line at the top never takes the focus and never covers anything. If the view already has a filled main button, Open is plain accent text, so two buttons do not compete. Open leads to the patch, the x leaves it waiting. Several arrivals share one line, such as "3 new patches". If the window is in the background, mark the taskbar icon too.
- Only one patch from the list is shown at a time. After it is done, the next waiting one opens. Removing one from the list does not delete its file.
- Something that must happen before applying is a warning beside the main button, not a to-do for later. The tool does not close by itself while a to-do is open, and open ones can be found again in the history.

## Git

- The branches of a repository open with a small arrow behind the branch name in its second line. Only one repository is open at a time, so a long list stays short. A click shows a branch, "Switch" is in the right-click menu and on double-click. If changed files block the switch, say which ones and offer what to do with them.
- A conflict is done when at least one version is ticked. Ticking both keeps both in the order of the clicks. The list shows what is left, such as "Conflicts 2", and the main button stays blocked until it is empty. A version written by hand opens in the editor.
- The Commit button names the number, such as "Commit 2 files". The message field grows up to six lines and warns before a very long first line. A draft of the message survives closing.
- Dragging over line numbers chooses several lines, and a click on the colored mark beside a block chooses the whole block. The file then has a half-filled checkbox in the list.
- For code without a name to hover, the card of the last change opens over the line number.
- An old version of a file says so beside its name in amber and is read-only. "Now" is always the first entry of the menu.

## GitHub

- Only what needs a look has color: a red cross for failed, an accent spinner for running. Passed is a quiet gray check, because green in every row is noise. A click opens the steps with their time and the log of the failed one.
- Boards are the exception to the rule against cards. A card has the title, the repository as a tag and the person. Moving a card changes the issue on the server, so offer Undo. Details open at the right.
- The publishing page fills in everything it can: next version number, notes from the changelog, files from the last build. Problems such as a version that exists already stand beside their field. Publish is at the bottom right and asks once, because others see it at once.

## Builds and code

- Opening an error from the list of problems shows its card at once, so nobody has to find the spot with the mouse. The card has the full text and the copy action. Errors have marks beside the scrollbar, and hotkeys go from one to the next.
- Files with failed tests come first and are open, files without failures are closed. The first line of the failure stands below the test. "Run again" exists for one test, one file and all failed ones.
- The editor tab has `*` while it is not saved, and saving goes back to the comparison with the new text in it.
- In the list of steps, an order that cannot work is not possible, such as push before commit. A step that needs another one switches it on too and says so. The main button always names what will happen.
- An assistant in its own view gets context from other views with one click, such as an error or an annotation. Its icon in the rail gets an accent dot when it is done and an amber one when it waits for an answer.
