# Other calendars

Calendars without a part in the evaluation still have hours. They stand in one line at rest, all of them
in a list, and one of them on the strip.

## Line

The line stands in the middle between `Heights.others` and `Heights.strip`. `Heights.calendars` is its foot,
5 below this middle.

| Element | Place | Text |
| --- | --- | --- |
| time | `left` | 15 `soft`: "This week", "October" or "2026", the period that the strip frames |
| calendar | 18 behind the element before it | name 15 `soft`, 6 behind it its hours 15 semibold `ink` |
| rest | ends at `right` | 15 semibold `ink`: "+2" |

- As many calendars stand there as fit when all their figures are as wide as possible: "8.8" in a week,
  "88.8" in a month, "888.8" in a year. So none of them comes or goes while the strip runs.
- A long name ends with "…". It is at most 130 wide, and less when two calendars would not fit otherwise.
- A calendar without hours in this period keeps its place with "–".
- When a figure changes its width, what stands behind it follows by spring 0.36 and never overlaps.
- The line has gone while the week is open, the days on site are open or the settings are open. It goes in
  0…0.18 of `opening`, in 0…0.25 of `settings` and in 0…0.4 of `share`.

Boxes: a calendar from 9 before its name to 9 behind its hours, "+2" 44 wide up to `W` − 8, both as high
as the line.

## List

A tap on "+2" shows all calendars in place. The rows of month and year get as narrow as with the week
open, and the strip begins below the last line. `Heights` and `Room.calendarCells` say where everything
is.

```text
October          152.8 / 151.2    │          59 %
2026           1,427.3 / 1,672    │          63 %
──────────────────────────────────────────────────
This week ⌃
──────────────────────    ────────────────────────
Training           6.3    Study                  3
──────────────────────    ────────────────────────
Errands              2    Family               1.5
══════════════════════════════════════════════════
```

- The time is the header. It rises until its foot is 25 below `others`, and a chevron up comes 14 behind
  it, its middle 5 above the foot. The whole width closes the list, from 9 above `others` down to the first
  row. The header stays in a year in which no other calendar has an event.
- Two columns with 28 between them, filled row by row. The first row begins 34 below `others`. A row is
  34…44 high, as the space allows. A hairline in `line` lies above each cell.
- There are as many rows as the calendars with events in the year need. So nothing moves while the strip
  runs through a year, and into another one the rows and the strip go with spring 0.48. So they do for a
  week that lies in two years when a calendar has events only in its days of the other year, because the
  list names that one too, but only beside this week.
- A cell has the name at its left, 15 `soft`, and the hours at its right, 15 semibold. The foot is 5 below
  the middle of the row. The box of a cell is 8 wider at both sides.
- 6 stay free between the last row and the strip, and the strip stays at least 80 high. When there are
  more calendars than cells, the last cell says "+3", which are all that are not on this page, and leads to
  the next ones. After the last page comes the first one. A page goes as the calendars of the line do, and
  the next one comes as the list does. The hours of another week change at once.
- A row that is no longer needed fades while the strip rises over it.

| Time | Opening, 0.5 s |
| --- | --- |
| 0…0.08 s | the calendars of the line fade |
| from 0.04 s | rows and strip make room, spring 0.48 |
| 0.15…0.3 s | chevron comes |
| from 0.18 s | the rows of the list come one after another, 0.03 s apart. Each takes 0.14 s and falls 8 into its place |

Closing is the same way back in 0.36 s. The strip takes its room back once the rows have gone, 0.216 s
after the tap. `Pose.list` waits for that, also when the settings open, but not for rows that have not
come yet.

From an open week the rows go straight to their places above the list. They stay clear of the days that
fold up, and the strip stays clear of the rows. The way back is the same.

## One calendar on the strip

A tap on a calendar, in the line or in the list, shows its hours on the strip. Everything above the strip
stays as it is.

- The strip has one block for each week: `siteAway` beside the glass and `soft` in it, upper corners 3,
  without days in it. It is as wide as the column of a week.
- The longest week of this calendar takes 0.69 of the strip without its upper 14, so it stays clear of the
  head of the cursor. A calendar with less than 2 hours in every week is drawn as if its longest had 2.
- Days, target and ring fade away, and the hairline of the cursor ends 3 above the block. Between two
  weeks it goes evenly from one block to the other.
- The hours of each week stand in place of its date. A week without hours has nothing there, but the week
  that is read has its date, which goes on the way to the next week. In a year each month has its sum.
- In an open month only the days of this month count in the hours of a week, as on its page. The block has
  all of its days.
- A line in `ink`, `Design.Line.target` thick, lies 8 below the foot of the name and the hours of this
  calendar; in the list it is as long as the name.
- All of this comes and goes with spring 0.42, and the blocks grow out of the line of the columns and sink
  back into it. From one calendar to another the blocks go to their new heights with spring 0.57, also
  when a third one is asked for on the way.
- A calendar on the strip always stands in the line. If there is no place for it, it takes the first one.

The same calendar touched again closes it, and so does `Step.back`. Both lead to what was there before: to
the list when it was open, otherwise to the line. The list stays open while a calendar is on the strip.
