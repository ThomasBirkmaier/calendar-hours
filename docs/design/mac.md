# Mac

The Mac shows what the iPhone shows, with one difference: where the width allows it, the days of the week
always stand. A narrow window is the iPhone. A very wide one has two leaves with the index line of the
runner between them: the week on the left, the time around it on the right.

```text
This week                                                               ( i )
12 – 18 Oct
                            │     On site │ October             │ 1 more day
37.5 / 36  +1.5             │         60% │ 152.8 / 151.2       │        59%
          8:00   12:00   16:00            │ ━━━━━━━━|━━━━━━━    │     ━━━╎──
Mon 12    [ Focus  ][ Project  ]      8.5 │ 2026
Tue 13   ─[Workshop][ Project ]─      7.5 │ 1,427.3 / 1,672     │        63%
Wed 14   ─[ Focus  ][ Project  ]─     8.5 │ This week        Training    6.3
Thu 15   ─[ Focus ] [Project]─       6.75 │ Study         3  Errands       2
Fri 16    [ Focus ] [   ] Project    6.25 │ Family      1.5  Choir       1.5
══════════════════════════════════════════╪═════════════════════════════════
the strip
```

All that is not named here is as on the iPhone: tones, lines and glass in [Design](../design.md), the weeks
in [Strip](strip.md), a day in [Week open](week.md). Toolbar, menus, pointer and keys stand in
[Window on a Mac](mac-window.md), the settings in [Settings on a Mac](mac-settings.md).

- Lengths are points. `W` is the width of the window, `H` its height below the toolbar, which is the safe
  area. Heights count down from the lower edge of the toolbar. A text stands on its foot.
- "24…32 by `W` 680…1040" is 24 up to a width of 680, 32 from 1040 on, and mixed evenly between them.
- WITH and WITHOUT mean: days on site are counted, or no calendar has the role commute.

## Rule

Only the width of the window chooses the arrangement. The height only chooses sizes.

| Arrangement | Width | What always stands |
| --- | --- | --- |
| `column` | under 680 | the iPhone: the week is a line of days and opens |
| `page` | 680 to 1039 | the days below the figure of the week, October and 2026 side by side |
| `sheet` | from 1040 | the week on the left leaf; October, 2026 and the other calendars on the right one |

- Page and sheet are what the requirements call a wide window.
- An arrangement stays until the window is 16 narrower than its limit: a sheet down to 1024, a page down to
  664. So nothing flutters while an edge is held near a limit.
- The window opens with 1120 × 720 and is at least 400 × 600, both with the toolbar. No click changes this.
- While an edge is dragged, every place inside an arrangement follows it in the same frame, without a
  spring. Another arrangement comes by the spring of the opened week, 0.61 s, also while the edge is held.
  [From one arrangement to the next](mac-ways.md) says what happens on the way.
- A new width changes no meaning. What is open stays open, and the strip keeps its week.
- The rule is for windows with a title bar. `Room` gets this from outside, like the size, so `HoursScreen`
  still knows no platform. An iPhone is always a column and does not turn its picture when it is held sideways.

## Column

- Name and dates of the week stand in the title bar, so there is no headline. The top of the figure is 8
  below the toolbar. "On site" has its foot 11 below the top of the figure.
- There are no buttons at the bottom. The line of the columns is 55…60 above the lower edge of the window.
- `Design.Window.heights` is 588…808 here, a row of month and year 60, the row of the calendars 42 and the
  strip 164…244. The space left over goes in parts: figure 0.12, line 0.1, month 0.15, each row 0.22.
- `Design.Window.mostAir` has no limit: the strip never gets higher than 244. What is left over above 350,
  `Design.Open.mostAir`, moves the open week down with the row of the month, so it always opens downwards.
- When the days on site open, their figure is as large as the hours were and takes the place of "On site",
  which goes in 0…0.3 of the way. The chevron up stands behind the split below the line, "3 on site, 2 home",
  as for a month: 12 behind it, its middle 5.5 above the foot.
