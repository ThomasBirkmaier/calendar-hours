# Other calendars

Calendars without a part in the evaluation still have hours. They stand in one line at rest, all of them
in a list, and one of them on the strip, with its events above it.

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
  0…0.18 of `Heights.opened`, in 0…0.25 of `settings` and in 0…0.4 of `Pose.shareAbove`. Meanwhile
  `HomeFigures.coveredOthers` has its texts.
- When every calendar has a part in the evaluation, there is no line and no hairline above it. The space
  stays, so a calendar that comes later moves nothing.

Boxes: a calendar from 9 before its name to 9 behind its hours, "+2" 44 wide up to `W` − 8, both as high
as the line.

## List

A tap on "+2" shows all calendars in place. The rows of month and year get as narrow as with the week
open, and the strip begins below the last line. `Heights` and `Room.calendarCells` say where everything
is.

```text
October          152.8 / 151.2    │           59%
2026           1,427.3 / 1,672    │           63%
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
  the next ones. After the last page comes the first one, and `Screen.listPage` counts them. A page goes as
  the calendars of the line do, and the next one comes as the list does. The hours of another week change
  at once.
- A row that is no longer needed fades while the strip rises over it.

| Time | Opening, 0.5 s |
| --- | --- |
| 0…0.08 s | the calendars of the line fade |
| from 0.04 s | rows and strip make room, spring 0.48 |
| 0.15…0.3 s | chevron comes |
| from 0.18 s | the rows of the list come one after another, 0.03 s apart. Each takes 0.14 s and falls 8 into its place |

Closing is the same way back in 0.36 s. The strip takes its room back once the rows have gone, 0.216 s
after the tap. `Pose.list` waits for that, also when the settings open, but not for rows that have not
come yet, and not for events: they need the same room, so with them the strip sets out at once.

From an open week the rows go straight to their places above the list. They stay clear of the days that
fold up, and the strip stays clear of the rows. The way back is the same.

## One calendar on the strip

A tap on a calendar, in the line or in the list, shows its hours on the strip and its events above it.

- The strip has one block for each week: `siteAway` beside the glass and `soft` in it, upper corners 3,
  without days in it. It is as wide as the column of a week.
- The longest week of this calendar takes 0.69 of the strip without its upper 14, so it stays clear of the
  head of the cursor. A calendar with less than 2 hours in every week is drawn as if its longest had 2.
- Days, target and ring fade away, and the hairline of the cursor ends 3 above the block. Between two
  weeks it goes evenly from one block to the other.
- The hours of each week stand in place of its date. A week without hours has nothing there, but the week
  that is read has its date, which goes on the way to the next week. In a year each month has its sum.
- The hours are those of the events on the page of the same time: overlapping events count once, and of an
  event over the end of a week each week has its part. In an open month only the days of this month count in
  the hours of a week. The block has all of its days.
- All of this comes and goes with spring 0.42, and the blocks grow out of the line of the columns and sink
  back into it. From one calendar to another the blocks go to their new heights with spring 0.57, also
  when a third one is asked for on the way.
- A calendar on the strip always stands in the line. If there is no place for it, it takes the first one.

The same calendar touched again closes it, and so does `Step.back`. Both lead to what was there before: to
the list when it came from there, otherwise to the line. A tap on "+2" brings the list in place of the
events and closes the calendar for good.

## Its events

The rows of month and year get as narrow as with the week open and the strip gets lower. The events of the
period that the strip frames stand between them. `OtherCalendarPage` has the texts.

```text
October          152.8 / 151.2    │           59%
2026           1,427.3 / 1,672    │           63%
──────────────────────────────────────────────────
This week  Training 6.3 ⌃  Study 3             +2
──────────────────────────────────────────────────
Tue 13   Evening run                18:30 – 20:00
──────────────────────────────────────────────────
Wed 14   Strength                   07:00 – 08:00
         Stretching                 20:00 – 20:30
──────────────────────────────────────────────────
Sat 17   Long ride along the        09:00 – 12:18
         river and home
