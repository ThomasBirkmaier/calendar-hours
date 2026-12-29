# Settings on a Mac

The settings stand in the window, behind the figures. A gear in the toolbar lets these sink like a curtain,
and the [sentences of the iPhone](settings.md) stand where they were, right beside the numbers that they
explain. What stands where in the window without them is in [Mac](mac.md), with the words "column", "page",
"sheet", WITH and WITHOUT.

```text
Mon 12   ──[ Project ][ Focus ]──      8 │ Work is in [ Office ]
Tue 13   ──[ Project ][ Focus ]──    7.5 │ Days off are in [ Vacation ]
Wed 14   ─[ Focus  ][ Project  ]─    8.5 │ plus [ 9 days ] from [ Holidays ]
Thu 15   ─[ Focus ] [Project]─      6.75 │ …
Fri 16    [ Focus ] [   ] Project   6.25 │ October        152.8 / 151.2     59%
                                         │ 2026         1,427.3 / 1,672     63%
═════════════════════════════════════════╪══════════════════════════════════
the strip with a whole year
```

## Opening and closing

- The gear stands left of the i, and both share one glass. Its tooltip is "Calendars and rules". It turns by
  −135° in a spring of 0.51, which are three of its teeth, so in the end it looks as before. As long as the
  settings are open, it stands on a round ground of 30 that darkens the glass by 0.11. ⌘, does the same.
- `Pose.settings` leads the way, as on the iPhone. `Room.settingsWay(_:)` says how far each part has given
  way, `Room.settingsSpace(_:)` where the text stands and how far it is uncovered.
- The strip frames the whole year meanwhile, and the week that was read stays read. "Today" stays in the
  toolbar while it is another one.
- The text stands still and comes in 0.02…0.14 of the way, because the figures cover it until they have passed.
  When they come back, they cover it again: it goes in 0.12 s, but in page and sheet only after 0.3 s.
- In a column the week needs a name in its line, as only the title bar has one before. It comes in 0.6…1.
- What was open before is open again afterwards, and the strip frames it again.
- Escape closes the open question first and then the settings. There is no "Done". ⌘1, ⌘2 and ⌘3 close them
  and frame a week, a month or a year.

| | Column | Page | Sheet |
| --- | --- | --- | --- |
| What gives way | week, month and year sink to three lines, as on the iPhone | the days of the week are pressed together above month and year, which go down with the strip | month and year sink on the strip as low rows |
| What stays | nothing else | the figures of week, month and year | the week with its days |
| The text | one column, as wide as the figures | two columns of 4 sentences above month and year, 16 below the line of the week | 8 sentences on the leaf of the month, 4 below the toolbar |
| The strip | gives way as on the iPhone | gives way as far as the text needs, down to 110 | the same |

- **Page.** The times above the days go in 0…0.12 of the way, the texts in the days in 0…0.25. The days
  become lines and go in 0.8…1. The hairline at the edge of the text comes in 0…0.1 and gives way in 0.9…1
  to the ones above month and year.
- **Sheet.** The other calendars go in 0…0.13, before the year sinks through their place. The rows are 32…44
  high by the height of the window, and up to 8 more from 892 to 1148. Their text is 17, the middle of
  the bars 6 above the foot of the row, the foot of the text 11…15 above that.
- **A line of the text** is 33…50 high, as the space allows. A longer text scrolls in its column,
  without a scroll bar, also with a mouse.
- With Reduce Motion everything fades instead.

## Text and questions

A pointer needs less than a finger, so sentences and questions are smaller than on the iPhone.
`SettingsSizes.pointer` holds the numbers:

| Part | Mac | iPhone |
| --- | --- | --- |
| a sentence; the first line | 20; 32 high | 22; 34 high |
| a choice, what speaks for it | 34 high, 15; 13 | 44 high, 17; 15 |
| a holiday, its date | 40 high, 14; 12 | 48 high, 15; 13 |
| its box | 18, corners 5 | 22, corners 6 |
| a target | 38 high, 15 | 48 high, 17 |
| "−", "+" and "×" | 30, with a sign of 15, that of "×" 11 | 44 |
| switch | that of the system | that of the system |
| last line | 36 high, 13 | 40 high, 15 |

- A question opens below its sentence. A click beside it closes it.
- **A figure opens its question.** The hours ask for the calendars of work, the rate of the month and its
  remaining days for the goal, the rates of week and year for the calendars of the commute. A second click
  closes the question. The day of an event is read as always.
- "Undo" of the menu brings back a removed weekly target as long as the settings offer it.

## Light

While a sentence is read, only that stays lit in the window which it is about, and everything else steps
back. So the picture explains the words. `SettingsLight` leads it, and `Light` says how much is left of each
part.

| Sentence | What stays lit |
| --- | --- |
| Work | hours, names, blocks, times and dates |
| Days off, holidays, sick days | their reasons, times and dates |
| Commutes | the ways to work, days on site and all rates |
| a week | the targets with their lines, times and dates |
| Goal on site | the goal with its marks, the rate of the month and its remaining days |
| other calendars | everything, because nothing of them is seen beside the settings |

- A sentence is read while the pointer rests on it for 0.11 s, or while its word has the focus by the keys. The
  pointer on a figure reads the sentence that a click on it opens, which gets the ground of `press`. The light
  goes 0.24 s after the pointer has left, so it does not flicker from one sentence to the next.
- 0.42 is left of everything else. While the question of a sentence is open, this sentence goes first, and only
  0.27 is left, but for names, times and dates: without them nobody would know which days the others are. The
  light changes in 0.45 s. With Increase Contrast only 0.4 of what steps back does so.
- Hairlines, the red mark, the glass and the frame of the strip never step back.
- While a sentence about days off is read, dots above the weeks of the year show where they are: one for each
  day, as wide as 0.13 of a week and 2…3.5.
- After an answer everything is lit for 1.6 s, so that its effect is seen.

## Cause and effect

The strip goes from the year to the first week that a change changes, and back:

- The change is written at once. For a week that a holiday or a target changes, the strip closes to weeks and
  goes there in about 0.5 s. Title and figures turn when it is 1.5 weeks away, the new sums come at 0.12.
- It stays 1.05 s and goes back, a little slower, to the week that was read and to the year.
- A hand on the strip goes first: all sums are right at once, and the strip stays with the hand.
- While days on site or a calendar are open, and with Reduce Motion, it does not travel. The sums change in a
  fade. All other questions change the sums in place.

## First run

- At the first run the settings open by themselves, with the line about what has been found above the
  sentences. "Start" stands in the toolbar in the place of the gear, as a filled button of the system. It
  works as [on the iPhone](settings.md#first-run).
- After "Delete all settings" the sentences stand until the alert has gone, and then the settings close.
