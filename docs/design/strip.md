# Strip

The strip of weeks fills the width of the window at the foot of the screen, from `Heights.strip` down to
the line of the columns. Its dates and months stand below this line. `StripPicture` gives its marks in the
order in which they are drawn, and a view only paints them. A mark that is a text brings its forms, its
size, its weight and its room.

This page tells of the iPhone and of a narrow window. What is different beside the figures of a wide one
stands in [Mac](mac.md#strip-in-page-and-sheet): the glass, a year with its days, and the texts. One value,
`StripSpace.wide`, leads from the one to the other.

## Three lengths of time

`Place.unit` says which one the strip frames. The settings always frame a year, but not on a Mac, where
they are [a window of their own](mac-window.md#settings-and-first-run).

| | A few weeks | A month | A year |
| --- | --- | --- | --- |
| a week is | a column of day blocks | a narrower column | one bar: on site filled below, home as an outline on it |
| what moves | the strip under a fixed cursor | the same | the cursor over a strip that stands still |
| full tone | only in the glass | in the glass; the other weeks of the month nearly so | only the week at the hairline |
| frame | none, the glass is enough | around all weeks of the month, down around its name | around the whole year |
| below the line | the date of each Monday, then months | hours of the weeks in the frame, then months | hours of each month above its name |

With the days on site open, the columns open out into a grid, one row for each weekday and one column for
each week, see [Month, year and days on site](periods.md).

- A day on site is a filled block, a day at home an outline, and its height is the hours. The days on site
  lie at the foot of the column and those at home on top of them, so their share is seen. Among both,
  later days lie below earlier ones, as in the grid. [Without days on site](without-on-site.md#days) all are
  filled.
- The target of a week is a level line that lies behind its days and is as wide as they are. Days that
  reach the target hide it, also when only a few minutes are missing and the figures say "37.2 / 37.2". So
  a line above a week says that the target is not reached, and a week without one needs no second look. The
  days keep about half of the width of the line free above them, and always a pixel, on their way into the
  grid as well. Where the whole line has no room above this space it is thinner from end to end, and no day
  is ever cut. On an iPhone this is so when about a quarter of an hour or less is missing, and about half an
  hour while the strip is low below the [titles of work](calendars.md#work). In a year the days rise out of
  their bar before much of them is seen. They hide only as much of a line as is seen of them, so all lines
  fade evenly there.
- The line is `soft`. Near the cursor it turns to `ink` as the date of its week does, and goes on for
  `Design.Target.ends` beside the days, which keep the same space free there. So the ring of the cursor
  stands on it also in a week that has reached its target. Narrow weeks have shorter ends, and those of a
  year on an iPhone have none: the ring hides the line of its own week, and one beside the ring belongs to
  the week beside it. On the way to a year the ends go before the bar is seen, which is wider than the days.
- The ring stands around the middle of this line, also of a thinner one. The hours say how thick
  the line is and not the days, so it stays the same while these rise past it into the grid. The same few
  minutes give the same line at every height, also while the strip moves. Line and days find their pixels
  by themselves, so the space between them can be one pixel wider or narrower.
- When a change lets the week reach its target, or miss it, its line goes evenly from thin to whole or
  back, and the ring with it. When hours and target change together, as with a new day off, a line comes or
  goes at most once.
- A week without a target, or with nothing to work because every day is off, has no line.
- A day off has no block. It is seen as a lower target, and as a dot in the grid.
- The strip fades out at both edges of the screen, because it goes on there. A year does not fade.
- Small lines hang from the line of the columns: one for each week, shorter ones for the days, long ones
  between two months. They are in `edge`.
- The long line of a month stands before the week of its first Thursday. The frame holds all weeks that
  touch the month, so its side can stand one week further out. Then the long line stays, inside the frame.
  It goes only where a side of the frame takes its place.

## Labels below the line

All of them have 13 points for every size of text, because their room does not grow. Only the figures of a
year have 11 where a twelfth of it has no room for three digits, in windows narrower than about 370. The
first foot is 20 below the line of the columns and the second one 39, in a year 38. `Runner.months` has the names of the
months and the figures above them in a year. All other labels are marks beside the glass or in it.

| Label | Place | Weight and tone |
| --- | --- | --- |
| date of the Monday, "12", or "28 Sep" when it lies in the month before | first foot, centred below the week | medium, `soft` |
| the same for the week that is read | in the glass | semibold, `ink` |
| the same for the present week when it is not read | first foot | semibold, `now` as soon as the cursor has left the week and is no longer red itself |
| hours of a week in the frame of an open month, each with only its days in this month | first foot, in place of the date | semibold, `ink` |
| hours of a week with one calendar on the strip | first foot, in place of the date; the week that is read keeps its date when it has none | medium, `soft`; semibold, `ink` for the week that is read |
| hours of a month in a year, as a whole number, or "–" | first foot, centred over the name | medium, `soft`; semibold, `ink` for the month that is read |
| attendance rate of a month in a year in percent, "59" | the same place | the same |
| name of a month | second foot, 8 behind the long line at its start, or behind the frame of the month before; in a year centred | medium, `soft`; semibold, `ink` for the month that is read |

- No figure of hours is ever red. Where hours stand in place of the date, the present week has a tick
  instead: as wide as `Design.Line.now` and 6 long, hanging from the line of the columns. It is there
  while another week is read, from the middle of the way to a month to the middle of the way to a year,
  and below a few weeks while a calendar is on the strip. It switches like all that is red and is never
  pale.
- The name of a month stands in full where it fits, otherwise with three letters, otherwise not at all. It
  changes over in 0.24 s, and the view finds it again by `MonthLabel.id`. While its month begins beyond
  the left edge, it stays 12 from this edge.
- The frame around a month can end one week after the line of the next month, or begin one week before its
  own line. No side of it crosses a name: the next month then stands 8 behind the frame, and the month
  before ends 8 in front of it.
- In a year on a narrow screen a month has one letter. The width of a year of hours at rest decides, so the
  names change neither while it comes nor when its days open.
- Two kinds of text never cross in one place: the one is gone before the other comes. The dates go in the
  first half of the way to a month, and the hours of its weeks come in the second half. So it is with the
  names and figures of a year, and with hours that give way to attendance rates or to the hours of a
  calendar.
- Dates and hours never change their form on a way: the width of a week at rest decides, in a few weeks or
  in a month. On the way to a year the hours of the weeks fade while a week gets from 33 to 30 wide,
  before those of two weeks could meet.
- The hours of a week that lies in two months differ in both. While the frame goes over the border, those
  of the one have faded away before those of the other come.
- On the way straight from a few weeks to a year and back, the strip passes a month but shows nothing of
  it: no hours of its weeks, no frame and no tones. They would only flash. The frame is that of the year
  from the start. It opens around the week as it comes.
- The edge of the glass cuts no text. A date or hours that the glass meets lie in front of it as a whole,
  and all others beside it. So nothing is missing at the rim, and no text has two tones, with or without
  bend. While a week goes into the glass its text turns from `soft` to `ink`, between 0.7 and 0.3 weeks
  before the cursor.

## Runner

The runner is a clear piece of glass over the week that is read. It stands in the middle of the window, in
a year over the week of the cursor. `Runner` gives its box, its corners and all that is seen in it.

It covers a little more than the week: 1.5 on each side in a month, and around a single week 4, or 2 on a
small screen, where a date such as "28 Sep" beside it would touch it otherwise.

The glass of the system is no lens for the strip. Only a stripe in its middle stays straight; towards the
rims it mirrors the picture and tears figures and fine lines. So the app draws the weeks itself, above the
glass. The layers from below:

1. **Strip.** A `Canvas` paints `StripPicture.marks(on:)`. Its last mark is the sheet below the glass in
   `paneBelowGlass`, so nothing of the grey strip is seen through the glass.
2. **Contour and shadow.** The view draws them around `Runner.box`, because the glass of the system shows
   neither on a plain ground. The contour is a hairline in `contour` just outside the box. There are two
   shadows below it: the form 1 lower with a Gaussian blur of 1 in `depth`, and the form made 11 smaller
   on each side, 9 lower, with a blur of 10 in `shadow`. All of this lies outside the form only.
3. **Glass of the system** on `Runner.rest`, because it grows by itself under a finger:

   ```swift
   Color.white.opacity(0.001)
       .frame(width: runner.rest.width, height: runner.rest.height)
       .glassEffect(
           .clear.interactive(),
           in: .rect(cornerRadius: runner.radius, style: .circular)
       )
       .allowsHitTesting(false)
   ```

   On `Color.clear` it never answers a finger. Without `allowsHitTesting(false)` it takes the touch away
   from the strip. It has no tint.
4. **Rims.** At the left and at the right inside of the form lies a rim as wide as `Runner.rim`, so the
   glass looks thick: `depth` at the very edge, thinning out evenly to nothing. Above and below there is
   none, and between the rims the sheet stays clean. They lie above the glass of the system, because that
   shows its middle at its edges and hides what lies below them.
5. **Weeks.** A second `Canvas` paints `Runner.marks` in a layer of their own, clipped to the box and its
   corners. The layer is needed because `open` marks must take away weeks only, not the glass.
6. **Texts.** `Runner.labels` and then `Runner.months`, none of them clipped. The dates and hours that the
   glass meets go on beyond its edge. The names are 3.5 clear of it at rest, but under a finger it grows
   over them by about as much.
7. **Cursor.** `Runner.cursor`, not clipped, because its head reaches above the glass.

- Sheet, contour, shadow, glass and clip have the same `RoundedRectangle`, with `style: .circular`.
- A block turns from grey to ink exactly at the edge of the glass.
- The rims bend the outlines of the weeks a little, as a thick edge does. The package has done this
  already: the view paints finished outlines. The outer edge is bent and the line of a day at home lies
  just inside it, so days on site and at home end at the same place. The line at a target goes to the side
  with the edges of its days and stays at its height, because this height is a value. So days that rise in
  a rim can hide the line of a small miss there, but only while their week passes: in a year on an iPhone,
  whose weeks rest below the rims, nothing rises. No text is bent, and neither are the small lines below the
  columns.
- The glass swells by `Design.Runner.swell` at both ends when a finger comes down on it, and by
  `swellOfSide` on each side, as that of the system does. It stays so until the finger leaves. A finger
  beside it moves the strip and leaves the glass as it is, because the glass of the system answers only a
  touch on itself. As far as `Runner.growth` says, one more shadow comes: the form made 10 smaller on each
  side, 16 lower, with a blur of 15 in `shadow`. An inner shade in `depth` with a blur of 7 comes with it,
  in the layer of the rims. The light under the finger is that of the system.
  Where glass is drawn by hand, it is `glow` with a radius of 74 around the finger.
- With Reduce Transparency or Increase Contrast, layers 2 to 4 are left out. The sheet is `pane` with a
  border of 1 in `soft`, which lies above the weeks and below the cursor. The view asks for
  `runner(on:isBent:)` without bend.
- The runner never leaves the screen, also when it has grown under a finger. Near the edge it gets
  narrower on both sides, so the hairline stays in its middle. Then `rest` gets narrower under the finger,
  and the glass of the system fills `box` again as it grows. On the way to a year and back the runner goes
  straight to its place.

## Cursor

A hairline runs down the middle of the glass from the top of the strip, with a small triangle as its head
and a ring on the target. It is `now` in the present week and `ink` elsewhere. The colour switches when
the present week comes under it.

- It ends in the ring, whose inside is open. The weeks in the glass keep some distance from both. This gap
  is part of `Runner.marks` and only takes away weeks; it is never painted over the glass.
- Without a target or with a missing calendar the hairline is short and has no ring.
- With one calendar on the strip it ends 3 above the block of the week, or above the line of the columns
  in a week without hours, and has no ring.
- With the days on site open, only the head is left, because dates stand below it.
- In a year a small end of the hairline below the line of the columns shows the week.

## Hand

| Hand | What happens |
| --- | --- |
| drag | the strip follows the finger; the figures follow the week under the cursor in every frame |
| flick | it runs on and comes to rest on a whole week, further away for a faster finger |
| touch while it runs | it stops there; this is no tap |
| tap on a week | the strip goes to this week |
| tap on a day of the grid | the hours of its week open; in a year the strip only goes to this week |
| drag of the glass in a year | the strip stands still and the glass goes with the finger; it takes hold up to 22 from the middle of the glass |
| drag beside it in a year | the strip follows the finger, so the next year comes from the side; the figures turn to the year that is nearer |
| two fingers | the zoom follows them and the week under the cursor stays, however unevenly they move; when they leave, the nearest of the three lengths of time is framed, nothing runs on, and no button is pressed on which one of them came down; one that stays longer moves nothing |

- What is open stays open for the new length of time: hours, days on site, list or one calendar. The titles
  of work do so for a month and a year.
- In a window with page or sheet a month has weeks as wide as a week alone. So two fingers lead from the one
  that is framed to a year, or from a year to a week, and what is not framed never shows on the way.
- Each week holds the cursor for a short moment, as a dial does. The strip is seen at
  `week − depth · sin(2π · week) / 2π`. The depth is 0.5 for a few weeks and 0 once a week is as narrow as
  0.8 of its width in a month. It is divided by 1 + speed / 14, in weeks per second, when the strip
  goes on its own. Under a hand the depth stays the same however fast the hand is: under a finger on the
  strip or above it, a trackpad and a wheel.
- A year that a hand has pulled by more than 80, with its momentum, gives way to the next one. A push never
  leads past one, however fast it is, so nobody lands in a year that they did not mean. The glass goes with
  its week, stands at the end of the strip once this week has left it, and goes to the week of today or the
  first one of the new year. A hand that comes back in the same push finds the week that was read.
- Two fingers on a trackpad pull the years as well. The strip goes to the year at the first sign of their
  momentum, and what is left of it moves nothing.
- A step or a swipe above the strip also lets the next year come from the side, in the time of the way to the
  next week. A year further away takes the place of the one that is seen at once.
- A way to a far week is one glide of `Design.Movement.weekFromAfar`, not a run through all weeks.
- While the settings are open, a hand on the strip goes first: what a changed setting shows there ends.
- The hand touches the strip from its top to the foot of the months. `Screen` decides what a touch means,
  and [Architecture](../architecture.md) says how touches reach it.