══════════════════════════════════════════════════
the strip with the hours of Training
```

**Header.** The line of the calendars rises, with its foot at `Heights.calendars`. So every other calendar and
"+2" stay one tap away.

- A chevron up comes 14 behind the hours of the open calendar, its middle 5 above the foot. While it is
  there, the rows of month and year have none, also when one of them is open. It keeps its frame.
- The open calendar has its whole name. Where the name needs more room, the calendars behind it leave the
  line first and the time goes next. Only a name that is too long for the line alone ends with "…", at the
  same letter for all hours, because `OtherCalendars.widestHours(of:)` gives them one digit more. It stands in
  full in a row of its own above the list then, at `left`, 15 in `soft`, and does not scroll.

**Rows.** `Room.eventGrid(_:in:)` gives an `EventGrid`. Its `space` begins below the foot of the line, on the
whole way as well, and ends at the strip. A row holds one event. It is `EventGrid.row` high, with the foot of
its text 5 below the middle, `EventGrid.foot` below its top.

| Element | Place | Text |
| --- | --- | --- |
| weekday | `left` | 15 medium, `ink`: "Tue"; bold for today |
| date | ends at `EventGrid.dates` | 15, `soft`: "13", in a year "13 Oct"; semibold and `now` for today |
| title | from `EventGrid.titles` to 14 before the times | 15, `ink`; a longer one goes on in further lines, and each makes the row `EventGrid.line` higher |
| times | end at `right` | 15, `soft`: "18:30 – 20:00", or "6:30 – 8:00 PM" |

- The weekday and the date stand in the first row of a day only. A hairline in `line` lies above each day
  and none between the events of one.
- With less than `EventGrid.leastTitle` beside its times, a title that needs more has them below it: from
  `EventGrid.titles` on, one line further down. So a long time never makes a title narrow. It happens in a
  year on a narrow screen with twelve hours.
- Without events the first row says "No events" at `left`, 15 in `soft`.
- The space is the same for any number of events, so nothing moves from week to week. A hairline in `line`
  lies at its top and stays there, and below it the rows scroll. `EventGrid.list(of:below:)` gives the box in
  which they are seen. Where they go on, it ends with a whole line, which dissolves in `ground` over 14.
  Once a finger moves the list, it uses all of the space, until it follows the strip again.
- The list begins with the week that is read, at the day `OtherCalendarPage.first`, in a month and in a year
  as well. While the strip runs, the events change in the same frame as the hours in the line. In an open
  month or year the list follows the cursor in 0.42 s, unless a finger holds it.
- Near its end it begins a little earlier, so that its last days fill the space. A list that has room as a
  whole always begins with its first day.
- A year can have hundreds of events. `CalendarDay` makes its texts when they are asked for, so the view asks
  only for the rows that are seen: a `LazyVStack` with the days as its elements.
- Nothing in a row can be touched. The box of the open calendar closes them, as everywhere.

**Coming and going.** `Pose.events` leads, with spring 0.48. The strip, the rows and the line go with
`Heights`.

| In this part of `events` | What happens |
| --- | --- |
| 0…0.3 | the remaining days of the month go, with `Heights.narrowing` |
| 0…1 | the chevron comes |
| 0.3…0.62 | the first row of events comes and falls 8 into its place |
| 0.05 later each, up to the seventh | the next rows do the same |

They go the same way back. From one calendar to another the rows switch at once, because the line above them
stays where it is.

**From the list of all calendars.** The events take the place of the list, and the list comes back when they
close. Its cells and the chevron behind the time fade in the first 0.08 s. The time and the rows of month and
year stand alike in both, and `Pose.list` and `Pose.events` are 1 together on the whole way, so they stay
where they are. The calendars of the line come behind the time in 0.6…0.9 of `events`, with the chevron behind
the open one. The strip goes from one height to the other with spring 0.48, and the events come in the parts
of `events` above. Back it is the same: the events and the calendars of the line fade in 0.08 s, then the
cells and the chevron come as they do when the list opens.
