# Calendar grid

## Shift title, icon and color

A shift looks like its type unless it has its own `title`, `icon` or `color` (nullable columns of `shifts`; `title` and
`color` since schema v6, `icon` since v7).
`ShiftAppearance.of` resolves both for the grid, the day popover, the shift sheet and reminders. Without its
own icon a shift uses the initials of its own title, or the icon of the type. An empty value or a value equal to what the
shift would show anyway is saved as `null`, so the shift follows the type (or its own title) again. Reports stay grouped by type and use the title and color of the type.

## How a day is filled

Week heights are calculated from the minimal items only (`dayItemsFor`, `fillWeekHeights`) and do not depend on text.
`expandDayItems` then distributes the free height of the week inside each day:

1. start time of every shift that is not all-day;
2. shift titles instead of icons, only when the whole title fits without splitting words (skipped in compact mode);
3. event titles, one line at a time in turn, so several events share the space (skipped in compact mode).

Settings → "Compact mode" (`AppSettings.compactCalendar`, off by default) keeps the icon for every shift and every event
on one line with an ellipsis in the first font size, however much space is free. The start time behaves the same in both
modes.

Text is measured by `CellTextMeasurer` with the system font scale. Smaller font sizes are tried before a shift title
falls back to the icon or an event title splits a word. Sizes and limits are in `layout/month_layout.dart`.

## Animation and font scale

Items are expanded for the final week height. When a week changes height, `AnimatedContainer` animates the box while the
row of days is laid out at the target height (`OverflowBox`) and clipped (`ClipRect`), so days never overflow mid-animation.

The system font scale never crops text: the start time, the shift icon, the day number and the "+N" counter shrink with
`FittedBox(fit: BoxFit.scaleDown)`, and an event line that has not grown keeps one line with an ellipsis and caps its text
scale so that the line height stays inside the item. Nothing changes at scale 1.0.

`MonthGrid` keeps its `CellTextMeasurer` between builds (for example when a day popover changes the selected day) while
the base style, text scaler, direction, bold text and cell width are equal. Sizes are measured lazily: the next smaller
size is measured only when the previous one breaks a word.

## Paint mode

Tapping a day that already has the selected type removes it at once. A confirmation is shown first when something
would be lost: the shift has its own title, icon or color, notes or files, or the day has several shifts of that type.
Changed time, pay or location do not count, because they are copied into a shift when it is created.
