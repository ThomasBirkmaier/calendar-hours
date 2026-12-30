# Week open

The hours of the week open into its days: when each began, when it ended, and how the hours come about.
Month and year stay in sight as two narrower rows, and the strip gets lower.

```text
This week  12 – 18 Oct ⌃                  On site
37.5 / 36                  +1.5   │           60%
42 with commute                   │
          8:00    12:00    16:00    20:00
Mon 12     [ Focus   ] [ Project ]             8.5
Tue 13   ──[Workshop ] [Project]──             7.5
Wed 14   ──[ Focus  ] [ Project ]──     [ ]    8.5
Thu 15   ──[ Focus ] [Project]──               6.8
Fri 16     [ Focus ] [    ]                    6.3
October          152.8 / 151.2    │           59%
2026           1,427.3 / 1,672    │           63%
the strip
```

## Head

- Hours, target and days on site are smaller now: `Heights` has the sizes. The target stands 8 behind the
  hours. The line of the week and the bar of the days on site have gone, the bars of month and year stay.
- The difference to the target ends 20 before `Columns.line`, on the foot of the hours: 17 in `soft`,
  "+1.5" or "−0.8". It comes in 0.6…1 of `opening`. Without a target or
  without hours there is none.
- Below the hours stands the time with the commute, "42 with commute": 13 regular in `soft`, with digits of
  equal width, from `Columns.left`, its foot 20 below that of the hours. It is one measurement and no sum:
  the time that work or a commute covers. `HoursFigure.withCommute` has the words, or nil for a week without
  a commute, and `Room.placeOfCommute(in:_:)` the foot and how much of it is seen. It comes in 0.6…1 as well.
  While the strip runs it changes, comes and goes as "Target today" does, with `Springs.sign` and without
  counting up. VoiceOver has no stop of its own for it, because the [sentence of the hours](access.md) says it.
- Its line is there in every open week, also without a commute and while a calendar is missing. So nothing
  moves while the strip runs. The strip gives the 16 of this line, and no day of the week gets lower.
- A chevron up stands 15 behind the dates, with its middle 6 above their foot. It comes in 0.6…1.
- The upright hairline ends at the foot of the figure.
- The frame of the open figure lies around name, dates, hours, difference and the time with the commute. It
  ends 29 below the foot of the hours. `Room.frames` draws it.

## Scale of the day

- The times of day run from 68 behind `left` to 58 before `right`, both times `text`, which leaves room for
  hours such as "12.75". An hour of a usual day is at least 8 wide, or the screen is a list. The times go
  from 7:00 to 19:00, and further to the whole hours around the earliest and the latest event of the week.
- "8:00", "12:00" and so on, every four hours, stand 45 below the foot of the figure: 13, `soft`, centred
  on their time, or "8 AM" and "12 PM" when the device has 12 hours. They come in 0.82…1 of `opening`.
  Where they would stand less than 12 apart there is one every six or every twelve hours.
- None stands at the two ends of the scale, neither word nor line. A week without any event has no scale.
- From the upper edge of the first day an upright hairline in `line` at 0.8 of its strength goes down from
  each of them to the end of the last day. Every hour has a tick of 3 in `edge` at this upper edge.

## Days

Five rows, and one more for a Saturday or a Sunday with an event. The first one begins 58 below the foot
of the figure. `WeekPicture` draws the days, and its `rows` give the box of each day and the places of its
three words. A hairline in `line` lies above every row but the first.

| Element | Place | Text |
| --- | --- | --- |
| weekday | `left` | 15 medium, `ink`: "Mon"; bold for today |
| date | ends 56 × `text` behind `left` | 15, `soft`; semibold and `now` for today |
| hours | end at `right` | 17 semibold, `ink`; "–" in `soft` for a day without hours |

Their feet are 5.3 below the middle of the row.

**Events.** Each is a block from its start to its end, `WeekOpening.block` high, corners 5. All blocks of
a day are filled when it is on site and outlined when it is at home. A block without a fill covers the
hairlines of the scale with `ground`.

- Its title is centred in it, 13 medium, with the foot 4.6 below the middle, in `siteText` or `ink`. It
  stands there when it fits with 3 at both sides, and is left out otherwise.
- Where some title of the week does not fit in full but its short form does, all titles of the week are
  short, so equal events read alike. A short title goes up to its first word with four letters or more:
  "The Review" and not "The".
- A single title in a day of blank blocks looks like a mistake. So a day has titles only when they stand
  for at least a third of its hours, and a week only when they do for half of them.
- Events that overlap or touch are one block. It has the title of the first one and the number of the
  others: "Focus +1". Where the number has no room, the title stands alone.
- Two blocks that touch have no wall and no corners between them. The wall is whole from 2 apart and the
  corners from 5. So a day comes apart only where there is a break, on its way and at rest. In the line of
  the week, where the last events are narrower than a corner, the one before them has the rest of it.
