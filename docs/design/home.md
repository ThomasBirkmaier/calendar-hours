# Home

What stands on the screen when nothing is open. From top to bottom:

```text
This week  12 – 18 Oct                    On site
37.5 / 36 ⌄                       │           60%
[ M ][ T ][ W ][ T ][ F ]         │      ━━━━━────
──────────────────────────────────────────────────
October          152.8 / 151.2    │           59%
━━━━━━━━━|━━━━━━━━━━━━━━━         │      ━━━━╎────
──────────────────────────────────       1 more day
2026           1,427.3 / 1,672    │           63%
━━━━━━━━━━━━━━━|━──────           │      ━━━━━────
──────────────────────────────────────────────────
This week  Training 6.3  Study 3               +2
══════════════════════════════════════════════════
the strip
( i )            ( Today > )                 ( = )
```

`Heights` gives every height and `Columns` every column. The hours stand between `left` and `hours`, the
days on site between `share` and `right`, and an upright hairline at `line` between them. For somebody who
does not use days on site the hours have all the room, see [Without days on site](without-on-site.md).

## Hairlines

All are in `line`, as wide as `Design.Line.hair`.

- Level ones go from `Columns.left` to `Columns.right`, at the top of the month, of the year and of the
  other calendars. Those of the strip cross the whole window.
- The upright one goes from 14 below `Heights.headline` to 32 below `Heights.line`, and in the rows of
  month and year from 12 below their top to 12 above their foot.

## Week

| Element | Place | Text |
| --- | --- | --- |
| name | `left`, foot at `headline` | 17 semibold, `ink`: "This week", "Week 43" |
| dates | 8 behind the name, same foot | 17, `soft`: "12 – 18 Oct" |
| "On site" | ends at `right`, same foot | 15, `soft` |
| hours | `left`, foot at `figure` | `figureSize` medium, `ink` |
| target | 10 behind the hours, same foot | `targetSize`, `soft`: "/ 36". A longer one such as "/ 37.6" gets smaller, so that it ends 14 before `hours` |
| chevron down | 14 behind the target, 0.3 of `targetSize` above the foot; behind "Off" 14 as well, 10 above the foot | the hint at rest that figures open |
| days on site | ends at `right`, foot at `figure` | `shareSize` medium, `ink`; "–" in `soft` |

**Line of the week.** `WeekPicture` draws it. Its middle is at `Heights.line`. The days with hours stand
side by side from Monday on, each as long as its hours.

