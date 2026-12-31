# Widgets

The widgets show the same marks as the app: the line of the week, the bars and their notches. A tap leads to
the app. Only the weeks in the list of the [large widget](#large-378--394) and the columns of the one with
[seven weeks](#seven-weeks-378--394) do something else.

The background is `card`, given with `.containerBackground(for: .widget)`, in the large widgets a gradient. On a
Home Screen that is clear or tinted the system takes it away and gives one colour, so the tones become
strengths, as on the Lock Screen: `soft` 0.85, `homeAway` 0.65, `rail` 0.55, `siteAway` 0.5, `line` 0.3. Where
it takes the background and the hues away, as behind the windows of a Mac, they get the
[greys for it](mac-window.md#voiceover-widgets-and-accessibility-settings).

Texts have fixed sizes, so all of them are complete at every size of text that the user has set. Lines and bars
lie on whole pixels, at a `displayScale` of 2 as well as of 3. Blocks are filled or outlined, so they keep their
meaning when the system tints a widget.

The places are those of the sizes named here. In another size the texts keep their distance from the edges
and the lines get longer or shorter. A widget lower than 155 is arranged at a height of 155 and shown
smaller as a whole, because its rows would touch otherwise. The large ones are always arranged at a height of
394 and shown smaller or larger as a whole. This leaves it a width between 372 and 394 on every iPhone.

## Small, 170 × 170

| Element | Place | Look |
| --- | --- | --- |
| "This week" | 16, foot at 31 | 15 semibold, `ink` |
| hours | 14, foot at 92 | 43 medium, tracking −1.8, `ink` |
| target | 5 behind the hours, same foot | 17, `soft`: "/ 36", or "h" without a target |
| line of the week | 16 to 154, middle at 133 | below |

**Line of the week.** 16 high. Its width stands for the hours or the target, whichever is more, and for 44
hours at least. Each day has 1 free at both sides and corners of 3: filled in `site`, or an outline of 1
in `home`. [Without days on site](without-on-site.md#widgets) all are filled. No letters. A rail in `rail`
goes on to the target, from 3 behind the last day. The notches in `ink` are 3 long and `Design.Line.target`
wide, from 2.5 outside the days.

## Medium, 364 × 170

Three rows: "This week", "October" and "2026", with their feet at 32, 84 and 133.

| Element | Place | Look |
| --- | --- | --- |
| name | 16 | 15 semibold, `ink` |
| hours and target | end at 238 | 15: hours semibold in `ink`, " / 36" regular in `soft` |
| days on site | end at 348 | 15 semibold, `ink`; "–" in `soft` without a recorded day |
| line of the week | 16 to 242, middle at 48 | as in the small widget, 10 high |
| bars of month and year | 16 to 242, middle 13 below the foot | bar 4 in `ink`, rail in `rail`, target at 0.94, notches 2.5 long from 4.5 beside the middle |
| target up to today | on these bars | 11 high, `Design.Line.now` in `now`, with 1.33 of `card` at both sides |
| bars of the days on site | 268 to 348, on the same middles | bar 4 in `site`, rail in `home`; the month has notches at its goal, 2.5 long, from 2 outside the bar |
| hairlines | level at 63.5 and 112.5 from 16 to 348, upright at 253 from 18 to 152 | `line` |

[Without days on site](without-on-site.md#widgets) the rows have the whole width, and the line of the week has
a scale of its own there.

## Large, 378 × 394

On the Home Screen of the iPhone. A week lies under a glass, below it the weeks before it run back in time, and
the month and the year stand at the foot. The margins of the texts are 20 and 358.

**Glass.** From 7 to 371, 7 to 175, with corners of 26, which follow those of the widget. It is drawn as a matt
body that stands out as the camera does on the back of an iPhone, and nothing of the list is seen in it: a
gradient from #FFFFFF to #F8F8F8, in the dark from #323232 to #222222, on a ground from #F7F7F7 to #EAEAEA, in
the dark from #1E1E1E to #0D0D0D. Light comes from above:

- The shoulder is round over about 8: light lies on it at the top and a little shade at the foot.
- The edge is `Design.Line.plain` wide: #D4D4D4, in the dark from #9E9E9E at the top to #3D3D3D in the middle.
  It ends before the foot, where only the shadow follows. A line above it would look like a second edge.
- Three shadows of black fall down from it, each with its radius, its way down and its strength on a light and on
  a dark background: 3, 2.5 and 0.34 or 0.8 where it stands, 7, 4 and 0.2 or 0.6 around it, and 21, 13 and 0.11
  or 0.45 for the long one. The first week below keeps a contrast of 4.5 to 1.

For a person who asks for more contrast the edge has the tone `edge`. Where the system gives the colour, there is
no shadow: the pane has 0.3 of the strength at its top, soon 0.17, and 0.04 at its foot, and its edge 0.9 at the
upper left and the lower right corner and 0.35 between them.

| Element | Place | Look |
| --- | --- | --- |
| name and dates | 20, foot at 35 | 17: "This week" semibold in `ink`, 8 behind it "12 – 18 Oct" regular in `soft` |
| "On site" | end at 358, foot at 35 | 15, `soft` |
| hours | 18, foot at 85 | 54 medium, tracking −2.4, `ink` |
| target | 8 behind the hours, same foot | 24, `soft` |
| attendance rate | end at 358, foot at 85 | 34 medium, tracking −1.4, `ink` |
| time with the commute | 20, foot at 104 | 13, `soft`: "42 with commute" |
| day off beside work | end at 358, foot at 104 | a dot and the reason, 13 `soft`: "• Sick" |
| days | 20 to 324, middle at 138 | 36 high, corners of 7, 1.5 free at both sides; notches 4.5 long |
| in each day | in the middle, feet 3.2 above and 13.6 below that of the days | the letter 13 semibold, the hours 13, on a filled day in `siteText`, or cut out where the system gives the colour. A day narrower than 20 has no hours |
| today | 6.5 below the day | 12 wide, `Design.Line.now` in `now` |
| difference | end at 358, foot at 143 | 15, `soft`: "+1.5" |

**List.** Four weeks, 31 apart, the first one with its middle at 190.5.

| Element | Place | Look |
| --- | --- | --- |
| date of the Monday | 20, foot 4.6 below the middle | 13 medium, `soft`: "28 Sep" |
| days | 74 to 314 | 13 high like those of the small widget, in `siteAway` and `homeAway`, notches in `soft` from 2 outside |
| hours | end at 358 | 13 medium, `soft` |

All five weeks have one scale: 44 hours, or more if one of them needs it.

**Another week.** A tap on a week of the list brings it onto the glass, without the app. The list then holds the
three weeks before it, and as its last row the present week, "Now" 13 semibold in `now` below a hairline. A tap
there leads back, and after five minutes the present week stands on the glass again by itself. Each week is one
view in both places, so the system moves its days from one to the other. The digits of the figures roll. A row
is 31 high from edge to edge for a finger.

**Month and year.** Level hairlines at 302 and 344, texts with their feet at 325 and 366, bars 11.5 below them.
Everything else is that of the medium widget, counted from the right margin. Without days on site the rows have
the whole width.

## Seven weeks, 378 × 394

The calm large widget, a widget of its own beside the other one. One week is a large number, and below it stand
the present week and the six before it as columns. Tones and lines tell the rest, so that it needs few words.

The columns never move. A glass lies over the week that is read, and everything above the columns belongs to it.
The margins are 20 and 358 again, and the glass, its light and the ground are those of the large widget.

| Element | Place | Look |
| --- | --- | --- |
| name and dates | 20, foot at 37 | as on the glass of the large widget |
| attendance rate | end at 358, foot at 37 | 17: "60%" semibold in `ink`, " on site" regular in `soft`. The whole line has 15 or 13 if its texts need more room |
| hours | 17, foot at 112 | 76 medium, tracking −3.4, `ink` |
| target | 9 behind the hours, same foot | 25, `soft` |
| days | the last one ends at 358, one each 17.5, foot at 97 | 10 wide, corners of 3, 40 high for 9 hours. A dot of 4 in `soft` for a day without hours |
| letters of the days | in the middle of each, foot at 112 | 11, `soft`; today bold in `ink` |
| columns | the middles from 32 to 346, foot at 274 | 24 wide, corners of 5, 136 high for 44 hours |
| target of all weeks | behind the columns from 20 to 358 | one line of `Design.Line.fine`, in soft curves lower where a day was off |
| glass | 48 × 178 around the column, from 127 | corners of 18 |
| on the glass | beside the column | the column darker, and two notches in `ink` at the target, 5 long, from 2.5 outside |
| names of the weeks | below the columns, foot at 293 | 13, `soft`: "W41"; on the glass semibold in `ink`; the present week "Now" semibold in `now` |
| month and year | 20 and end at 358, feet at 349 and 370 | 13 in `soft`: "October · 59% on site"; below it the hours as in the medium widget, 17 |

Longer days and longer weeks make the scale larger for all of them. Saturday and Sunday have a bar only with
hours, and the large number then gets smaller.

**On site and at home.** In a column the days on site are one part at the foot and those at home one above it, 2
apart, with corners of 1.5 where they meet. The part on site is the darker one. So nobody reads the share, but
it is seen. This is the only place where a grey and not an outline tells both apart, because seven outlined
columns would look restless. With more contrast the days at home are outlined here as well. A column or a bar has
one tone where nothing is known of days on site.

| Tone | Light | Dark | Where the system gives the colour |
| --- | --- | --- | --- |
| on site | #A2A2A2 | #636363 | 0.52 |
| at home | #CFCFCF | #3A3A3A | 0.26 |
| on site, on the glass | `ink` | `ink` | 1 |
| at home, on the glass | #ABABAB | #7C7C7C | 0.48 |
| on site, beside the number | #4A4A4A | #C6C6C6 | 0.88 |
| at home, beside the number | #BDBDBD | #5A5A5A | 0.38 |
| line of the target | #ABABAB | #5E5E5E | 0.45 |

**Another week.** A tap on a column moves the glass there, without the app. A tap on "Now" leads back, and so do
five minutes. The choice is the same one as in the large widget, but a week without a column is not read here.
All between the middles of two gaps belongs to a column for a finger, 52 wide and 178 high.

## Lock Screen, rectangular, 158 × 60

These are the sizes that an iPhone 16 Pro Max gives. Three lines, with their places counted from the middle:

- "This week": 15 semibold, at 2, foot 16 above. On the same foot the hours and the target end 2 before the
  right edge, 15: "37.5" semibold, " / 36" regular with 0.85 of the strength.
- The line of the week from 1 to 3 before the right edge, middle 2 below, 15 high, with the letters of the days:
  11 semibold, foot 4 below the middle of the line. On a filled day the letter is cut out, so that the wallpaper
  shows through. A day narrower than 7 has no letter.
- "On site" and the attendance rate of the week, 15 semibold, foot 29 below. It is that of the week and not of the
  month, as the hours and the days above it are.
- Notches, rail and scale are those of the small widget.
- The system gives all colours. The rail has 0.55 of the strength.

While a cause withholds a figure, "Calendar missing" stands in the place of the attendance rate, 13 with 0.85 of
the strength, also [without days on site](without-on-site.md#widgets). Without them and without a cause there are
two lines: the feet at 24, the middle of the days at 49, 22 high, with letters of 13 and their feet 4.7 below the
middle.

## Lock Screen, round, 60 × 60

Nothing lies behind the round widgets: at its head and at its foot a circle is narrower than their texts. That of
the week has in the middle, in a widget 76 high:

- hours: 20 semibold, tracking −0.4, foot at 34;
- a line 42 wide at 43: the rail with 0.6 of the strength, a bar of 3, notches of 2 at the target, 3
  beside the middle. The scale is that of the line of the week;
- "/ 36": 13 with 0.85 of the strength, foot at 62.

While a cause withholds the target, "Calendar" and "missing" take the place of the line and of "/ 36", 13 with
0.85 of the strength, the foot of the first line at 48.

## Lock Screen, one line

"This week 37.5 / 36" as plain text of the system, which arranges it itself. So it gets the text without a
box of the app around it. While a cause withholds the target, it is "This week 37.5 h, calendar missing", and
"37.5 h, calendar missing" where this does not fit.

## Lock Screen, round with several periods

Two widgets show one figure for each period, below the word that says what the figures are: "on site", or "hours"
for somebody who does not use days on site. "This month" has the month and the year, so nothing stands twice
beside the rectangle. "Week, month and year" has the week as well and tells everything alone. Feet are counted
from the middle. The letters "W", "M" and "Y" begin 27 before the middle and the figures end 28 behind it.

| Element | Two periods | Three periods |
| --- | --- | --- |
| "on site" in the middle, regular with 0.85 of the strength | 13, foot −17 | 12, foot −18 |
| letter, regular with 0.85 of the strength | 14 | 14 |
| figure, semibold: "39%" | 15 | 14 |
| feet of the lines | 5, 26 | −3, 13, 29 |

Hours are whole, "153", and have a decimal place below 10, "9.5". While a calendar is missing, only the cause
stands there, and without days on site the hours. `WidgetPage.tally` has all that these widgets show.

## This month, small

A widget of its own for the present month. It shows the days on site, or the hours for somebody who does not use
days on site. `WidgetPage.glance` has all that a small widget and the round one of the week show.

- **Small, days on site:** "October" 15 semibold with " on site" regular in `soft`; the attendance rate, which
  looks like the hours; a bar from 16 to 154 with its middle at 128, 7 high in `site` on a rail in `home`,
  with notches at the goal, 2.5 long, from 2 outside the bar; the remaining days, 13 in `soft`, foot at 154:
  "1 more day".
- **Small, hours:** "October"; the hours with "h" behind them, because the target of a month is too long for
  this place; a bar from 16 to 154 with its middle at 128, which looks like that of October in the medium
  widget but has no mark of today; "Target 151.2", 13 in `soft`, foot at 154.
- **Old figures:** the age takes the place of the last line, "1 more day" or "Target 151.2".
- **A vacation or holiday calendar missing:** the small widget shows the hours with "h" instead of the
  attendance rate, without " on site" and without a bar, and the cause below them.
- **A commute calendar missing:** the small widget shows the hours, and as the target is certain, it stands
  behind them in place of the "h": "152.8 / 151.2". The target keeps its size, and the hours get smaller so that
  both fit between 14 and 154, to 0.6 at least. The bar stays, and the cause stands at the foot.

## When something is missing

| State | Small | Medium | Lock Screen |
| --- | --- | --- | --- |
| vacation or holiday calendar missing | "37.5 h", days without target; "Calendar missing" at 16, foot at 158, 13 `soft` | hours with "h" and without bars; in the right column "Calendar" and "missing", 13 `soft`, in two lines that end at 348, feet at 32 and 49. [Without days on site](without-on-site.md#widgets) a line at the foot | hours without target, and the cause as told above |
| commute calendar missing | "37.5 / 36", rail and notches stay, a day without a known commute is an outline; "Calendar missing" as above | hours, targets, bars and marks of today stay; the right column as above | the week keeps its hours, its target and its days, of which one without a known commute is an outline. The rectangle has the cause in the place of the rate, and the round widgets with several periods have it alone |
| work calendar missing or not chosen, no access | only the cause, in as many lines as it needs | the same over the whole width | the cause in place of the line |
| nothing planned | "0" in `soft`, empty rail with its notches | the same, days on site "–" | the same |
| days off alone | "Off" in `soft`; for a week no line, for the month an empty rail | the same for each row, the year like the month | the same |

**The large widget.** It says the same as the medium one, with these differences. Beside figures the cause ends
at 358 on the foot at 104, in the place of the reason for a day off, and it tells the role of the calendar. The
attendance rates go with their column, so the month and the year have the whole width. A week off as a whole has
no line: a dot and the reason stand in its place, 15 on the glass and 13 in the list, where they also take the
place of the hours. A week without an event has an empty rail, and on the glass "Nothing recorded" below it, 13
in `soft`, foot at 158. The age of old figures takes the place of the dates.

**Seven weeks.** The cause stands in the place of the attendance rate, always in few words: "Calendar missing". The
age of old figures takes the place of the dates. A week off as a whole is a dot of 6 at the foot of its column,
and when it is read, the reason stands in the place of its days, 15 in `soft`, and ends at 358. A week without an
event has neither a column nor a dot. Its target stays.

**Only a text.** Without a single figure there is no name either. The text stands in its place: at 16, foot
at 31 in the small and at 32 in the medium widget, 15 in `soft`, its lines 19 apart. An empty rail in `rail`
closes the picture: at 133 from 16 to 154, or at 146 from 16 to 348. In the large widget it stands on the glass,
foot at 35, with a rail in the place of the days, of each week and of both bars. In the one with seven weeks its
foot is at 37 and the rail at the foot of the columns. So it is the same widget at a glance.

**Old figures.** Once figures are older than two hours, the widget says so: "As of 14:20", 13 in `soft`.
In the small widget it stands at 16 with its foot at 158. A cause takes its place. In the medium widget it
stands 8 behind "This week", and alone where both do not fit. The Lock Screen has no room for it.

The figures of one reading last until the end of the next month. After that "Open the app to refresh" stands
there alone.

**Which calendar.** Where the cause stands alone, it tells the role of the calendar: "Work calendar missing",
or "Calendars missing" where several roles lack one. So it does in the medium widget without days on site,
where it has a line of its own below the figures. Beside figures and in the round widget there is no room for
the role: it is always "Calendar missing" there, or "Calendars missing". VoiceOver speaks the names everywhere,
and the role as long as it is a single one: "Vacation calendar missing: Trips", but "Calendars missing: Office
and Trips".

## VoiceOver

Each widget but the large ones is one element. It speaks the period with its hours and its target, in the medium
widget and in the rectangle with the days on site, then the cause or the age.

The large widget has one element for the glass, a button for each week of the list, and one element each for the
month and the year. The glass speaks the hours with the target and the time with the commute, the attendance
rate and the difference, then each day with its hours and whether it is on site, the reasons for days off, and
the cause or the age. A button speaks the name, the
dates and the hours of its week, and the reason for one that is off as a whole.

The widget of seven weeks has one element for the week that is read, which speaks as the glass of the large one
does, a button for each other week, and one element each for the month and the year.

The widget of the month speaks one sentence: the attendance rate with the days that the goal still needs, or the
hours of the month with their target. This is more than its words show, because nobody hears the bar and its
notches. So it stays the same when the age has taken the place of the last line. The round widgets with several
periods speak such a sentence for each of them.
