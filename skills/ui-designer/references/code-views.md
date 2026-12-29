# Code views and comparisons

For code views, looking up names in code, and comparing code or pictures. The house style in SKILL.md still applies. Where this file differs, it wins.

| Element | Default |
| --- | --- |
| Code font | IBM Plex Mono, bundled if the license allows, else the system code font. 13 px, line height about 1.6, no ligatures |
| Comparing code | Old at the left, new at the right, scrolling together. Whole changed line tinted, the exact change inside it a bit stronger |
| Changed lines | `-3` in red and `+12` in green, aligned right. A zero is left out |
| Comparing pictures | One picture with a slider in the middle, "Before" at the left and "After" at the right on small dark labels |
| Card over a name in code | Declaration with its class, the comment above it, a few lines around it, file and line, number of uses |
| Declaration and references | Tab beside the comparison, titled with the name |

| Code color | Dark | Light |
| --- | --- | --- |
| Keyword and type | `#c792ea` | `#7a3bb0` |
| Function | `#3fdcf5` | `#006f84` |
| Text in quotes | `#ffd166` | `#7d5700` |
| Number | `#ff8f6b` | `#a33d17` |
| Comment | `#a3a3a8` | `#5f5f64` |
| Added line | `#1d3a2d` | `#d3eee0` |
| Removed line | `#45222a` | `#f8dde2` |

## Rules

- Below about 900 px of width for both sides, show the comparison one below the other with - and + in front.
- Empty space on one side is hatched or slightly lighter, so nobody takes it for an empty line. Marks beside the scrollbar show where changes are.
- Files that are only new or only deleted use one pane over the full width.
- Pictures: both sides have the same zoom and position. The slider also moves with the arrow keys. Offer side by side when the sizes differ. Transparent areas get a quiet checker pattern, and tiny pictures are enlarged with hard pixels.
- The card answers "what is this" without opening another file. An enum value shows its number and its neighbors, a short function its body. If a change touches the declaration, the old one is there in red. Leave out what does not help to understand the code.
- The card and the lookup work in every view that shows code, also for changes that are already applied.
- From the comparison, a lookup opens a new tab. Inside a lookup tab it stays there. Right-click offers both.