- The scale is that of the strip, the same for all weeks, so a long week looks long.
  [Without days on site](without-on-site.md#above-the-strip) it follows the weekly target. The width from
  `left` to `hours` stands for `Pose.hours` and 2.4 hours more (`Design.Strip.spareHours`). `Pose.hours` are
  the hours of the longest week that has been read, and at least 40.
- A day is 22 high with corners of 4, and 1.25 free at both sides. On site it is filled in `site`, at home
  it has an outline of `Design.Line.plain` in `home`.
- Its letter is centred in it, 13 semibold, with the foot 4.6 below the middle, in `siteText` or `ink`,
  where at least 3 is free on both sides of it. While the day changes from home to on site it is away.
- Where the hours end before the target and at least 7 is left, a rail as wide as `Design.Line.fine` in
  `rail` goes on to the target. It begins 4 behind the last day.
- The target is two notches above and below the line: `Design.Line.target` wide, `ink`, 5 long, from 2.5
  outside the days.
- Today has a level mark below its day: 10 wide, `Design.Line.now` thick, `now`, 6 below the day.
- A day off is a dot with a radius of 3.5 in `soft`, on the middle of the line. The dots stand behind the
  hours or the target, whichever is further. The first is half a day behind it and the next ones a day
  apart, where a day is a fifth of the target of a full week, or 8 hours without a target. Where this is
  too long they stand closer, so that the last one is 8 before `hours`.
- The reason stands below the dots, 15 in `soft`, with the foot 34 below the middle of the line. It is
  centred below its dot; for more than two days it begins with the first dot. Two reasons are at least 10
  apart. If they do not all fit, or one would stand below the dot of another one, fewer stand there with
  the number of the others: "Vacation +1".

**Bar of the days on site.** Its middle is at `Heights.line`, from `share` to `right`. A rail as wide as
`Design.Line.fine` in `home` is the whole, and a bar 4 high in `site` is what there is.

## Month and year

Both rows are alike. `Heights.month` and `Heights.year` have their places, from the top of the row.

| Element | Place | Text |
| --- | --- | --- |
| name | `left`, foot at `name` | 20 semibold, `ink`: "October", "2026" |
| hours and target | end at `hours`, same foot | 20, hours semibold in `ink`, " / 151.2" regular in `soft` |
| days on site | end at `right`, same foot | 20 semibold, `ink` |
| bar of hours | `left` to `hours`, middle at `bar` | see below |
| bar of days on site | `share` to `right`, same middle | as for the week |
| remaining days, month only | end at `right`, foot at `note` | 13, `soft`: "1 more day" |

- The target lies at 0.94 of the width from `left` to `hours`. A rail in `rail` goes there, and a bar 4
  high in `ink` as far as the hours. More hours than the target go beyond it, at most to `hours`.
- At the target are two notches in `ink`, `Design.Line.target` wide and 2.8 long, 2 above and below the
  bar. The bar of the days on site has the same notches at the on-site goal, 3 long, in the month only.
- The target up to today is an upright mark in `now`, `Design.Line.now` wide and 12 high. The bar is open
  1.5 on both sides of it. Only the present month and the present year have it.
- Without a target the bar goes to 0.94, or only the rail when there are no hours, and there are no
  notches. Without a goal there are no notches and no remaining days.
- `Heights.narrowing` says how far the rows are narrow, for the open week, the list and the titles of a
  calendar or of work alike. The remaining days go in 0…0.3 of it. Where a cause takes the bar away, the texts
  go with it from their place in a high row to that in a narrow one.

## Other calendars

One line, on the middle between `Heights.others` and `Heights.strip`: the length of time that the strip
frames, then as many calendars as fit. [Other calendars](calendars.md) describes it.

## Difference to the target

None stands here. Beside the target there is no room for it, and a line of its own would be one figure more
in every glance. The line of the week shows it as the way to the notches, and the open week as a figure.

## What a finger does

| Box | From left to right | From top to bottom | Opens |
| --- | --- | --- | --- |
| hours of the week | 8 to `line` | 6 to `Heights.month` | its days |
| days on site of the week | `line` to `W` − 8 | the same | the grid of days |
| hours of a month or a year | 8 to `line` | the row | its weeks or its months |
| days on site of a month or a year | `line` to `W` − 8 | the row | the grid of days |

A finger that pulls down above `Heights.month` opens the week, and the row of the month stays under it. A
finger that goes across a row above the strip leads to the next week, month or year, whichever stands in this
row ([periods](periods.md)). The strip moves with it, by one step at most and then only a little further. A second tap on a figure closes it. When something is open,
the same boxes follow `Heights` and `Columns`.

## Buttons

Three buttons of glass float at the bottom, 48 high, 9 above the foot of the safe area. They are
`.buttonStyle(.glass)` in one `GlassEffectContainer`, without a tint. The system swells and lights them
under a finger.

| Button | Place | Look |
| --- | --- | --- |
| how the app counts | 16 from the left | round, 48 wide, an "i": a stem from 1.3 above the middle to 6 below it, a line of 1.9 with round ends, and a dot with a radius of 1.4, its middle 5.6 above |
| calendars and rules | 16 from the right | round, 48 wide, icon of 25: two level lines of 1.6 with a ring on each, right above and left below |
| today | in the middle | 112 wide, "Today" 17 semibold; a chevron, 4 × 8 with a line of 1.9 and round ends, its middle 13.5 beside the word, points to where today lies: on the left while a later week is read, on the right while an earlier one is read |

- "Today" is there only while another week than the present one is read, and never in the settings. It
  fades in 0.25 s and grows from 0.82 of its size, 8 lower. In the present week a [notice](states.md#notices)
  stands in its place when there is one.
- With the settings open, the button on the right gets 84 wide in 0.45 s, and "Done" takes the place of
  the icon in 0.25 s. The button stays in its corner.
- Drawn by hand, a button swells to 1.12 of its size and a wide one to 1.07.

## Weeks with less

| Week | Hours and target | Line of the week | Days on site |
| --- | --- | --- | --- |
| nothing planned or recorded | "0" and "/ 36", both `soft` | rail up to the target with its notches. Below it at `left` 15 in `soft`, foot 34 below the middle: "Nothing planned yet" for a week that lies ahead, otherwise "Nothing recorded". In a week with a day off its reason stands there instead | "–", empty rail |
| all days off | "Off", 0.66 of the size, `soft`, no target | a dot for each day, the reason below | as recorded |
| all days off, with hours | the hours and "/ 0" | the days, then the dots; no rail, no notches | as recorded |
| no weekly target applies | the hours and "h" | the days, no rail, no notches | as recorded |

A month or a year that is off as a whole says "Off" as well, above an empty rail. A figure for which there
is nothing to say is "–", always in `soft` and never in `ink`. The rows and heights never change for this,
so the strip stays where it is.

## Start

No figure is stored, so every start waits for its first reading. The names, the hairlines, the scale of the
strip and the buttons stand there meanwhile. There is no "–", no rail and no sign of waiting, because each
of them would say something that nobody knows yet. Mostly this is shorter than a glance.

Then all figures stand there in one frame and stay those of the present week. The strip glides in by one
week in 0.37 s, and the line of the week fills from the left in 0.42 s, fast at first. `Pose.filling` is how
much of it is there. The thin rest up to the target goes before the hours, and the target and the days off
have their places from the first frame on. A finger stops the strip at once, but the line fills to its end,
because a line that is full from one frame to the next is a jump. With Reduce Motion there is neither.
