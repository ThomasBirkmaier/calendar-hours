# Causes and rules

## A calendar is missing

Hours that are certain stay. Whatever depends on the missing calendar goes, and its cause stands in the
place of the reasons for days off, so nothing below moves. In a wide window on a Mac it stands in another
place, see [Mac](mac.md#states).

```text
This week  12 – 18 Oct
37.5 h ⌄
[ M ][ T ][ W ][ T ][ F ]
Vacation calendar missing       [ Choose another ]
──────────────────────────────────────────────────
October                  152.8 h

──────────────────────────────────────────────────
2026                   1,427.3 h
```

| Element | With a missing vacation or holiday calendar | With a missing work calendar |
| --- | --- | --- |
| hours of the week | "37.5" and "h" in place of the target | "–", 0.66 of the size, `soft` |
| line of the week | days without rail, notches and days off | empty |
| "On site", days on site, upright hairlines, bars | gone | gone |
| month and year | name and "152.8 h", 17 lower, because they are alone in their row; 6.5 lower in narrow rows | name and "–" |
| strip | columns without target and ring, short hairline of the cursor | empty scale |
| grid of days | if it was open, each day with hours keeps its block as an outline and its date. There are no dots, because nobody knows which of the other days are off | empty |
| other calendars | as always | as always |

Figures and words that are no longer true are cut in the same frame, because someone still reads a figure
that fades. Bars, rails, notches, hairlines and the ring fade with spring 0.42. No figure of a missing
calendar rolls down to nothing.

**Row of the cause.** It lies between `left` and `right`, 44 high, from 8 below the middle of the line of
the week. At the left the cause, 15 in `soft`. At the right a framed word, 15 semibold: "Choose another".
It has the form of a word in the settings, and its box is 10 higher and 4 wider at each side. It opens the
settings with the question for this calendar.

- The row comes in 0.25 s once the figures rest, and goes in 0.1 s before anything moves.
- It is not there with the week open and in the settings, where the word of the calendar says it. The
  place of the cause itself comes from `WeekPicture`, and it goes in 0…0.16 of `opening`.
- The box of the hours covers the whole width, but ends 14 below the line of the week. The rows of month
  and year are one box each.

**No work calendar chosen.** The same as a missing one, with the question in the row: "Which calendar
holds your work?" and "Choose".

## No access

Without access to the calendars nothing else is on the screen: no strip, no buttons and no figures.

- A column of its own stands in the middle of what is left of the window above its lowest 8 % of `W`, with
  `left` as its edge. It fades in over 0.3 s.
- An empty week: five outlines side by side, 20 high and 50, 42, 50, 38 and 34 wide, 4 apart, corners 5,
  `Design.Line.plain` in `home`.
- It stands 6.5 above a hairline in `line` that crosses the whole window, with a tick of 3 in `edge` every
  8: the empty scale of the strip.
- "No calendar access": 34 semibold in `ink`, tracking −0.025 of the size, its foot 58 below the outlines,
  which is 51.5 below the hairline.
- "Hours are read from your calendars. Nothing is ever changed there.": 17 in `soft`, lines 1.4 of the
  size apart, at most 330 wide. Between the lines of both texts, which are 1.15 and 1.4 of their sizes
  high, lie 8.
- A button 26 below the last line: a capsule 50 high, filled in `site`, 24 free at both sides, "Open
  Settings" in 17 semibold and `siteText`. Pressed, it has 0.85 of its strength. It is not glass.

As long as the person has not answered the question of the system, the same page stands there with
"Continue".

## How it counts

The button "i" opens a panel of glass above it, on every screen with a strip. Nothing below it moves or
gets dark.

- It stands 12 from the left and 10 above the buttons, at most 372 wide and 12 clear of the right edge,
  with corners of 28. Its text keeps 9 from top and foot, 14 from the left and 24 from the right.
- Five rows, each at least 40 high: a sign of 34 × 20, 12 behind it a text, 15 in `ink`, its lines 1.25 of
  the size apart.

| Sign | Text |
| --- | --- |
| two blocks, 16 and 12 wide, 10 high, 4 apart, corners 2, `site` | Work counts, breaks don't. |
| a block, 20 × 14, corners 3.5, `site` | On site: a day with a commute. |
| an outline, 17 × 11, corners 2.6, 1 wide, `home` | Home: any other work day. |
| a dot, radius 3.2, `soft` | Day off: less target, counts as on site. |
| a level line, 30 long, `Design.Line.target`, `ink`, with an upright mark, 12 high, `Design.Line.now`, `now` | Where the target stands today. |

- The glass leaves its button, rises and widens in 0.45 s and swings a little at the end. The text comes
  once the glass is behind all of it: after 0.17 s, in 0.2 s, from 10 below. On the way back the text has
  gone after 0.05 s and the glass is a button again after 0.3 s.
- Glass grows and is never scaled together with its text. The panel has a glass of its own behind it,
  `.glassEffect(.regular, in: .rect(cornerRadius: 28))` in the container of the button, that begins with
  the place and the form of the button, which keeps its own. With the same `glassEffectID` on both, the
  glass jumps to its new form on a Mac.
- A tap anywhere closes it and does nothing else. `Step.back` closes it as well.
