# Mac: from one arrangement to the next

How a [Mac window](mac.md) becomes a wider or a narrower one. `Pose.page` and `Pose.sheet` say how far the
window is, 0 at one end and 1 at the other, and `ArrangementWay` what each of them does. Every place lies on
its way for every value between, so an edge that goes back and forth takes back what it did.

## Column to page

This goes by `page` from 0 to 1 and back, like the opening of the week:

- 0…0.72: figure, rows and strip go to their places. The days come loose from the line of the week, each
  spreads to its times as in an opened week, and no two are ever in one place.
- 0…0.5: October draws back to its half and 2026, still below it, to the other. 0.4…1: 2026 rises beside it.
- The calendars go in 0…0.18 below 2026 and come in 0.85…1 above October. The index line comes in 0.7…1.
- October and 2026 get as low as the rows of an open week, and never reach into the strip.
- Days on site that are open lose the days of which the rate is made in 0…0.25. Their chevron comes with the rows.
- On the strip of a month its name goes down in the first half, and the dates come above it in the second.

## Page to sheet

This goes by `sheet` from 0 to 1 and back, and nothing passes over something else:

- 0…1: figure, height of the days, strip and index line go to their places. 0…0.5: the days and 2026 draw
  back to their leaves. 0.3…0.8: 2026 rises along the index line. 0.76…1: this line rises to the toolbar,
  when no text is in its way any more; until then it begins below the days.
- October goes in 0…0.3 and comes in 0.6…0.95 where it will stand, the calendars in 0…0.3 and 0.78…0.98.
- "Target today" has gone in 0…0.2 and comes in 0.85…1, in both changes.
- What has room in the week of one arrangement alone goes where it stands and comes where it will: names of
  events, hours above the days, reasons for days off. To a page that is in 0…0.25 and 0.6…1, to a sheet in
  0…0.2 and 0.5…0.8. So do a dot and its reason that stand on the other side of the events there. From the
  line of a closed week they go straight to their new place.

## The time with the commute meanwhile

That of the week goes with its days: from a column it comes as when the week opens, and between page and sheet
it stays 20 below the figure. That of October or 2026 has gone in 0…0.1 from the column, before its row gets
lower, and in 0…0.2 from a page or a sheet. It comes with "Target today" in 0.85…1.

## A sheet that gets lower

By the height of the two rows of 2026, one after the other, so nothing jumps while an edge moves, and no two
texts share a place at any height at which it rests:

- 90…89: "Target today" goes. 89…88: the time with the commute fades below the bar and comes in that place.
- 88…86: 2026 goes down by 10 and stands in the middle of its rows, as WITHOUT.

## A window that gets narrow at once

The way of a window that is narrow already would draw the days over its edges. So what is left of a page
counts only by `W` 520…660: its halves by 500…630, side by side by 630…650, the calendars above them by
650…656. What is left of a sheet counts by 860…1020.
The time with the commute of October and 2026 comes there only in the column.

## What is open meanwhile

A week open in the column opens there again. So do the list of all calendars and the titles of work. Page
and sheet do not show them: the hours behind them are read there, and `Step.back` passes both over.
