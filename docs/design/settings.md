# Settings

The settings are a text of eight sentences. The words that can be changed are framed. The figures stay in
sight below them as three plain lines above the year, so every change is seen at once. On a Mac the same
sentences are [a window of their own](mac-window.md#settings-and-first-run) beside the figures.

```text
Work is in [ Office ]
Days off are in [ Vacation ]
plus [ 9 days ] from [ Holidays ]
and days called [ Sick ]
Commutes are in [ Commute ]
[ 36 h ] a week since July
Goal on site is [ 60% ] a month
[ 6 of 9 ] other calendars shown
Privacy policy   Delete all settings

This week                37.5 / 36            60%
October              152.8 / 151.2            59%
2026               1,427.3 / 1,672            63%
══════════════════════════════════════════════════
the strip with a whole year
```

## Opening and closing

`Pose.settings` leads the way. The figures sink like a curtain and uncover the text behind them.

- The figure of the week gets small below its name, then it rises into the line of the name. `Heights`
  does this. Hours and target end at `Columns.hours` now, the days on site at `right`.
- The three lines are 17: names, hours and days on site semibold in `ink`, targets in `soft`. Hours and
  days on site of the week stay medium as they are at rest, so no weight changes on the way. A hairline in
  `line` lies above each line; that of the week comes in 0.5…1.
- Dates, chevrons and the difference go in 0…0.12, the line of the week in 0…0.14, all bars and the
  upright hairlines in 0…0.3, "On site" in 0…0.4.
- The text stands where it is and does not move. Its opacity goes from 0 to 1 in 0.05…0.5, and it is cut
  off 18 above `Heights.headline`, so it is uncovered from the top.
- "Done" closes the settings: the text fades in 0.12 s where it stands, then the figures rise. What was
  open before is open again, and the strip goes to the present week.

## Text

`Room.sentences` is the area, from the safe area down to the first of the three lines. It scrolls. Where it
goes on, it fades out: 18 high at the top, 22 at the foot. The upper fade never reaches into the word that
is open.

- Sentence: 22 in `soft`, tracking −0.012 of the size. A line is `Room.sentenceLine` high, 37…52 as the
  space allows.
- Word: 22 semibold in `ink`, with a hairline in `edge`, corners 8, 9 free at both sides, 3 above and 4
  below. Its box is 7 higher at top and foot and 3 wider at both sides.
- The open word is filled in `site` with its text in `siteText`, over 0.2 s. The words of all other
  sentences lose their frame and get `soft` meanwhile. A second word in the same sentence stays as it is.
- A word whose calendar is missing has a frame of `Design.Line.plain` in `home`, and its text is `soft`.
- Two titles are "Sick or Ill", three are "Sick or 2 more". Two calendars are "Office and Projects",
  three are "Office and 2 more". They stand in the order of the calendar app: calendars as the device lists
  them, titles by their first event in this year. Without a calendar on the device or an event they come
  last.

| Case | Word | What follows |
| --- | --- | --- |
| no calendar for vacation | "no calendar" | |
| no calendar for holidays | "plus holidays from" and "no calendar" | |
| no title for sick days | "nothing" | |
| holidays are there, but none of them is off | "which days?" | " from" and the calendar, as always |
| a single day, or none on a weekday this year | "1 day", "0 days" | the same |
| the holidays are not known, because their calendar is missing or nothing has been read yet | "days" | the same |
| the present target is the earliest one | "36 h" | " a week", and no "since July" |
| no target at all | "No weekly target" | nothing |
| no commute calendar | "Days on site are" and "not counted" | nothing, and there is no sentence for the goal |
| no goal | "off" | nothing: " a month" goes |

"since July" names the month in which these hours began: a target that only repeats the one before it changes
nothing. A month of another year has its year: "since July 2025".

"not counted" is a word like all others, but regular and `soft`: it says that something is not used, and
nothing has to be done about it. How it comes and goes stands in
[Without days on site](without-on-site.md#from-one-to-the-other).

## Questions

A tap on a word opens its question below the sentence, and the sentences below it move down. It unfolds in
0.38 s, fast at first, while the choices fade in over 0.25 s. The text scrolls in 0.42 s so that the
choices are in view with their sentence. If they go on below, the edge cuts a row in its middle, so it is
seen that there is more. This counts rows of one line, so below a longer name the edge can still meet the
end of a row. The same word again closes it, and so does a tap beside the choices. One question is open at a
time. 4 stay free above the choices and 14 below.

**Choice.** A row at least 44 high with a hairline in `line` between two rows, 17 in `ink`.

- At the left, 11 before the name, a calendar has a dot of 8.8 in its own colour, with `rim` inside its edge.
  As long as the colour has not been read, its place stays empty.
- At the right stands what speaks for the choice, 15 in `soft`, and behind it a tick: 20 wide, a line of
  1.8 with round ends in `ink`. It is drawn in 0.28 s. The room for it is there on every row.
- A touched row is filled with `press`.

| Word | Choices, any number of them | What speaks for them |
| --- | --- | --- |
| Office | calendars, those with the most hours first | an average week as seven bars, and its hours: "37.5 h" |
| Vacation, Holidays | calendars, those with the most full days first, then "None" | "24 full days" |
| Sick | titles of full days in the work calendar | "3 weekdays", or for a single day its date: "Fri 25 Dec" |
| Commute | calendars, those with the most hours first, then "None" | the same as for work: "6.3 h" |
| 6 of 9 | [other calendars](#other-calendars), those with the most hours in this year first | an average week as seven bars, and the hours of this year: "373.8 h" |

- What speaks for a choice has one line and is never cut or wrapped. It leaves out what goes without saying:
  only VoiceOver speaks "a week" and "this year". A name that is too long for the rest goes on in further
  lines, each 20 below the one before, and the row grows by them.
- A calendar with another role is not offered, because it would lose that one. The role is taken away in its
  own question first.
- "None" takes the role from all calendars and is ticked as long as none has it. It begins at the left edge,
  because it has no dot. Work has no such choice, because without it there are no figures.
- What speaks against a choice stands in the same place. A ticked title without an event says "none this
  year", and one with days only at weekends "no weekday". A calendar without anything to say has nothing there.
- Of two calendars with the same name each says its account in the same place, as the device has it:
  "iCloud". This line is never wrapped; an account that is too long for it ends with "…".
- **A calendar that is missing** stands first and keeps its tick, so that it can be taken away. In place of
  the dot it has a ring of 8.8 in `home`, `Design.Line.plain` wide and without `rim`. So a ring always means a
  missing calendar, never a colour that has not been read. "missing" is what speaks about it.
  A tap on another calendar gives it the role in place of the missing one, which has often only got another
  name. A missing one whose account is not on this device keeps its tick, because another device can hold it.
- **Nothing to choose from.** One row in place of the choices says why, 44 high, 15 in `soft`: "This device
  has no calendars.", "All calendars are in use.", "Choose your work calendar first.", "Choose your holiday
  calendar first." or "No all-day events yet".
- **Titles of a missing calendar.** Those that are ticked stand there still. The same row above them says which
  calendar is missing, and nothing speaks for any title, because that calendar could say more.
- **The first commute calendar.** When none has the role as the question opens, `CalendarsPage.explanation`
  stands above the choices, 15 in `soft`: "Commutes in a calendar of their own don't count as work, and a day
  with one is on site." Its lines are 19 apart, 8 above the first and 10 below the last one. It stays until the
  question closes, also after the first tick, so that no calendar moves below the finger. When every calendar
  has another role, it stands above "All calendars are in use."

The bars of an average week show a calendar by its shape. They stand 20 high and 61 wide: each 7 wide with 2
between them, 2.2 high for an hour, at least 4 and never higher than the 20, corners 1.6. `CalendarChoice.week`
has the parts of this height. A day without hours is a dot with a radius of 1, and a calendar without any has
no bars at all. The bars are in `rail`, those of a chosen calendar in `site`.

**Holidays.** The word "9 days" opens two columns with 18 between them. A cell is 48 high: a box of 22
with corners of 6, then 9 behind it the title, 15 in `ink`, and the date with its weekday below it, 13 in
`soft`: "Thu 1 Jan". A hairline in `line` lies above every cell but the first two. The holidays stand in
the order of their dates. Those that take no weekday off this year stand there too, because the choice holds
for every year. In place of the date they say why they do not count: "no weekday", or "none this year" at the
end of the list. A holiday on several weekdays says their number there: "2 weekdays". An empty box has an
outline of `Design.Line.plain` in `home`, and its title is `soft`. A ticked one is filled in `site` with a tick
of 2.3 in `siteText`. The last cell says "Tick all" or "Clear all", 15 semibold.

**Weekly target.** The word "36 h" opens the history: a row for each target, 48 high, 17.

- At the left the month from which it applies, between two chevrons: "‹ Jul 2026 ›". The chevrons go no
  further than the months of the changes before and after it. Those of the first change go back into any year.
- At the right "− 36 h +", the figure semibold and 56 wide, and a cross of 14 in `soft` that takes the
  target away.
- The earliest target says "At first" at the left edge, in place of its month, and has no chevrons. It has
  always applied, also in the years before. As long as it is the only one, it has a cross, and without it
  there is "No weekly target" again. Once there is a change, the cross goes. Where it was, 44 wide, nothing
  stands, so the hours of all rows stand below each other.
- Where one row is too wide for the screen, the hours of all rows go below their months, and each cross stays
  beside its month.
- A tap on "−" or "+" is 0.1 h, from 0 to 168 h.
- Buttons are 44 × 44 with an icon of 18, a line of 1.6. One that can do nothing has 0.25 of its strength.
- "−" and "+" that are held for 0.4 s run on, a step every 0.09 s. After ten steps they go from one whole
  hour to the next, so 4 hours take less than 2 s. The setting changes once, when the finger leaves.
- The last row says "Add a change", 17 semibold. A new target begins with next month, or with the month after the
  last target when that lies ahead, and has the same hours. After a target has been taken away, this row says
  "Undo" for 5 s. Without any target it is the only row and says "Set a weekly target": 40 h.

**Goal.** One row: "Days on site", then "− 60% +" and the switch of the system with `.tint` in
`switchOn`; the system colours it when it is off. A tap on "−" or "+" is 1%, from 1 to 100%, and held
they go from one 5% to the next after ten steps. Switched off, there is no figure, no notch and no
remaining day. The figure comes back as it was, and after a new start of the app with 60%.

## Other calendars

The last sentence says how many of the [other calendars](calendars.md) are shown, and a tick in its question
means shown. It is the only sentence that changes no figure of the work, so it stands below all others.

| Case | Word |
| --- | --- |
| all are shown | "All" |
| some are left out | "6 of 9", the ticks and the rows of the question |
| all are left out | "No", regular and `soft` as "not counted" |
| nobody knows the calendars yet, but some are left out | "Some" |

- The sentence is there while two calendars can be chosen or one is left out, because a single one leaves
  nothing to choose. It stays as long as its own question is open, so it never goes from below a finger. While
  nobody knows the calendars it is there only when some are left out. It comes and goes as that of the goal.
- **What can be chosen:** each calendar without a role that has an event with a time in the last, this or the
  next year, and each one that is left out. It is three years because in January this year is empty. A calendar
  with only full days never shows hours, so it is not offered.
- The calendar with the most hours in this year stands first, those with none come last, and otherwise the
  alphabet decides. A tick changes nothing about the order, so a second tap brings a calendar back. Only one
  without an event in these three years goes with the tap that shows it, because then it is not offered.
- The hours are those that the opened year shows. A calendar without any says "none this year" and has no bars.
  The bars end at the same place, before the widest text among the rows that have bars.
- **A row that is left out stands back:** its name is `soft` and its bars are `rail`. Its dot keeps its colour.
  In the question for a role a name without a tick stays `ink`, because that calendar is only not work.
- Two calendars with the same name in the same account are one for the settings. A tap on one changes both, and
  both count.
- When nothing can be chosen any more, the question closes and the settings stay open.

## The last line

"Privacy policy" and "Delete all settings" stand below everything else, also at the first start and in the
list for large text. The line scrolls with the sentences and moves down with them when a question opens. An
open question does not dim it.

- It is 40 high, its words 15 semibold in `soft`. They have no frame, because a frame means a value that can be
  changed. The first word begins at `left`, 24 lie between both. The box of each is as high as the line and 8
  wider at both sides. If both do not fit side by side, they stand below each other.
- With text of the default size, 40 stay free for it below eight sentences on every screen that has the
  picture. With larger text it can go up to 15 below the edge where the picture only just has room, such as at
  375 × 667 with a text of 1.11 to 1.14. The text then scrolls to it.
- "Privacy policy" opens the page in the browser. The app itself connects to nothing.
- "Delete all settings" is always there: a device that has just got the app does not know yet what iCloud holds.
  A tap changes nothing, it only shows an alert of the system.

| Alert | Words |
| --- | --- |
| title | "Delete all settings?" |
| text | "This applies to all your devices and can't be undone. Your calendars stay as they are." |
| buttons | "Cancel", and "Delete" as the one that destroys, so Return does not press it |

- "Delete" closes the settings as "Start" does, and the screen asks for the work calendar. Nothing says that it
  has worked, and there is no way back. The settings then open as at the [first run](#first-run), with what the
  calendars hold. Answers that were given during a first run are forgotten too.
- A deletion that arrives from another device closes the settings together with their question. Otherwise
  "Start" would stand in the place of "Done". During a first run nothing closes, and the answers stay, because
  they are not set yet.

## What a change does

- A setting that belongs to a week, such as a holiday or a target, shows itself on the strip. The strip
  goes in about 0.5 s to the first week that it changes, close enough to see its days. On the last 1.5
  weeks the first of the three lines takes the name of this week. When it arrives, its figures turn once
  and its target moves. The strip stays there for 1.05 s, then it goes back to the present week and the
  year in 0.7 s.
- The first week that it changes is the one with the first working day that has another target afterwards,
  or counts otherwise for the days on site. A day that is off anyway does not count, so nobody is led to a
  week in which nothing happens. The week has the month and the year of its Thursday.
- When another year is on show, the strip sets out from there and comes home to the present one.
- Every other setting changes the whole year in place: the lines of the targets glide, bars grow and shrink,
  figures roll. While the strip is on its way to a week or stays there, it goes home at once for this.
- A hand on the strip goes first: the figures are right at once and the strip stays until the hand has
  left, and 1.05 s longer. While a hand holds it, a change is only seen in place.
- A second change on the way sends the strip on to its own week. Both are seen when it arrives there.
- The first week is looked for from January of the present year to the end of the next one. A change that
  counts for none of these weeks is seen in place.
- With a text so large that the screen is a list there is no strip, and each change is seen in place.
- The control has the new value at once, before the strip has arrived.
- With Reduce Motion the strip stays where it is.

On this journey the figures do not follow the week under the cursor. It is one of the exceptions in
[Architecture](../architecture.md#rules-that-keep-the-figures-true), like the start.

## First run

The first start opens the same text, filled with what the app has found.

- Above the first sentence: "Found in your calendars. Please check.", 17 in `soft`, 34 high.
- What has been found is already ticked, and its name stands in the sentence. Later on nothing is suggested:
  whoever takes the last role away has decided. So a calendar stays without a tick, and the first run does not
  come back. The settings do not open on their own again, and the screen asks for the work calendar. Only after
  all settings have been deleted the first run comes back, and they open on their own at the next start.
- The sentences come one after another: each from 10 below in 0.5 s, the first after 0.25 s and the next
  ones 0.09 s apart, the last line like one more. The columns of the year grow from the line in 0.57 s
  meanwhile.
- "Start" stands in place of "Done". Nothing is set before it is pressed. With a calendar for work, and as
  long as holidays are there and none of them is off, it first opens "which days?" and sets nothing. While
  this question is open it sets everything, ticked or not.
- Without a commute calendar "Days on site are" "not counted" stands there, the sentence of the goal is missing
  and the three lines have only hours.
- All other calendars are shown, and there is no sentence about them before "Start" has been pressed.
- Where nothing has been found, the line above says "Choose your calendars.", and the words are "no
  calendar", "nothing" and "No weekly target". A word that does not fit behind its text begins the
  next line; it never breaks. The three lines have "–" in `soft`, without anything below those of the month
  and the year, and the strip has only its scale. "Start" is there all the same. Without a work calendar the
  screen then asks for it, see [Causes, notices and rules](states.md).
