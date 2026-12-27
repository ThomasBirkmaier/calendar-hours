# Widgets

The widgets show the same marks as the app: the line of the week, the bars and their notches. Nothing in
them can be opened. A tap leads to the app.

The background is `card`, given with `.containerBackground(for: .widget)`. Texts have fixed sizes, so all
of them are complete at every size of text that the user has set. Lines and bars lie on whole pixels, at a
`displayScale` of 2 as well as of 3. Blocks are filled or outlined, so they keep their meaning when the
system tints a widget. Where the system takes the background and the hues away, as behind the windows of a
Mac, they get the [greys for it](mac-window.md#voiceover-widgets-and-accessibility-settings).

The places are those of the sizes named here. In another size the texts keep their distance from the edges
and the lines get longer or shorter. A widget lower than 155 is arranged at a height of 155 and shown
smaller as a whole, because its rows would touch otherwise.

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

## Lock Screen, rectangular, 172 × 76

- "This week": 15 semibold, at 2, foot at 24. On the same foot the hours and the target end at 170, 15:
  "37.5" semibold, " / 36" regular with 0.85 of the strength.
- The line of the week from 1 to 169, middle at 49, 22 high, with the letters of the days: 13 semibold,
  foot 4.7 below the middle. On a filled day the letter is cut out, so that the wallpaper shows through.
  A day narrower than 7 has no letter.
- Notches, rail and scale are those of the small widget.
- The system gives all colours. The rail has 0.55 of the strength.

## Lock Screen, round, 76 × 76

`AccessoryWidgetBackground()`, and on it in the middle:

- hours: 20 semibold, tracking −0.4, foot at 34;
- a line 42 wide at 43: the rail with 0.6 of the strength, a bar of 3, notches of 2 at the target, 3
  beside the middle. The scale is that of the line of the week;
- "/ 36": 13 with 0.85 of the strength, foot at 62.

## Lock Screen, one line

"This week 37.5 / 36" as plain text of the system, which arranges it itself. So it gets the text without a
box of the app around it.

## This month, small and round

A widget of its own for the present month, in the same two sizes. It shows the days on site, or the hours for
somebody who does not use days on site. `WidgetPage` has the forms `month` and `roundMonth` for it, and
`WidgetPage.glance` has all that a small and a round widget show, of the week as well as of the month.

- **Small, days on site:** "October" 15 semibold with " on site" regular in `soft`; the attendance rate, which
  looks like the hours; a bar from 16 to 154 with its middle at 128, 7 high in `site` on a rail in `home`,
  with notches at the goal, 2.5 long, from 2 outside the bar; the remaining days, 13 in `soft`, foot at 154:
  "1 more day".
- **Small, hours:** "October"; the hours with "h" behind them, because the target of a month is too long for
  this place; a bar from 16 to 154 with its middle at 128, which looks like that of October in the medium
  widget but has no mark of today; "Target 151.2", 13 in `soft`, foot at 154.
- **Round, days on site:** "59%", the line with the notches at the goal, and "on site".
- **Round, hours:** whole hours, "153", and below 10 hours a decimal place, "9.5"; the line with the notches
  at the target, at 0.94, and "Oct".
- **Old figures:** the age takes the place of the last line, "1 more day" or "Target 151.2".
- **A vacation or holiday calendar missing:** the small widget shows the hours with "h" instead of the
  attendance rate, without " on site" and without a bar, and the cause below them. The round one has room only
  for the cause, and without days on site for the hours.
- **A commute calendar missing:** the small widget shows the hours, and as the target is certain, it stands
  behind them in place of the "h": "152.8 / 151.2". The target keeps its size, and the hours get smaller so that
  both fit between 14 and 154, to 0.6 at least. The bar stays, and the cause stands at the foot. The round one
  has only the cause.

## When something is missing

| State | Small | Medium | Lock Screen |
| --- | --- | --- | --- |
| vacation or holiday calendar missing | "37.5 h", days without target; "Calendar missing" at 16, foot at 158, 13 `soft` | hours with "h" and without bars; in the right column "Calendar" and "missing", 13 `soft`, in two lines that end at 348, feet at 32 and 49. [Without days on site](without-on-site.md#widgets) a line at the foot | hours without target |
| commute calendar missing | "37.5 / 36", rail and notches stay, a day without a known commute is an outline; "Calendar missing" as above | hours, targets, bars and marks of today stay; the right column as above | everything stays, a day without a known commute is an outline |
| work calendar missing or not chosen, no access | only the cause, in as many lines as it needs | the same over the whole width | the cause in place of the line |
| nothing planned | "0" in `soft`, empty rail with its notches | the same, days on site "–" | the same |
| days off alone | "Off" in `soft`; for a week no line, for the month an empty rail | the same for each row, the year like the month | the same |

**Only a text.** Without a single figure there is no name either. The text stands in its place: at 16, foot
at 31 in the small and at 32 in the medium widget, 15 in `soft`, its lines 19 apart. An empty rail in `rail`
closes the picture: at 133 from 16 to 154, or at 146 from 16 to 348. So it is the same widget at a glance.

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

Each widget is one element. It speaks the period with its hours and its target, in the medium widget one
sentence for each row with the days on site, then the cause or the age.

The widget of the month speaks one sentence, the same in both sizes: the attendance rate with the days that
the goal still needs, or the hours of the month with their target. This is more than its words show, because
nobody hears the bar and its notches. So it stays the same when the age has taken the place of the last line.
