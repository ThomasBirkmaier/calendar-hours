# Other calendars

Calendars without a part in the evaluation still have hours. They stand in one line at rest, all of them
in a list, and one of them on the strip, with the hours of its titles above it. While a month or a year is
open, "Work" stands before them and opens the titles of work in the same way.

A calendar that is [left out](settings.md#other-calendars) is none of them. No line, list, page, title or menu
names it, "+2" does not count it, and only the settings say that there is one. The figures of work stay.

## Line

The line stands in the middle between `Heights.others` and `Heights.strip`. `Heights.calendars` is its foot,
5 below this middle.

| Element | Place | Text |
| --- | --- | --- |
| time | `left` | 15 `soft`: "This week", "October" or "2026", the period that the strip frames |
| [Work](#work) | 18 behind the time, only while a month or a year is open | 15 `ink`: "Work" |
| calendar | 18 behind the element before it | name 15 `soft`, 6 behind it its hours 15 semibold `ink` |
| rest | ends at `right` | 15 semibold `ink`: "+2" |

- As many calendars stand there as fit when all their figures are as wide as possible: "8.8" in a week,
  "88.8" in a month, "888.8" in a year. So their hours let none of them come or go
  while the strip runs.
- A long name ends with "…". It is at most 130 wide, and less when two calendars would not fit otherwise.
- A calendar without hours in this period keeps its place with "–".
- When a figure changes its width, what stands behind it follows by spring 0.36 and never overlaps.
- Between a long and a short name of a month there can be room for one calendar more. It comes in its place
  from 0.18 s in 0.14 s, when the others are out of it. One that has no room any more goes at once.
- The line has gone while the week is open, the days on site are open or the settings are open. It goes in
  0…0.18 of `Heights.opened`, in 0…0.25 of `settings` and in 0…0.4 of `Pose.shareAbove`. Meanwhile
  `HomeFigures.coveredOthers` has its texts, also "Work" and the chevron of what is open below the settings.
- When every calendar has a part in the evaluation or is left out, there is no line and no hairline above it,
  except for "Work" while a month or a year is open. The space stays, so a calendar that comes later moves nothing.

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
● Training         6.3    ● Study                3
──────────────────────    ────────────────────────
● Errands            2    ● Family             1.5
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
- A cell has a dot of 8 in the colour of the calendar at its left, 8 behind it the name, 15 `soft`, and the
  hours at its right, 15 semibold. The foot is 5 below the middle of the row. The box of a cell is 8 wider at
  both sides.
- `Room.calendarDot(in:)` and `Room.calendarText(in:)` say where dot and texts stand. The dot begins with the
  hairline above it and stands in the middle of the row. It keeps its size with larger text, comes and goes
  with its row, and is there only where a tap has opened the list: not in the line, in the header, before
  "+3" or in the list for large text. In [page and sheet](mac.md#other-calendars-in-page-and-sheet) on a Mac
  it stands with all calendars, because nothing opens there.
- 6 stay free between the last row and the strip, and the strip stays at least 80 high. When there are
  more calendars than cells, the last cell says "+3", which are all that are not on this page, and leads to
  the next ones. After the last page comes the first one, and `Screen.listPage` counts them. A page goes as
  the calendars of the line do, and the next one comes as the list does. The hours of another week change
  at once.
- A row that is no longer needed fades while the strip rises over it.
- The open list closes with its last calendar, also below the settings: when each of them has got a role, is
  left out or has gone from the device. Nobody can leave out a calendar with only full days, such as
  birthdays, so once another one is left out it does not keep the list open.

| Time | Opening, 0.5 s |
| --- | --- |
| 0…0.08 s | the calendars of the line fade |
| from 0.04 s | rows and strip make room, spring 0.48 |
| 0.15…0.3 s | chevron comes |
| from 0.18 s | the rows of the list come one after another, 0.03 s apart. Each takes 0.14 s and falls 8 into its place |

Closing is the same way back in 0.36 s. The strip takes its room back once the rows have gone, 0.216 s
after the tap. `Pose.list` waits for that, also when the settings open, but not for rows that have not
come yet, and not for the titles of a calendar: they need the same room, so the strip sets out at once.

From an open week the rows go straight to their places above the list. They stay clear of the days that
fold up, and the strip stays clear of the rows. The way back is the same.

## One calendar on the strip

A tap on a calendar, in the line or in the list, shows its hours on the strip and its titles above it.

- The strip has one block for each week: `siteAway` beside the glass and `soft` in it, upper corners 3,
  without days in it. It is as wide as the column of a week.
- The longest week of this calendar takes 0.69 of the strip without its upper 14, so it stays clear of the
  head of the cursor. A calendar with less than 2 hours in every week is drawn as if its longest had 2.
- The days, the lines at their targets and the ring fade away, and the hairline of the cursor ends 3 above
  the block. Between two weeks it goes evenly from one block to the other.
- The hours of each week stand in place of its date. A week without hours has nothing there, but the week
  that is read has its date, which goes on the way to the next week. In a year each month has its sum.
- The hours are those of the events behind the titles of the same time: overlapping events count once, and of
  an event over the end of a week each week has its part. In an open month only the days of this month count
  in the hours of a week. The block has all of its days.
- All of this comes and goes with spring 0.42, and the blocks grow out of the line of the columns and sink
  back into it. From one calendar to another the blocks go to their new heights with spring 0.57, also
  when a third one is asked for on the way.
- A calendar on the strip always stands in the line. If there is no place for it, it takes the first one.

The same calendar touched again closes it, and so does `Step.back`. Both lead to what was there before: to
the list when it came from there, otherwise to the line. A tap on "+2" brings the list in place of the
titles and closes the calendar for good.

## Its titles

The rows of month and year get as narrow as with the week open and the strip gets lower. Between them stand
the titles of the period that the strip frames, each with its hours, and one of them opens into its events.
`OtherCalendarPage` has the texts.

```text
October          152.8 / 151.2    │           59%
2026           1,427.3 / 1,672    │           63%
──────────────────────────────────────────────────
October  Work  Leisure 38.3 ⌃  Study 12        +3
──────────────────────────────────────────────────
Strength                                     15.5
──────────────────────────────────────────────────
Fishing ⌃                                    11.5
Sat   3                             06:00 – 09:45
Sat  10                             06:30 – 10:15
Sat  24                             06:00 – 10:00
──────────────────────────────────────────────────
Long ride along the river        Sat 17         6
and home
══════════════════════════════════════════════════
the strip with the hours of Leisure
```

**Header.** The line of the calendars rises, with its foot at `Heights.calendars`. So every other calendar and
"+2" stay one tap away.

- A chevron up comes 14 behind the hours of the open calendar, its middle 5 above the foot. While it is
  there, the rows of month and year have none, also when one of them is open. It keeps its frame.
- The open calendar has its whole name. Where the name needs more room, the calendars behind it leave the
  line first, "Work" goes next and the time last. Only a name that is too long for the line alone ends with
  "…", at the same letter for all hours, because `OtherCalendars.widestHours(of:)` gives them one digit more.
  It stands in full in a row of its own above the list then, at `left`, 15 in `soft`, and does not scroll.

**Rows.** `Room.eventGrid(_:in:)` gives an `EventGrid`. Its `space` begins below the foot of the line, on the
whole way as well, and ends at the strip. A row is `EventGrid.row` high, with the foot of its text 5 below the
middle, `EventGrid.foot` below its top. It is a title, or an event of the open one.

| Row | Element | Place | Text |
| --- | --- | --- | --- |
| title | name | from `left` to 14 before its day, without a day to 40 before its hours | 15, `ink`; a longer one goes on in further lines, and each makes the row `EventGrid.line` higher |
| | day | ends 14 before the room of `OtherCalendarPage.widestHours`, or before wider hours, on the first line | 15, `soft`: "Sat 17", in a year "Sat 17 Oct" |
| | hours | end at `right`, on the first line | 15 semibold, `ink`: "11.5" |
| | chevron up | 14 behind the last line of the name, its middle 5 above the foot | `soft`, only for the open one |
| event | weekday | `left` | 15, `soft`: "Sat" |
| | date | ends at `EventGrid.dates` | 15, `soft`: "17", in a year "17 Oct"; semibold and `now` for today |
| | times | end at `right` | 15, `soft`: "18:30 – 20:00", or "6:30 – 8:00 PM" |

- The title with the most hours stands first. The hours have up to two decimals, as those of a day do, so that
  they add up to those in the line. Only where events with different titles overlap do they add up to more,
  because the time counts for each of these titles.
- Only a title with a single event has a day, and only while it is closed. The room of the chevron and of the
  day stays free, so no name gets another line when its title opens.
- A hairline in `line` lies above each title and none between its events. The events say neither the title nor
  their hours. The weekday and the date stand in the first row of a day only.
- The box of a title is its whole row, from 8 to `W` − 8. Nothing in the row of an event can be touched.
- Without events the first row says "No events" at `left`, 15 in `soft`.
- A year can have hundreds of titles. `TitleRow` makes its texts when they are asked for, so the view makes
  only the rows that are seen and a few above and below them. `MadeTitles` works out where each of them stands.
  A `LazyVStack` guesses the height of the rows that it has not made, so with an open title it would go to a
  wrong place. Only the events of the open title are in one, because all of them have the same height.

**One title is open at a time.** The same title touched again closes it, and another one takes its place. It
closes with another period, another length of time and another calendar, and `Step.back` closes the calendar
with it. The only title of a period is always open: it has no chevron and is no button.

**What is seen.** The space is the same for any number of titles, so nothing moves from week to week. A
hairline in `line` lies at its top and stays there, and below it the rows scroll.

- `EventGrid.list(of:below:)` gives the box in which they are seen. Where they go on, it ends with a whole line,
  which dissolves in `ground` over 14. Once a finger moves the list or a title opens in it, it uses all of the
  space, so that no event of an open title is left to the dissolve.
- A list begins at its top, and so does that of another period. When a title opens, the list goes only as far as
  needed for the title and all of its events to be seen. If they are higher than the space, the title stands at
  the top. `EventGrid.offset(from:showing:to:below:)` says how far that is.
- While the strip runs, the titles, their order and their hours change in the same frame as the hours in the
  line. An open title closes in this frame and not before. No figure counts up and no row moves.

**Coming and going.** `Pose.events` leads, with spring 0.48. The strip, the rows and the line go with
`Heights`.

| In this part of `events` | What happens |
| --- | --- |
| 0…0.3 | the remaining days of the month go, with `Heights.narrowing` |
| 0…1 | the chevron comes |
| 0.3…0.62 | the first row comes and falls 8 into its place |
| 0.05 later each, up to the seventh | the next rows do the same |

They go the same way back. From one calendar to another the rows switch at once, because the line above them
stays where it is.

**Opening a title.** Its day fades in 0.08 s. The rows below it give way with spring 0.36, and the chevron and
the way of the list go with them. So each row goes one way from where it stands to where it will stand, also
in a list that has been moved, and never turns back. The events come 0.03 s apart, up to the seventh. Each
takes 0.14 s and falls 8 into its place. When the title closes, they fade in 0.08 s, all at once, while the
rows close up. From one title to another both happen together. With Reduce Motion everything fades in its
place.

**From the list of all calendars.** The titles take the place of the list, and the list comes back when they
close. Its cells and the chevron behind the time fade in the first 0.08 s. The time and the rows of month and
year stand alike in both, and `Pose.list` and `Pose.events` are 1 together on the whole way, so they stay
where they are. The calendars of the line, with "Work" in front, come behind the time in 0.6…0.9 of `events`,
with the chevron behind the open one. The strip goes from one height to the other with spring 0.48, and the
rows come in the parts of `events` above. Back it is the same: the titles and the calendars of the line fade in
0.08 s, then the cells and the chevron come as they do when the list opens.

## Work

"Work" leads to the titles of all work events together. It is there while the hours of a month or of a year are
open, or the titles behind them or a calendar beside them, as long as the actual hours are known. At rest, in a
week, in the list of all calendars and in a wide window there is none. `OtherCalendars.work` is a `WorkEntry`,
or nil.

```text
October          152.8 / 151.2    │           59%
2026           1,427.3 / 1,672    │           63%
──────────────────────────────────────────────────
October  Work ⌃  Leisure 38.3  Study 12        +3
──────────────────────────────────────────────────
Project North                                61.5
──────────────────────────────────────────────────
Focus                                        52.5
══════════════════════════════════════════════════
the strip with the hours of the weeks
```

- It has no hours, because these stand in the framed row above. In `ink` it is not read together with the
  time in front of it. Its box is as that of a calendar, and so is its chevron while it is open.
- It belongs to the time and is none of the calendars. "+3", the list and the pages do not know it, and an open
  calendar without a place takes the first one behind it.
- It counts as one of the two that always stand there, if need be with a short name behind it. For the whole
  name of an open calendar it goes after the calendars and before the time.
- It comes and goes as a calendar does for which there is room now.
- Without other calendars the line has the time and "Work" alone. Both come with the hairline above them in
  0.6…1 of `Pose.periodOpen`. `HomeFigures.coveredOthers` has the words while they go.

Its titles have the places and the ways of those of a calendar, and no commute is among them: their time is
said by "170.8 with commute". The strip gets lower and keeps everything else that it has with the open hours:
the columns, a line above each week that [misses its target](strip.md#three-lengths-of-time), the ring, the
tick of the present week and the hours of the weeks or months. "Target today" goes, as beside an open calendar,
and the time with the commute goes with it.

"Work" touched again and `Step.back` lead back to the open month or year, and a tap on the framed figure does,
too. From a month to a year and back "Work" stays open, and in a week it closes with the hours. When a work
calendar goes missing, "Work" goes and the month stays open. A missing commute calendar changes nothing here.
