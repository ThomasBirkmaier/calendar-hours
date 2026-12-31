# Other calendars

Calendars without a part in the evaluation still have hours. They stand in one line at rest and all of them
in a list, which begins with the work. One of them stands on the strip, with the hours of its titles above it.

One tap leads in, one goes across, and one leads out:

- A tap anywhere in the line opens the list, and a tap in the list the titles.
- A tap on the hours of the week, the month or the year keeps what is open and only changes the period.
- The ✕ at the end of the line closes everything at once.

A calendar that is [left out](settings.md#other-calendars) is none of them. No line, list, page, title or menu
names it, "+2" does not count it, and only the settings say that there is one. The figures of work stay.

## Line

The line stands in the middle between `Heights.others` and `Heights.strip`. `Heights.calendars` is its foot,
5 below this middle.

| Element | Place | Text |
| --- | --- | --- |
| time | `left` | 15 `soft`: "This week", "October" or "2026", the period that the strip frames |
| calendar | 18 behind the element before it | name 15 `soft`, 6 behind it its hours 15 semibold `ink` |
| rest | ends 20 before `right` | 15 semibold `ink`: "+2", nothing when all of them fit |
| sign | its middle 5 before `right` and 5 above the foot | a chevron down, 9.2 wide, 1.5 thick, `soft` |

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
  `HomeFigures.coveredOthers` has its texts, also those of what is open below the settings.
- When every calendar has a part in the evaluation or is left out, there is no line and no hairline above it,
  except for the [work](#work) while a month or a year is open. The space stays, so a calendar that comes later
  moves nothing.

**All of the line is one button.** Its box goes from 8 to `W` − 8 and is as high as the line. It opens the
list, wherever a finger lands, so a name and "+2" do the same. From one calendar to another it takes two taps
for that.

**The sign** at the end is the way in and the way out, always at the same place. While the list or titles are
open, the chevron has turned into a ✕ in `ink`: its two arms go straight to the ends of a cross 10 wide, with
spring 0.42, and nothing else says "close". The box of the ✕ is 56 wide up to `W` − 8. It sends `Step.close`,
which leads to the week with nothing open. The week that is read stays.

## List

A tap on the line shows the work and all calendars in place. The rows of month and year get as narrow as with the week
open, and the strip begins below the last line. `Heights` and `Room.calendarCells` say where everything
is.

```text
October          152.8 / 151.2    │           59%
2026           1,427.3 / 1,672    │           63%
──────────────────────────────────────────────────
This week                                        ✕
──────────────────────    ────────────────────────
● Work            37.5    ● Training           6.3
──────────────────────    ────────────────────────
● Study              3    ● Errands              2
══════════════════════════════════════════════════
```

- The time is the header. It rises until its foot is 25 below `others`, with the ✕ at the end of its line.
  The whole width closes the list, from 9 above `others` down to the first row. The header stays in a year in
  which no other calendar has an event.
- The work stands first, with its hours of the period, as long as they are known. The calendars follow, the
  one with the most hours in the year first.
- The one from which the list has been opened has a line of 1.33 in `ink` below its name, 5 below the foot. A
  calendar also stays on the strip until another one or the ✕ is touched.
- Two columns with 28 between them, filled row by row. The first row begins 34 below `others`. A row is
  34…44 high, as the space allows. A hairline in `line` lies above each cell.
- There are as many rows as the work and the calendars with events in the year need. So nothing moves while the strip
  runs through a year, and into another one the rows and the strip go with spring 0.48. So they do for a
  week that lies in two years when a calendar has events only in its days of the other year, because the
  list names that one too, but only beside this week.
- A cell has a dot of 8 at its left, in the colour of the calendar and in `ink` for the work, 8 behind it the
  name, 15 `soft`, and the hours at its right, 15 semibold. The foot is 5 below the middle of the row. The box of a cell is 8 wider at
  both sides.
- `Room.calendarDot(in:)` and `Room.calendarText(in:)` say where dot and texts stand. The dot begins with the
  hairline above it and stands in the middle of the row. It keeps its size with larger text, comes and goes
  with its row, and is there only where a tap has opened the list: not in the line, in the header, before
  "+3" or in the list for large text. In [page and sheet](mac.md#other-calendars-in-page-and-sheet) on a Mac
  it stands with all calendars, because nothing opens there.
- 6 stay free between the last row and the strip, and the strip stays at least 80 high. When there are
  more entries than cells, the last cell says "+3", which are all that are not on this page, and leads to
  the next ones. The page stays when the period changes, because the order is that of the year. After the last page comes the first one, and `Screen.listPage` counts them. A page goes as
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
| from 0.18 s | the rows of the list come one after another, 0.03 s apart. Each takes 0.14 s and falls 8 into its place |

Closing is the same way back in 0.36 s. The strip takes its room back once the rows have gone, 0.216 s
after the tap. `Pose.list` waits for that, also when the settings open, but not for rows that have not
come yet, and not for the titles of a calendar: they need the same room, so the strip sets out at once.

From an open week the rows go straight to their places above the list. They stay clear of the days that
fold up, and the strip stays clear of the rows. The way back is the same.

## One calendar on the strip

A tap on a calendar in the list shows its hours on the strip and its titles above it.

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

A tap on the line brings the list in place of the titles, to choose another one. `Step.back` goes one step
back: to the list when the calendar came from there, otherwise to the line. The ✕ closes both at once.

**Another period.** The hours of the week, the month and the year stay above it. A tap on one of them goes over
to this length of time and keeps the calendar, the work or the list open, also from a year straight to the week.

- The hours of the period whose titles or list are open have the [frame](periods.md), and here also those of the
  week: from the headline down to the row of the month. So one sees which period it is, and which tap leads on.
- The framed hours touched again lead one step back: from a month or a year to the week, with everything
  still open, and from the week to nothing.
- The hours of a week open its days only while no list and no titles are open. The days on site take the place
  of the calendar, as they always do.

## Its titles

The rows of month and year get as narrow as with the week open and the strip gets lower. Between them stand
the titles of the period that the strip frames, each with its hours, and one of them opens into its events.
`OtherCalendarPage` has the texts.

```text
October          152.8 / 151.2    │           59%
2026           1,427.3 / 1,672    │           63%
──────────────────────────────────────────────────
October  Leisure 38.3 ⌄                          ✕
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

**Header.** The line of the calendars rises, with its foot at `Heights.calendars`, and the open calendar has it
for itself, behind the time.

- A chevron down comes 14 behind its hours, its middle 5 above the foot, because a tap there leads to the choice
  of another one. All of the line up to the ✕ does so, from 9 above `others` on. The rows of month and year have
  no chevron meanwhile, also when one of them is open. It keeps its frame.
- The open calendar has its whole name. Where it needs more room, the time goes. Only a name that is too long
  for the line alone ends with "…", at the same letter for all hours, because `OtherCalendars.widestHours(of:)`
  gives them one digit more. It stands in full in a row of its own above the list then, at `left`, 15 in `soft`,
  and does not scroll.
- When it closes, it goes to its place in the line with spring 0.36, and the others come there from 0.18 s in
  0.14 s.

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
| 0…1 | the chevron behind the hours comes |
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
close one step back. Its cells fade in the first 0.08 s. The time, the ✕ and the rows of month and year stand
alike in both, and `Pose.list` and `Pose.events` are 1 together on the whole way, so they stay where they are.
The open calendar comes behind the time in 0.6…0.9 of `events`, with its chevron. The strip goes from one height to the other with spring 0.48, and the
rows come in the parts of `events` above. Back it is the same: the titles and the calendar in the line fade in
0.08 s, then the cells come as they do when the list opens.

## Work

"Work" stands first in the list and leads to the titles of all work events together, in a week, a month and a
year. It is there as long as the actual hours are known, but not in a wide window. `OtherCalendars.work` has
its hours, and `OtherCalendars.listed` all that the list names.

```text
October          152.8 / 151.2    │           59%
2026           1,427.3 / 1,672    │           63%
──────────────────────────────────────────────────
October  Work 152.8 ⌄                            ✕
──────────────────────────────────────────────────
Project North                                61.5
──────────────────────────────────────────────────
Focus                                        52.5
══════════════════════════════════════════════════
the strip with the hours of the weeks
```

- It is none of the calendars. The line at rest does not name it and "+2" does not count it, because its hours
  stand right above.
- Without other calendars there is no list to choose from. Then the line has the time and the work alone while a
  month or a year is open, and a tap on it opens and closes the titles at once, without a chevron behind the
  hours. It comes with the hairline above it in 0.6…1 of `Pose.periodOpen` and stays while the titles are open,
  also in a week. `HomeFigures.coveredOthers` has the words while they go.

Its titles have the places and the ways of those of a calendar, and no commute is among them: their time is
said by "170.8 with commute". The strip gets lower and keeps everything else that it has at rest or with the open
hours: the columns, a line above each week that [misses its target](strip.md#three-lengths-of-time), the ring,
the tick of the present week and the hours of the weeks or months. "Target today" goes, as beside an open
calendar, and the time with the commute goes with it.

When a work calendar goes missing, the titles close and the month stays open, or the list when they came from
there. A missing commute calendar changes nothing here.
