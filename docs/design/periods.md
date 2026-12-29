# Month, year and days on site

A month opens into its weeks and a year into its months. An attendance rate opens into the days behind it.
All of them open on the strip, so they look alike and lead back the same way.

## Month and year

Above the strip almost nothing moves. The figure that is open gets its frame, the strip shows the time.

- A chevron up stands 14 behind the name, with its middle 6.5 above the foot. While the list of all calendars or
  the titles of a calendar or of work are open below, it is away, because these have the way back at their own
  head. The frame stays.
- "Target today 72" comes below the mark in `now`: 13 semibold in `soft`, foot at `RowHeights.note`. It is
  centred on the mark but stays between `left` and `hours`. It is there only for the present month or year, and
  not while titles are open below. On the way from an open week it comes while `Heights.narrowing` goes from 0.5
  to 0, because until then the strip is still in its place.
- "170.8 with commute" has the next line, 16 × `text` below that one: 13 regular in `soft`, with digits of
  equal width, from `Columns.left` as in the [open week](week.md#head). It keeps this line when there is no
  mark of today above it, so it is always found in the same place. `HoursFigure.withCommute` has the words,
  or nil for a period without a commute. `Room.placeOfCommute(in:_:)` has its foot and how much of it is
  seen: it comes in 0.6…1 of the way and changes with `Springs.sign`. The lower edge of its row moves
  meanwhile, so it is seen as a whole only where this edge is 5 × `text` below its foot, and not at all where
  the edge reaches its digits. A page and a sheet of a Mac have [other places](mac.md#page-and-sheet) for it.
- The open row is 16 × `text` higher at its foot for this line, also in a period without a commute. All below
  it goes down by as much, and the strip gives it. The texts and the bar keep their distance from the upper
  edge of the row. With a rate, the week, the list of all calendars, the titles of a calendar or of work or
  the settings open this line has no room, and neither has it [without days on site](without-on-site.md). On
  the way each of them takes as much of this room as it is open itself. So a tap on "59%" moves no row, though
  the hours of this month open with their rate.
- The chevron down behind the target of the week goes, because the hint has been taken.
- The line of the other calendars now has the hours of this month or year, and before them "Work", which
  opens the titles of work with their hours, see [Work](calendars.md#work).
- The strip has a frame around the same weeks, of the same kind as the one around the figure.

On the strip an open month has the hours of its weeks in place of their dates, and an open year the hours
of its months, see [Strip](strip.md). A month shows all weeks that touch it. The days of another month in
them stand back as if they were beside the glass.

The columns close up or spread by `Pose.zoom`, evenly from a few weeks to a year. The days of a week melt
into a bar of two parts on the way to a year. The hours of the weeks and the names of the months cross
over in the middle of the way.

A finger that goes across above the strip leads on by the row on which it came down: a week on the week, a
month on the month, a year on the year, whatever the strip frames. Below these rows and on the events of a
day it goes on by what is framed. A year on the strip goes with the finger only from its own row. From the
other two the strip stands still, and only the glass goes to the new week.

A tap on the figure again leads back to the week that is read. A tap on the other row goes straight there,
and the frame travels with it.

## Days on site

The days on site and the hours change places: the attendance rate becomes the large figure, and the hours
move into the narrow column on the left. `Pose.share` leads everything and swings a little at the end.
The days belong to the figure whose days are open, or were the last ones to be, also while they go away.
`Columns` moves the hairline between both and `Heights` the sizes. None of this is there
[without days on site](without-on-site.md).

```text
This week                    ┌──────────── On site ⌃ ┐
                             │             60%       │
37.5 / 36                    │                       │
▭ ■ ■ ■ ▭ |                  │ ━━━━━━━━━━━━━──────── │
                             │ 3 on site, 2 home     │
October                      ├───────────────────────┤
152.8 / 151.2                │ 12 on site, 9 home, 1 off    59%
                             │ ━━━━━━━━━━━━╎────────
2026                         │                1 more day
1,427.3 / 1,672              │ 103 on site, 83 home, 41 off   63%
the grid of days
```

**Week.**

| Element | Place and look | On the way |
| --- | --- | --- |
| dates | gone, because the frame of the days on site takes their place. This is so for the week only; for month and year they stay | in 0…0.35 |
| "On site" | 17 further left, and a chevron up behind it, 5 before `right`, its middle 5 above the foot. This is so for the week only; for month and year it stays in place | with the frame |
| line of the week | 9 high, corners 2.5, outlines of `Design.Line.fine`, no letters, no mark of today, no reasons | letters in 0…0.3 |
| target of the week | 5 behind the hours. It gets smaller to fit, but not below 11: then the hours get smaller | |
| bar | from the new `share` to `right`, 7 high | |
| split | `share`, foot 28 below the middle of the bar, 15 in `soft`: "3 on site, 2 home" | in 0.55…1 |

**Month and year.**

| Element | Place and look | On the way |
| --- | --- | --- |
| hours and target | below the name: 20 further down, from `left`, made smaller to fit up to `Columns.hours`, between 0.57 and 0.74 of their size, so that two decimals fit too. This least size is divided by the factor of the text, because the column does not grow with it | down in 0…0.42, smaller in 0…0.62 |
| bar of hours | gone, because its column has become too narrow | in 0…0.3 |
| bar of days on site | from the new `share` to `right`, with the notches of the goal | |
| split | `share`, on the foot of the name, 15 in `soft`: "12 on site, 9 home, 1 off". Where it would come closer than 10 to the figure, it gets smaller, as far as it must and at most to 0.67 of its size divided by the factor of the text, and never ends with "…". On a narrow screen "site" stands for "on site". Where even this would be smaller than 11, it says "13 of 22 days": those that count as on site, and all | in 0.6…1 |
| chevron up | 12 behind the split, its middle 5.5 above the foot, for the row that is open | in 0.6…1 |
| remaining days | as at rest | |

- Figures never cross each other: the hours go down before they go left.
- The line of other calendars goes in 0…0.4, and the strip takes its space.
- An attendance rate without any recorded day is "–" in `soft`, with an empty rail and "No days yet" as
  its split.
- The remaining days have no box of their own. They open with the days on site of the month, whose grid
  shows every weekday of the month and what it is, so the box sends `.attendance(.month)`. No view sends
  `Place.Open.remaining` or `.target`: the days off behind a target are seen in the line of the week and
  in the grid.

**Grid on the strip.** One row for each weekday, Monday on top. The package moves each block from its
place in the column into its cell; a day at home that would have to pass a day on site fades over instead.

- The letters and the dates are marks of `StripPicture`, as the blocks are.
- "M T W T F" stand at the left edge, on the middles of the rows: 13 medium in `soft`, foot 4.6 below the
  middle, centred at 11. In a year they stand 16 left of its first week, but no closer than 9 to the edge.
  They come in 0.5…1. The strip fades away before it reaches them, also on the way to a year, until its
  first week stands beside them.
- The date stands in its cell, 13 medium, foot 4.6 below the middle. On a day at home it turns from `soft`
  to `ink` as far as it lies in the glass. On a day on site it is `awayText` on the grey block and
  `siteText` on the dark one. There it changes at once when the glass meets it, because every tone between
  both is also that of a block. Today is bold. It comes in 0.7…1, and while a week grows from 24 to 31
  wide.
- A day on site without hours, such as one with only a commute so far, has its block here all the same. It
  has no height in the column, so it comes in its place.
- A day off is a dot in place of the block. If there was work on it, the date stands beside the dot in
  `soft`: the dot 10 left of the middle and the text 16 behind it, in a month only 7, so that both stay
  inside a week of 34. The dot moves there while a week grows from 24 to 31 wide, and then the date comes
  until 33. In a narrower one there is only the dot.
- A day ahead without a plan and a day without a record are a very small dot in `siteAway`.
- The hours below the line go. An open month has only its name there, which rises to 24 below the line
  once the hours are gone. An open year has the attendance rate of each month above its name.
- In an open month, a tap on a day opens the hours of its week. In a year, where a day is too narrow to be
  meant alone, it only leads to this week.
