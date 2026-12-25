# Week open

The hours of the week open into its days: when each began, when it ended, and how the hours come about.
Month and year stay in sight as two narrower rows, and the strip gets lower.

```text
This week  12 – 18 Oct ⌃                  On site
37.5 / 36                  +1.5   │           60%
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
- A chevron up stands 15 behind the dates, with its middle 6 above their foot. It comes in 0.6…1.
- The upright hairline ends at the foot of the figure.
- The frame of the open figure lies around name, dates, hours and difference.

## Scale of the day

- The times of day run from 68 behind `left` to 46 before `right`. They go from 7:00 to 19:00, and further
  to the whole hours around the earliest and the latest event of the week.
- "8:00", "12:00" and so on, every four hours, stand 29 below the foot of the figure: 13, `soft`, centred
  on their time, or "8 AM" and "12 PM" when the device has 12 hours. They come in 0.82…1 of `opening`.
- None stands at the two ends of the scale, neither word nor line.
- From the upper edge of the first day an upright hairline in `line` at 0.8 of its strength goes down from
  each of them to the end of the last day. Every hour has a tick of 3 in `edge` at this upper edge.

## Days

Five rows, and one more for a Saturday or a Sunday with hours. The first one begins 42 below the foot of
the figure. `Room.opening(days:)` gives a `WeekOpening`: its `position(of:after:)` at 1 has the middle of
a row as its `level`, and the distance of two middles is the height of a row. A hairline in `line` lies
above every row but the first.

| Element | Place | Text |
| --- | --- | --- |
| weekday | `left` | 15 medium, `ink`: "Mon"; bold for today |
| date | ends 56 behind `left` | 15, `soft`; semibold and `now` for today |
| hours | end at `right` | 17 semibold, `ink`; "–" in `soft` for a day without hours |

Their feet are 5 below the middle of the row.

**Events.** Each is a block from its start to its end, `WeekOpening.block` high, corners 5. All blocks of
a day are filled when it is on site and outlined when it is at home. A block without a fill covers the
hairlines of the scale with `ground`.

- Its title is centred in it, 13 medium, with the foot 4.7 below the middle, in `siteText` or `ink`. It
  stands there when it fits with 4 at both sides, and is left out otherwise.
- Where some title of the week does not fit in full but its first word does, all titles of the week have
  only their first word. So equal events read alike.
- Events that overlap or touch are one block. It has the title of the first one and the number of the
  others: "Focus +1".
- While blocks are on their way out of the line of the week or back, two that touch have no wall and no
  corners between them. So a day comes apart only where there is a break.
- The way to work and back is a line at the middle of the row, `Design.Line.now` thick, in `site`.

**A day off** has its dot with a radius of 3.5 in `soft`, 5 behind the beginning of the scale, and the
reason 12 behind it, 15 in `soft`. When there was work on this day, the dot stands beside the date, 65
behind `left`, and the reason 10 behind the last event if there is room for it.

**A weekday without anything** has only its name and "–".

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
  `Room.sheet(ofDay:of:lines:)` gives a `DaySheet`: the `frame` of the sheet, and the box of the `events`
  below or above the row, on the side with more room. The row stays where it is, whole and on the sheet, so
  its weekday and date name the day.
- The sheet lies above all other days. A day that it covers in part goes as a whole, and so do the times of
  the scale. It never covers the figures of the week or the row of the month.
- An event is a line `DaySheet.event` high. The title stands at the left of the box, 13 medium in `ink`, with
  its foot 4.7 below the middle, and "Commute" 6 behind it, 13 in `soft`, unless the title says so itself.
  The times end at the right of the box, 13 in `soft`.
- A title that comes closer to the times than 14 goes on in the next line, `DaySheet.line` below. Two lines
  of one title stand closer than two events, so nobody takes the second one for an event.
- On a day off its reason is the first line, 13 in `soft`. A weekday without anything says "No work, no
  commute", or only "No work" without days on site.
- Events that have no room for all of them scroll in their box. It ends with a whole line then, which
  dissolves in `pane` over 14, so it is seen that more follow.
- It comes and goes with spring 0.28. The same row touched again closes it, and so do a tap beside it, every
  way to another week and `Step.back`. A tap on another row takes the sheet there in the same time. When the
  row itself goes, because a Saturday has lost its last event, the sheet goes with it.
- The box of a row reaches from 8 to `W` − 8.

## Opening and closing

`Pose.opening` leads everything, also while a finger holds it. `Heights` moves the rows and the figures,
`WeekOpening.position(of:after:)` moves the days out of the line of the week.

| In this part of `opening` | What happens |
| --- | --- |
| 0…0.16 | rail, notches and mark of today go |
| 0…0.18 | the line of other calendars goes |
| 0…0.2 | the note below the line goes |
| 0…0.22 | the remaining days go |
| 0…0.3 | chevron down goes |
| 0…0.4 | bar of the days on site goes |
| 0…0.5 | a day grows from 22 to `WeekOpening.block` |
| 0.3…0.9 | the frame comes |
| 0.6…1 | difference, chevron up, scale of the day |

While a day goes sideways to its times (`WeekOpening.Position.sideways`), other parts of it follow this
way: its letter goes in 0…0.25, its events come apart, its corners go from 4 to 5, and the titles come in
0.8…1. Weekday, date, hours and the hairline above come with it. The name of the day waits until its block
has left this place. The ways to work come in 0.7…1.

It closes the same way back: a tap on the figures, a pull up, `Step.back`, or a tap on another figure.

- A pull begins anywhere above the row of the month. The row stays under the finger, so nothing has to be
  aimed at. Where a pull ends and what it takes to open is in `Design.Touch`.
- A finger that goes across leads to the next week while this one stays open. Its days move to their new
  times by their springs. A day that has no hours any more fades where it is.

## Box of the figures

The box of the hours goes from 6 to 14 above the foot of the times, from 8 to `Columns.line`. That of the
days on site has the same height, on the other side of the line. A tap there closes the week and opens the
days on site.