- The way to work and back is a line at the middle of the row, `Design.Line.now` thick, in `site`. Who does
  not use days on site has none, and [every block is filled](without-on-site.md#days).

**A day off** has its dot with a radius of 3.5 in `soft`, 5 behind the beginning of the scale, and the
reason 12 behind it, 15 in `soft`. When there was work on this day, both stand 10 behind the last event,
or 10 before the first one if there is only room there. A long reason is shorter then. Without room for
any form of it the dot stands alone, 62 behind `left`, between the date and the times.

**A weekday without anything** says so in the same place, without a dot: "No work, no commute", or "No
events" where this is too long. Without days on site, or [while a commute calendar is missing](states.md), it
says "No work". A week that holds nothing at all says it once above its rows and not in each of them.

**Now** is an upright line in the row of today, at the time that it is: `Design.Line.now` wide in `now`, from the
upper to the lower edge of the row. `DayPicture.line(at:_:)` draws it.

- It lies over the blocks and the way to work, which leave 1.33 free at both sides of it. So it shows how much
  of an event is left.
- A name or a reason that it would cross stays whole. The line leaves out the height of this text, from 4
  beside it on and in full from 2 on.
- Only the week of today has it, and none is there while it is earlier or later than the scale, on a weekend
  day without a row, or in a week without a scale. The scale never gets longer for it.
- In page and sheet on a Mac the days always stand, and so does the line, also among the events of a calendar.
- It goes on with each full minute. It gets longer and shorter instead of fading. So it comes with the ways to
  work as the week opens, and goes before what only the next week has comes.

## Events of a day

A tap in a row shows all events of this day with their times, so no finger has to aim at a block.
`HomeFigures.shownDay` has the texts.

```text
Mon 12     [ Focus   ] [ Project ]             8.5
┌────────────────────────────────────────────────┐
│Tue 13   ──[Workshop ] [Project]──           7.5│
│         Train  Commute            07:36 – 08:15│
│         Workshop                  08:15 – 12:00│
│         Project                   12:45 – 16:30│
│         Train  Commute            16:40 – 17:20│
└────────────────────────────────────────────────┘
Fri 16     [ Focus ] [    ]                    6.3
```

- The row and its events stand on one sheet in `pane` with a hairline in `edge`, corners 12.
  `Room.sheet(around:lines:onSite:)` takes the `DayPlace.box` of the row and gives a `DaySheet`: the `frame`
  of the sheet, and the box of the `events` below or above the row, on the side with more room. The row stays
  where it is, whole and on the sheet, so its weekday and date name the day.
- The sheet lies above all other days. A day goes as a whole when the sheet comes closer than 4 to its blocks,
  and so do the times of the scale that it covers in part. A sheet that only lies on the air at the end of a row
  leaves the day as it is. It never covers the figures of the week, the time with the commute below
  them or the row of the month.
- With a day go the lines at both of its ends. The blocks of the day itself stay as they are on the sheet,
  and today with its line of now, without the hairlines of the hours. The hairline of the sheet lies on that
  between two days.
- An event is a line `DaySheet.event` high. The title stands at the left of the box, below the beginning of
  the times of day, 13 medium in `ink`, with its foot 4.6 below the middle, and "Commute" 6 behind it, 13 in `soft`, unless the title says so itself.
  The times end at the right of the box, 13 in `soft`.
- A title that comes closer to the times than 14 goes on in the next line, `DaySheet.line` below. Two lines
  of one title stand closer than two events, so nobody takes the second one for an event.
- On a day off its reason is the first line, 13 in `soft`. A weekday without anything says "No work, no
  commute", or only "No work" without days on site and while a commute calendar is missing.
- Events that have no room for all of them scroll in their box. It ends with a whole line then, which
  dissolves in `pane` over 14, so it is seen that more follow.
- It comes and goes with spring 0.28, out of its row and back into it. It dissolves on the second half of
  the way back, because the row can have left meanwhile. While a finger closes the week, the sheet goes as
  soon as a tenth of the way is done, before the rows move, and comes back with a finger that turns round.
  The same row touched again closes it, and so do a tap beside it, every way to another week and
  `Step.back`. A tap on another row takes the sheet there in the same time. When the row itself goes,
  because a Saturday has lost its last event, the sheet goes with it.
- A tap beside the sheet does nothing else, so the week stays open. `Place` sees to it for every figure, and
  only a tap on another week of the strip leads there as well. Where nothing can be tapped, the view takes
  `Step.back`.
- The box of a row reaches from 8 to `W` − 8.

## Opening and closing

`Pose.opening` leads everything, also while a finger holds it. `Heights` moves the rows and the figures,
`WeekOpening.position(of:after:)` moves the days out of the line of the week.

| In this part of `opening` | What happens |
| --- | --- |
| 0…0.16 | rail, notches and mark of today go |
| 0…0.18 | the line of other calendars goes |
| 0…0.06 | the reasons for days off below the line go, before a day passes them |
| 0…0.16 | a cause below the line goes |
| 0…1 | "Nothing recorded" goes up to the height of the times of day and stays |
| 0…0.22 | the remaining days go |
| 0…0.3 | chevron down goes |
| 0…0.4 | bar of the days on site goes |
| 0…0.5 | a day grows from 22 to `WeekOpening.block` |
| 0.3…0.9 | the frame comes |
| 0.6…1 | difference, time with the commute, chevron up, scale of the day |

While a day goes sideways to its times (`WeekOpening.Position.sideways`), other parts of it follow this
way: its letter goes in 0…0.25, its events come apart, its corners go from 4 to 5, and the titles come in
0.5…0.8. The letter of a day of several events is gone before that, while the day comes clear of the
others (`Position.loose`): from the last to the first, and it spreads only when it is clear. Weekday, date,
hours and the hairline above come with it. The name of the day waits until its block and its dot have left
this place. The ways to work and the line of now come in 0.7…1.

It closes the same way back: a tap on the figures, a pull up, `Step.back`, or a tap on another figure.

- A pull begins anywhere above the row of the month. The row stays under the finger, so nothing has to be
  aimed at. Where a pull ends and what it takes to open is in `Design.Touch`.
- A finger that goes across leads to the next week while this one stays open. The picture is a mix of both
  weeks by the place of the strip, without a spring of its own. What both have moves to its new times.
  What only this one has is gone at 0.45 of the way, and what only the next one has comes from 0.55 on.

## Box of the figures

The box of the hours begins at 6 and ends 31 below the foot of the figure, which is 14 above the foot of the
times. It goes from 8 to `Columns.line`. That of the days on site has the same height, on the other side of
the line. A tap there closes the week and opens the days on site.

## How the package draws it

`WeekPicture` gives everything above the strip in one call for each frame: its marks, the places of the
rows and that of the note. It is made from the strip, so both show the same weeks with the same hours.
`WeekTimes` is what it takes from the `Facts` for a week, in each frame only for those that are seen.

- There is one picture and not one for the line and one for the opened week: the line is the opened
  week at the beginning of its way. Each day is one block there, falls into its row and only then
  spreads to its events. `WeekOpening` keeps two days from ever sharing a place on this way.
- The line has the scale of the strip below it: the hours of the longest week there and
  `Design.Strip.spareHours` fill its width. For somebody [without days on site](without-on-site.md) each
  week has a scale of its own, `LineRoom`. `DayLine` says where days, target and days off stand in the line.
- It has no springs and no memory. Between two weeks it is a mix of both by the place of the strip, so
  a finger can stop and turn round everywhere, and on a week it is that week exactly. On a way that no
  hand has begun it shows the week of which the figures tell, `Pose.toldWeek`.
- After another reading the days and the target go to their new hours with the columns of the strip.
  Events and texts are at once those of the new reading, as the figures are.
- `WeekAtRest` decides for each week alone, with nothing else open, what has room: the letters, the
  titles, all of them long or all short, the hours of the scale, the names of days off, the thin rest
  up to the target. So nothing changes its mind on the way, and nothing is half seen at rest. When another
  reading changes the week, this is decided for what was known and for what is known now. `WeekSteps` lets
  what only one of them has come in the first tenth of the way and go in the last one.
- `WeekMix` joins two of them. What both weeks have goes evenly from the one to the other, such as the
  hours of a day, or an event that shares time with one of the other week. What only one has grows out
  of nothing in the line and fades in the opened week, after what goes has gone. Such an event makes
  room for those that both weeks have. A week that has not been read shows nothing.
- A block is the time without a break, so events that overlap count once and two blocks never cover
  each other. Its times are those of a clock on the wall, also on a day on which the clocks change.
- Nothing of its widths can be known here. The view hands over a function that measures a text in a
  `TextStyle`, and keeps the widths, because each frame asks for the same few texts.
- The weekday, the date, the hours and the note are views, so that a finger and VoiceOver find them.
  `DayPlace` and `NotePlace` say where their texts stand and how much of them is seen. The whole row
  of a day is one place to tap: it opens the sheet with all of its events.
- With larger text, first the titles in the blocks get short and go, then the names of days off beside
  work, and the sentence of a day without events gets short. The scale has fewer hours, and in the line
  short days lose their letter. The days, their dates, hours and blocks stay as long as the picture
  has room at all.
- In a [wide window](mac.md#week-in-page-and-sheet) the same picture stands at the end of its way. What
  depends on the widths of texts is decided there for page and sheet by itself, so nothing changes its mind
  while the window gets wider. Another calendar on the strip takes the rows from the work as one week takes
  them from another. The view says with `EventReading` which event is read and how much of it is seen, and
  asks `WeekDrawing.event(at:)` which one lies below the pointer.
- Nothing jumps, which the tests see for themselves: they lay the marks of two moments on a sheet of
  squares and look closer wherever both differ.
- `BlockPicture` alone says how a day on site differs from one at home, for the line and for the rows.