- By `W` 400…440, evenly: the days on site 74…86, their air 22…28, their room when open 120…128, a week
  52…56, a week of a month 34…38. The figure keeps 74…92 free for its target.
- Beyond a width of 440 the days on site take 0.17 of the rest, but at most 64, and the hours all other of it.
- The opened week has the foot of its figure at 46, that of "On site" at 19, that of the time with the commute
  at 66, that of the times at 93 and the first day at 106; WITHOUT the last two are 77 and 90. The rows of
  month and year are 46…60 high, and 16 higher with open hours WITH, as on the iPhone. No dates stand here, so
  the chevron behind the target does not go: it turns round and is the way back.

## Page and sheet

`S` is the top of the strip. Where no other range stands, a range in the page goes by `H` 548…892, one in
the sheet by `S` 300…540, and one of widths by `W` 680…1040 in the page and 1040…1512 in the sheet.

| Place | Page | Sheet |
| --- | --- | --- |
| margins | 24…32 | 24…40, also beside the index line |
| leaf of the week | all of `W` | the rest, at most 860; then both leaves in the middle |
| leaf of October and 2026 | each a half, 18…28 beside the index line | 330…460 |
| index line | in the middle, beside October and 2026 only | between the leaves, from toolbar to strip |
| days on site of the week | 0.19 of `W`, 128…180, after 40 of air | 104…160, after 40 of air |
| the same of October and 2026 | 64…96, after 20…36 of air | 78…112, after 28…44 of air |
| line of the columns | `H` − 60, on a whole point | the same |
| height of the strip | 132…244; from `H` 892 on 0.3 of the rest more, up to 354 | see below the table |
| top of the figure | 7…18 and 0.4 of the spare height | 8…30 and 0.45 of the spare height |
| size of the figure | 72…108 | 76…124, up to 20 more by `H` 908…1348 |
| bar of the days on site | 13…20 below the foot of the figure | 14…22 |
| foot of the times | 35…52 below the foot of the figure | 38…58 |
| a day, at least and at most | 22 and 64…84 by `H` 892…1348 | 24 and 64…92 by `H` 908…1348 |
| days end above what follows | 2…8 | 8…26 |

- The first day begins 13 below the foot of the times. All days share the height down to their end. What
  five days of the largest size leave over is the spare height.
- The strip of the sheet is 14 and 0.335 of the line of the columns high, 178…334, and up to 394 by `H`
  908…1348. The figure gets smaller where hours such as 38.8 and 122 for target and difference do not fit.
- **Page.** The calendars have a line 32…48 high below the days, October and 2026 a band 62…80 high below
  it, down to the strip. Name and figure are 17…20 by `W` 680…1040 on one foot, the bar 13 below it. When
  less than 28 would stay between the name of the month and its hours, the name is short: "Sep". Where even
  that is not enough, as in a narrow page for a target of 1,672.5, the hours get smaller until 28 stay. The
  days that October still needs have a short form too, "10 more", when the words would come closer than 3 to
  the frame around its days on site. The time with the commute has its foot 39 below the bar. For it both
  rows end 16 lower WITH while the hours of one are open. The strip gives this, and its weeks keep their width.
