# Causes, notices and rules

## A calendar is missing

Figures that are certain stay. Whatever depends on the missing calendar goes, and its cause stands in the
place of the reasons for days off, so nothing below moves. In a wide window on a Mac it stands in another
place, see [Mac](mac.md#states).

```text
This week  12 – 18 Oct
37.5 h ⌄
[ M ][ T ][ W ][ T ][ F ]
Vacation calendar missing               [ Choose ]
──────────────────────────────────────────────────
October                  152.8 h

──────────────────────────────────────────────────
2026                   1,427.3 h
```

| Element | With a missing vacation or holiday calendar | With a missing work calendar |
| --- | --- | --- |
| hours of the week | "37.5" and "h" in place of the target | "–", 0.66 of the size, `soft` |
| line of the week | days without rail, notches and days off; a day with a commute stays filled, each other one is an outline | empty |
| "On site", days on site, upright hairlines, bars | gone | gone |
| month and year | name and "152.8 h", alone in the middle of their row, their foot 6 below it | name and "–" |
| strip | columns without target and ring, their days filled as in the line of the week; short hairline of the cursor | empty scale |
| grid of days | if it was open, each day with hours or a commute keeps its block, filled or as an outline as above, and its date. There are no dots, because nobody knows which of the other days are off | empty |
| other calendars | as always | as always, but the list is without "Work"; its titles close, and the month or the year stays open |

A commute makes a day one on site even when it is off. So no missing calendar can change that, and only the
rate is withheld. The time with the commute stays as well while a calendar of days off is missing.

**A commute calendar is missing.** It changes neither the hours nor the target, so both stay with
everything that compares them: the difference, bars, rails, notches, "Target today", the target line of the
strip with its ring, and the days off with their dots. What tells of days on site goes as above, and the hours
keep the room that they have beside them. The row of the cause takes the place of the reasons, which each day
of the opened week still says.

- A day is filled where a commute is known, which can be with one of two calendars. Each other one is an outline.
- "42 with commute" is absent, and its line stays empty.
- A day without an event says "No work", because nobody knows of a commute.

Figures and words that are no longer true are cut in the same frame, because someone still reads a figure
that fades. Bars, rails, notches, hairlines, the ring and the frame around the days on site fade with
spring 0.42. What was open stays open, but no frame stands around a place that has become empty. The columns
of a missing work calendar sink into their line, as those of every week that has changed go to their new
height. No figure of a missing calendar rolls down to nothing.

**Row of the cause.** It stands below the line of the week, and `NotePlace` has its places. At the left the
cause, 15 in `soft`, on the foot that the reasons for days off have. At the right a framed word, 15 semibold:
"Choose". It has the form of a word in the settings, its line ends at `right`, and its box is 10 higher and 4
wider at each side. It opens the settings with the question for this calendar.

- The cause has one line that ends 14 before the line around the word. It tells the role of the calendar: "Work
  calendar missing", "Vacation calendar missing", "Holiday calendar missing" or "Commute calendar missing", in
  the plural where one role lacks several, "Vacation calendars missing", and "Calendars missing" where several
  roles lack one. So it is never cut: where larger text just misses its room, it gets at most a tenth smaller.
  The name of the calendar stands behind the tap, where the settings mark it, and VoiceOver speaks it:
  "Vacation calendar missing: Trips".
- The row comes in 0.25 s once the figures rest, and goes in 0.1 s before anything moves.
- It is not there with the week open and in the settings, where the word of the calendar says it. It goes in
  0…0.16 of `opening`. While days on site are open it stays, because nothing else says why the rate is gone.
- The box of the hours covers the whole width, but ends 14 below the line of the week. The rows of month
  and year are one box each. The word lies above all of them.

**No work calendar chosen.** The same as a missing one, with the question in the row: "Which calendar is for
work?" and "Choose".

## Notices

A notice tells of something that changes no figure. It stands at the foot of the screen between the two round
buttons, in the place of "Today", so it takes no room from anything and hides nothing.

```text
══════════════════════════════════════════════════
the strip
              App update needed
( i )    [ Which holidays are off? ]         ( = )
```

| Notice | Text |
| --- | --- |
| a setting has not reached the memory of the device | "Last change not saved" |
| a later version of the app has stored a setting that this one cannot read | "App update needed" |
| there are holidays, but none of them is off | "Which holidays are off?", a question that a tap answers |

- `HomeFigures.notices` has them in this order, mostly none and rarely more than one. They stand below one
  another, centred in the box `Room.notices(_:)`: 13 in `soft`, 17 from line to line, or 16 when there are
  three. A question is 6 higher than a line, so its frame does not touch the text above it.
- The question is a framed word: 13 semibold in `ink`, a hairline in `edge`, corners 8, 9 free at both sides
  and 3 above and below. A tap anywhere in its line, 44 high where it stands alone, opens the settings with
  the holidays. No "Choose" stands beside it, because there is nothing else to do with a question.
- A notice belongs to no week. In every other week "Today" has the place, and the notices are back in the
  present one. Both fade in 0.25 s.
- Beside whatever is open they stay. In the settings the box is narrower, because "Done" is wider than the
  icon, and the holidays are not asked for, because their sentence does it.
- Without access to the calendars they have the same place, `Room.noticesWithoutAccess`. No button stands
  beside them there.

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
- The [last line of the settings](settings.md#the-last-line) 12 below the button, in the same column. "Privacy
  policy" is always there, "Delete all settings" only while the access is denied and a setting is stored, so
  that nobody has to give the access again to delete. After the deletion this word is gone, which is the answer.

As long as the person has not answered the question of the system, the same page stands there with
"Continue".

## How it counts

The button "i" opens a panel of glass above it, on every screen with a strip. Nothing below it moves or
gets dark.

- It stands 12 from the left and 10 above the buttons, at most 372 wide and 12 clear of the right edge,
  with corners of 28. Its text keeps 9 from top and foot, 14 from the left and 24 from the right.
- Six rows, each at least 40 high: a sign of 34 × 20, 12 behind it a text, 15 in `ink`, its lines 1.25 of
  the size apart. The one about days off has two lines on a phone, with its sign on their middle. With large
  text more of them wrap. Then at least 11 stay free between two rules, hardly less than at the default size
  between the one about days off and its neighbours.

| Sign | Text |
| --- | --- |
| two blocks, 16 and 12 wide, 10 high, 4 apart, corners 2, `site` | Work counts, breaks don't. |
| a block, 20 × 14, corners 3.5, `site` | On site: a day with a commute. |
| an outline, 17 × 11, corners 2.6, 1 wide, `home` | Home: any other work day. |
| a dot, radius 3.2, `soft` | Vacation, sick days and holidays off: less target, count as on site. |
| two weeks side by side, 12 wide, 4 apart, corners 2, `site`: one 8 high with a level line 4 above it, as wide, `Design.Line.target`, `soft`, and one 16 high without a line | A line above a week: below target. |
| a [bar of hours](home.md#month-and-year), 30 long, with the mark of today in its middle | Where the target stands today. |

[Without days on site](without-on-site.md) there are four rows. Those with a block and an outline are
missing, and the dot says
"Vacation, sick days and holidays off: less target."

- The glass leaves its button, rises and widens in 0.45 s and swings a little at the end. The text comes
  once the glass is behind all of it: after 0.17 s, in 0.2 s, from 10 below. On the way back the text has
  gone after 0.05 s and the glass is a button again after 0.3 s.
- Glass grows and is never scaled together with its text. The panel has a glass of its own behind it,
  `.glassEffect(.regular, in: .rect(cornerRadius: 28))` outside the container of the buttons, because in one
  container it would lie above its own texts. It begins with the place and the form of the button, which
  keeps its own. With the same `glassEffectID` on both, the glass jumps to its new form on a Mac.
- A tap anywhere closes it and does nothing else. `Step.back` closes it as well.
