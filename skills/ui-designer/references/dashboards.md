# Dashboards and charts

For dashboards, monitoring and single charts inside a desktop app. The house style in SKILL.md still applies. Where this file differs, it wins. Load a chart skill such as dataviz if there is one, for correct chart types and scales.

| Element | Default |
| --- | --- |
| Page | Key numbers in a row on top, charts below, details and logs last |
| Amount | A lot on one screen, in an even grid divided by thin lines, no cards |
| Navigation | Icon rail with tooltips, page name on top of the content |
| Filters | One row above everything they affect: time range as buttons such as `1 h`, `24 h`, `7 d`, the rest as dropdowns |
| Key number | Icon and big number, small gray name above, arrow with percent below if there is a trend |
| Trend | 2 px line without fill, faint horizontal grid lines only |
| Several lines | One color each, names with colored dots above the chart |
| Comparison | Lying bars, longest first, name above and value at the right |
| Shares | Donut with names beside it |
| Activity over a year | One small square per day in columns of weeks, empty days in the divider color, busy ones in four steps up to the accent. Count and date on hover, a click shows that day |
| Usage, such as CPU or disk | Lying bars from 0 to 100 percent |
| Server status | History bars per service with uptime, current state as an icon beside the name |
| Tables | Plain numbers, no bars or tints in cells |
| Log entries | Colored icon, message, time at the right |
| Hover on a chart | Vertical line, point and tooltip with value and time |
| Live data | Green dot with "Live" |
| Alert | Red line across the top with a close button, amber for a warning |

Chart colors in fixed order: cyan, amber, violet, pink.

- Dark: `#1ba3bb`, `#c98500`, `#9085e9`, `#d55181`
- Light: `#008ba3`, `#b06a00`, `#6a5bd0`, `#c2417a`

They are calmer than the accent, so charts do not outshine the main action. A series keeps its color on every page.

## Rules

- A full screen still needs order. The most important number is top left, equal things have equal size, and every number helps someone decide something. Leave out the rest.
- Color a change by its meaning, not its direction. More users is green, more errors is red, gray if neither. The tooltip names the compared period.
- With more than four lines, use small separate charts or group the rest as "Other". A donut takes up to five parts. For more parts or close values, use lying bars.
- Upright bars are only for values over time, such as per day.
- Bars start at zero. A chart has one vertical scale, never two. Show the unit once.
- If live data stops, turn the dot amber and show the age, such as "40 s ago". A frozen page that says "Live" is the worst fault a dashboard can have.
- Show at most two alerts, the most severe first, and the rest behind a count. A closed alert that is still true stays as an icon in the header.
- Updates must not move the layout or reset scrolling, filters or an open tooltip. Use digits of equal width.
- Show "No data" for a gap, not a zero, and break the line there.
- Squares for a year keep their size. In a narrow area show fewer weeks, the newest at the right, instead of cutting them off or scrolling.