- **Sheet.** Both leaves share one grid, so the lines of the days go on beyond the index line. A row of the
  right leaf is a day of a week with five days, also when the week on show has more of them. Its lines lie
  above 2026 and above each row of the calendars, none between the two rows of 2026 and none above October.
  - October has the feet of the week: its name on that of "On site", its figure on that of the hours, its
    bar on the bar of the days on site. The figure is 28…36 semibold, the days on site 0.8 of it, the target
    0.62 of it but at least 17. The name is 20; the remaining days stand at the end of its line.
  - 2026 stands in the middle of the first two rows of the days. Its figure is 22…28, the bar 13 below its
    foot, the name 18 and 14 above its top. The calendars have the next three rows.
  - "Target today" stands on the foot of the name and ends with the column of the hours. The time with the
    commute has its foot 20 below the bar. For it 2026 stands 10 higher WITH, also with nothing open. Where
    these rows have less than 90, it [replaces "Target today"](mac-ways.md#a-sheet-that-gets-lower) in the open
    year instead. The mark stays, and both are spoken.

To test against, with five days and a toolbar of 52, so `H` is the height of the window less 52. "In a year"
is the width of a week there. The last column is the figure WITHOUT days on site; all else is the same.

| Window | Figure, its foot | Times | First day | A day | Strip | Columns | Index line | A week | In a year | WITHOUT |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 400 × 600 | 82, 70.7 | – | – | – | 329 | 493 | 200 | 52 | 7.1 | 90.2 |
| 440 × 700 | 90.2, 85.2 | – | – | – | 406.2 | 592 | 220 | 56 | 7.5 | 99.2 |
| 440 × 944 | 92.1, 108.2 | – | – | – | 588 | 832 | 220 | 56 | 7.5 | 101.4 |
| 860 × 600 | 72, 59.3 | 94.3 | 107.3 | 30.5 | 356 | 488 | 430 | 48 | 15.3 | 77.5 |
| 756 × 944 | 108, 96.5 | 148.5 | 161.5 | 58.1 | 588 | 832 | 378 | 50.6 | 13.4 | 118.8 |
| 1120 × 720 | 94.1, 84.7 | 130.2 | 143.2 | 46.5 | 390.3 | 608 | 715 | 48 | 20.2 | 103.5 |
| 1512 × 944 | 123.9, 121.1 | 179 | 192 | 64 | 539.3 | 832 | 956 | 61.3 | 27.6 | 136.2 |
| 2560 × 1400 | 144, 225.7 | 283.7 | 296.7 | 92 | 894 | 1288 | 1480 | 64 | 47.4 | 158.4 |

The same windows with their columns: from where to where the hours stand, then the days on site.

| Window | Week | October | 2026 |
| --- | --- | --- | --- |
| 400 × 600 | 20…284, 306…380 | the same | the same |
| 440 × 700, 440 × 944 | 20…306, 334…420 | the same | the same |
| 860 × 600 | 28…628.6, 668.6…832 | 28…299, 327…407 | 453…724, 752…832 |
| 756 × 944 | 25.7…546.7, 586.7…730.3 | 25.7…263.8, 287.1…357.9 | 398.1…636.2, 659.6…730.3 |
| 1120 × 720 | 26.7…534.3, 574.3…687.8 | 741.7…979.3, 1010…1093.7 | the same |
| 1512 × 944 | 56…716, 756…916 | 996…1300, 1344…1456 | the same |
| 2560 × 1400 | 580…1240, 1280…1440 | 1520…1824, 1868…1980 | the same |

And their rows: "20, 172.3" is a size and its foot, a number alone in the third and in the sixth place a
size on the foot of the hours. In page and sheet the first week of a year with days begins 34 from the left.
WITH, all feet and the bar of 2026 are 10 less in these sheets, where its two rows have 93 to 184.

| Window | Block | Days on site | October: name | Hours, foot | Target, on site | Bar | 2026: name | Hours, foot | Target, on site | Bar |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 400 × 600 | – | 26 | 20, 172.3 | 20, 172.3 | 20, 20 | 185.3 | 20, 237.9 | 20, 237.9 | 20, 20 | 250.9 |
| 440 × 700 | – | 26 | 20, 212.4 | 20, 212.4 | 20, 20 | 225.4 | 20, 293.7 | 20, 293.7 | 20, 20 | 306.7 |
| 440 × 944 | – | 26 | 20, 300.5 | 20, 300.5 | 20, 20 | 313.5 | 20, 421.4 | 20, 421.4 | 20, 20 | 434.4 |
| 860 × 600 | 18.9 | 34 | 18.5, 313.5 | 18.5, 313.5 | 18.5, 18.5 | 326.5 | as October | the same | the same | the same |
| 756 × 944 | 34 | 34 | 17.6, 536.5 | 17.6, 536.5 | 17.6, 17.6 | 549.5 | as October | the same | the same | the same |
| 1120 × 720 | 28.8 | 34 | 20, 27.3 | 31, 84.7 | 19.2, 24.8 | 101.7 | 18, 173.3 | 24.3, 205 | 17, 19.4 | 218 |
| 1512 × 944 | 34 | 34 | 20, 42 | 36, 121.1 | 22.3, 28.8 | 143 | 18, 238.3 | 28, 272.7 | 17.3, 22.4 | 285.7 |
| 2560 × 1400 | 34 | 34 | 20, 132 | 36, 225.7 | 22.3, 28.8 | 247.7 | 18, 371.1 | 28, 405.4 | 17.4, 22.4 | 418.4 |

## Week in page and sheet

- The target stands 10 behind the hours, 28 or smaller as at rest; the difference 20 behind it, 17 `soft`.
  An empty week has its reason in this place: "Nothing planned yet" or "Nothing recorded".
- The time with the commute stands 20 below the figure, also with nothing open, because the days are there too.
  October and 2026 have theirs only with their own hours, not with days on site or a calendar on the strip.
- "On site" is 15 `soft`, its foot 11 below the top of the figure as in the column. The days on site are 34
  medium. The upright hairline goes from the top of the figure to 3 below the bar. There is no line of the
  week, and no chevron at rest.
- The times go from 7:00 to 21:00 in every week, and further only for an event outside, so they stand still
  while the strip runs. Names of days take 68 at the left, their hours 58 at the right.
- The hours of a day are exact to 0.01, without zeros at the end: 8.5, 10.25.
- A block is 0.62 of its row, 15…34 high, with corners of 5.
- An event has its name: in the block when it fits with 4 at both sides, else 6 beside the block in 13
  `soft`, on the right if there is room or on the left, else cut with "…" in a block of at least 42. A
  narrower block without room beside it has none. A block of several events says "Focus +1".
- A gap between two blocks holds one name beside a block. The next one finds only what is left of it.
- **Day off:** the dot stands 5 behind the start of the times and the reason 12 behind the dot. With events
  the dot stands 10 behind the last one and its name, else before the first one. Where that has no room, the
  names beside the blocks of this day go. If even that is not enough, the dot stands alone, and the reason is
  read with an event: beside events it stands in full or not at all.
- **Day without events:** "No work, no commute" stands in the place of a reason, without a dot, or "No work"
  WITHOUT days on site and [while a commute calendar is missing](states.md).

## Strip in page and sheet

- A week is 0.22 of the height of the strip without its upper 14 wide, 48…64. A month has weeks of the same
  width, so nothing moves when it opens: hours replace the dates below its weeks, all others keep theirs.
  With a calendar on the strip they keep its hours.
- A date with its month, such as "28 Sep", stands 6 behind the line of the month. Just before the glass, and
  in the glass of a week narrower than 52, it would touch something: there the day alone stands.
- The glass has 4 beside the week, corners of 14 and ends 26 below the line of the columns, also for a month.
- A year fills the window between 24 on both sides, 34 on the left with letters of the weekdays. Its weeks
  are at most 0.75 of a week wide, so opening it never zooms in. In a wider window it stands in the middle.
  The weeks of other years are not drawn.
- A week of the year keeps its days from a width of 15 on, else it is one bar. Between 14.8 and 15 both are
  seen, so nothing jumps while an edge of the window moves. Between two days there is always at least one
  pixel of the display, the same everywhere.
- In a year the glass, with corners of 9, makes room for itself. The weeks beside it move 4.5…3.6 away by a
  width of a week of 14…28, the `n`-th one (9 − `n`) / 8 of this, up to the eighth. Long lines part the
  months; their names are full where four weeks have 78.
- In a year the index line goes on along the top of the strip to the glass, in `edge`.
- The strip fades out over 44 at both edges. A text below it goes by its own edges, not by the middle of its
  week: it has gone before it touches the edge of the window. A name of a month has gone, without a fade,
  when the next one reaches it.
- The grid of days begins 20 below the top of the strip in every arrangement, 10 lower than on the iPhone,
  so the label of the pointer covers no box. In a low window its days are low as well, so their corner is at
  most their height divided by 2.8, else they would be pills.
- The line at a target is 1.2 wide in every arrangement, which is two pixels here, and at least a pixel
  stays free above the days. Above a week that misses its target by a few minutes the line has one pixel. It
  goes a pixel up with the ring where the hours leave it less than a whole one. The ring keeps the 1.333 of
  the iPhone: four pixels for both.
- In page and sheet the week that is read has ends of this line in a year as well. Where the glass has no room
  for the whole of them, they are seen up to 2 from its edge, with and without bend.
- The letters of the weekdays are centred 14 from the left edge of the window, in a year 20 before its first week.

## Other calendars in page and sheet

- **Page:** the line of the iPhone, but each calendar is a button. "+2" leads to the next ones in the same line.
- **Sheet:** two columns with 28 between them and three rows. The first place has the period: "This week",
  "October" or "2026". Names stand left and hours right, 15. With more than five calendars there are four,
  and the last place, such as "+7", leads to the next ones. Nothing opens for this.
- A [dot](calendars.md) stands before each name, as in the list of the iPhone, which no tap opens here.
- The calendar on the strip has a line of 1.33 in `ink` below its name. It is always among those shown, in the
  first place if it would not be there. The number at the end is that of all calendars that are not shown.
- A calendar keeps its page and its place, whatever is on the strip. The one that gives its place away for the
  calendar on the strip is in the menu. A name that is cut has its full text as a tooltip.
- **Its events** stand in the days, because these are where a week shows its events. Its blocks are full in
  `soft`, with names in `siteText`, and its hours stand at the right. Its own name, 13 semibold in `ink` and
  at most 78 wide, stands at the left on the foot of the times. All figures keep the hours of work. The rows
  change together with the strip: the old blocks go in the first half of its way, the new ones come in the
  second, and a row for a Saturday or an earlier first hour goes with them. With a month or a year open the
  days still show the week in the glass. Titles with their hours and "Work" are for the column only.
- While days on site are open, the same place says what the blocks mean and counts them for the period: a
  full block "On site 3", an outline "Home 2", a dot "Off 0".

## What opens

| Click on | Column | Page and sheet |
| --- | --- | --- |
| hours of the week | opens and closes the days | back to the week when something else is open, else nothing |
| hours of October or 2026 | weeks or months on the strip; an open list or calendar stays | the same; no figure moves, and a calendar stays |
| days on site | the grid; the share gets large | the grid; nothing above the strip moves |
| a calendar | the list of all calendars, and there: its hours on the strip, and above it those of its titles | its hours on the strip, and its events in the days |
| "Work", a title | in the list the titles of work; the events of the title | neither is there |
| a week on the strip | goes there | the same |
| a day of the grid of a week or a month | goes to its week, closes the grid, opens the hours | the same; the days show this week |
| a day of the grid of a year | goes to its week, the grid stays | the same |
| an event or a way to work | the events of its day | its times and its name stay on the line of the times |
| a day off, a day without events | the events of its day | nothing: its row says why it is empty |

- The hours of the week always stand in page and sheet, so "open" means on this page what a click has opened.
  At the start and with nothing else open `Place.open` is nil, and is read like `.hours(.week)`.
- In page and sheet a hairline frame comes around the figure, up to the upright hairline and 12 outside the
  leaf; for the week from 13 above the figure to 14 below the bar, but at least 15 above the foot of the
  times. In the page October and 2026 have the frame of their row. On the sheet that of October begins with
  that of the week and ends 14 below its bar, or 26 for its hours WITH, and that of 2026 has its two rows.
- The weeks on the strip get a frame as well. A chevron up stands 14 behind a name or 12 before the days on
  site. "On site" moves 17 to the left for it. The frame travels to the next figure by the springs of the iPhone.
- The pointer reads other events meanwhile, and the one that was clicked comes back. It stays until a click on
  it or on another one, Escape or another week. `DayPage` is not used: the rows say all of it.

## States

- **Days off alone:** "Off" as the figure, without difference.
- **Nothing planned:** "0" in `soft` with the target, without difference, and behind it "Nothing planned yet" or
  "Nothing recorded". This is said once, and not in the rows of the days as well.
- **Weekend with hours:** one or two more rows; all rows get lower together.
- **A year without today** has no red mark and no "Target today", as a month.
- **No access:** the page of the iPhone in the middle of the area below the toolbar, its title 30, its text
  15, its button 36 high, "Open System Settings". The toolbar is empty but for the notices. Settings, Help
  and all of View but Full Screen are dimmed.
- **[WITHOUT days on site](without-on-site.md)** there is no gap. By `onSite` from 1 to 0 the days on site
  fade with their hairline where they are, gone at 0.55. The hours of each leaf go on to its right side. The
  figure of the week gets a tenth larger from its foot, but its top stays at least 3 below the toolbar. All
  blocks are full. No height changes but those for the time with the commute. ⌘4 and the goal are not there.
  - In the column the days on site do not fade: they leave over the right edge of the window, with their
    hairline. The hours, their bars and the line of the week go on to the right margin. The target of a full
    week stands at 0.94 of this width then, as those of month and year do. A week with more hours than this
    width holds takes all of it but for 14 for each day off.

**What the app has to say** has the texts of [Causes, notices and rules](states.md) and two places, WITH or WITHOUT:

| | A cause: a figure is missing | A notice: no figure is missing |
| --- | --- | --- |
| Texts | "Vacation calendar missing", "Commute calendar missing", "Calendars missing", "Which calendar is for work?" | "Last change not saved", "App update needed", "Which holidays are off?"; in a window less than 500 wide "Not saved", "Update app", "Holidays?", spoken in full |
| Place | page and sheet: right end of the leaf of the week, its top 14 above the foot of "On site"; column: the row below the line of the week, as on the iPhone | every arrangement: in the toolbar in the place of "Today", its right end 6 before the i |
| Form | 15 `soft` in one line, ends at the right; the framed word "Choose" 9 below | 13 `soft` in one line; the question is a framed word itself, 13 semibold |
| Gives way | days on site, bars, targets, difference, as on the iPhone; [only the days on site](states.md) while nothing but a commute calendar is missing | nothing |

- Several missing calendars are one cause. "Choose" opens the first of these questions, which has their names.
- A notice belongs to no week. It stands while the present week is read; in every other week "Today" has the
  place. The toolbar fades both. It goes when its reason has gone. It stays while the settings are open, but
  the question goes, because the sentence of the holidays asks it. The notices stay while the strip shows the
  week of a changed setting: nobody reads that week, so "Today" does not come.
- Several notices stand one below another in the order of `HomeFigures.notices`, in the middle of the height
  of the toolbar: 17 from line to line, 15 when there are three. The box of the question is 23 high alone and
  19 below another notice. When it stands alone, it takes its click in a height of 36, as the buttons beside it.
- A cause and a notice can stand together. VoiceOver announces each once when it comes, and not again until
  its reason has gone. It reads the cause behind the figures of the week and a notice in the place of "Today".
- Without a work calendar the figures of work are "–". The days stand with their times and "–", without
  blocks, and still show the events of another calendar.
