# Without days on site

Days on site are used as long as at least one calendar has the role commute. For everybody else nothing of them
exists, and the hours have their room. This page names what is different then. Everything else is the same: the
heights at rest, the strip with its scale and its runner, the row and the list of the other calendars, both
buttons, the names and the dates. WITH and WITHOUT stand for the two states. The wide windows of a
[Mac](mac.md#states) have numbers of their own.

```text
This week  12 – 18 Oct

37.5 / 36 ⌄
[  M   ][  T  ][   W  ][  T  ][ F ]╵
──────────────────────────────────────────────────
October                              152.8 / 151.2
━━━━━━━━━━━━━━━━━━━━|━━━━━━━━━━━━━━━━━━━━━━━━━━
──────────────────────────────────────────────────
2026                               1,427.3 / 1,672
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━|━──────────╵
──────────────────────────────────────────────────
This week  Training 6.3  Study 3                +2
══════════════════════════════════════════════════
the strip, all blocks full
( i )            ( Today > )                 ( = )
```

`Pose.onSite` is 1 WITH and 0 WITHOUT. `Heights`, `Columns`, `Room.frames`, `StripPicture` and `WeekPicture`
follow it, so a view that takes its places from them is right in both states and on the way. `HomeFigures`
says what is written: WITHOUT it has no `OnSiteFigures`.

## Above the strip

The days on site lie beyond the right edge of the screen, together with the upright hairline.

| `W` | `Columns.hours` | `Columns.line` | target of a month, a year and a full week |
| --- | --- | --- | --- |
| 375 | 259 WITH, 355 WITHOUT | 270, 376 | 244.7, 334.9 |
| 402 | 286, 382 | 297, 403 | 270, 360.3 |
| 440 | 306, 420 | 320, 441 | 288.8, 396 |

- The figures and bars of month and year end at `hours`, which is `right` now.
- **Figure of the week.** `figureSize` is a tenth larger at rest and grows from its foot. On a short screen it
  grows less, so that it stays below the headline. The target always has its full size.
- **Line of the week.** It has a scale of its own. The target of a week without a day off stands above those of
  the month and of the year, at 0.94 of the width from `left` to `hours`. In a week with a day off it stands
  further left by this day, and the dot stands where its hours would be. A week with more hours than this
  width holds fills all of it but for 14 for each day off, so that no dot lies under a day. Without a weekly
  target the line has the scale of the strip.
- **Opened week.** The difference ends 20 before `line` or at `right`, whichever is further left. No way to
  work is drawn, because nothing is a commute, and a day without an event says "No work".
- **Opened hours.** Those of a week, a month or a year have no time with the commute and no line for it, so what
  stands below them lies 16 × `text` higher, and the strip is higher by as much. In the opened week the frame
  ends 13 below the foot of the figure, the box for a finger 15, the times of the day stand at 29, and the
  first day begins at 42. WITH, these are 29, 31, 45 and 58. No day of the week is lower WITH than WITHOUT, and
  `Room.fits` says the same.

## Days

Every day with hours is a full block in `site`, or in `siteAway` beside the glass, with its texts in
`siteText` and `awayText`. There is no outline anywhere, so `home` and `homeAway` are not used. For the
widgets `WeekLine.Block.isFilled` says so.

- In a column of the strip the days stand in their order, Monday on top. In a year a week is one bar.
- A day off is a dot in the line of the week and in the opened week, and a lower target in the strip.
- In a year the weeks do not get darker as they frame the period that is open. Among full bars alone this
  would hide the week that is read. In a month they do.

## What can be open

| Open when no calendar has commutes any more | Open afterwards |
| --- | --- |
| days on site of the week | nothing |
| days on site of a month or a year | the hours of the same month or year |
| the question about the goal | the settings without a question |
| anything else | the same |

- `Screen` does this. When days on site come back, nothing opens by itself.
- The sheet of a day stays, and so do the titles of a calendar or of work. From the sheet the ways to work go,
  because they stand in another calendar now, and a day without an event says "No work".
- The boxes for a finger on the hours and the frame around them go from 8 to `W` − 8.
- `RulesPage` has four lines: work, days off, the line above a week and the mark of today, see
  [Causes, notices and rules](states.md#how-it-counts).

## Settings

- The sentence stays in its place: "Days on site are" and the framed word "not counted". Nothing is missing
  and nobody has to answer, so the word is quiet (`SettingsSentence.Word.isQuiet`): 22 regular in `soft`,
  with the frame of every other word. While its question is open it looks like every open word.
- Its question is the one of every role, `CalendarsPage`. Above the calendars stands what a choice does, only when
  none is ticked as the question opens, see [Settings](settings.md). `CalendarsPage.explanation` goes with the
  first tick, but the view keeps the text until the question closes. Where the last tick goes while the question
  is open, the text waits for the next time. So no row moves below the finger.
- The sentence of the goal is not there. `Room.settings` still has room for eight sentences, so the strip
  does not move when it goes. Only the one about the [other calendars](settings.md#other-calendars) moves up.

## Widgets

All blocks are full, and nothing is kept free. The small widget keeps all its places and the scale of the line.
The rectangle on the Lock Screen has two lines instead of three, and the round widgets with several periods show
the hours. In the medium widget, 364 × 170:

| Element | WITH | WITHOUT | a calendar of days off is missing |
| --- | --- | --- | --- |
| end of the hours and of the lines | 238 and 242 | 348 | 348 |
| week: foot of the text, middle of the line | 32, 48 | 30, 50 | 30, 50, without a target |
| days in the line | 10 high | 18 high with letters, 13 semibold, foot 4.6 below the middle | the same |
| month: foot, line | 84, 97 | 91, 104 | 91, none |
| year: foot, line | 133, 146 | 137, 150 | 125, none |
| level hairlines | 63.5, 112.5 | 70, 116 | 70, 104, 138 |
| upright hairline | 253 | none | none |
| cause | right column | – | 16, foot at 157, 13 in `soft` |

Only here three targets stand one below the other, so in a full week that of `WeekLine` is at 0.94 as well. A
week with more hours than this width holds fills all of it. Without a weekly target it has the scale of the
other widgets, at least 44 hours.

The cause has a line of its own here, so it tells the role of the calendar: `WidgetPage.note.text`, "Vacation
calendar missing". Its longest words fit into the 332 of this line.

The [large widget](widgets.md#large-378--394) has neither the rate on its glass nor the column beside the month
and the year, so the hours of both have the whole width.

The widget of [seven weeks](widgets.md#seven-weeks-378--394) has columns and bars of one tone and no rate anywhere.

The [widget of the month](widgets.md#this-month-small) shows the hours, with the target at 0.94 as in
the medium one.

## From one to the other

It begins with the reading that brings the first commute calendar or no longer has one, wherever that was
changed. `Pose.onSite` takes 0.48 s without bounce, so the hours never go over the margin. Nothing is
announced by VoiceOver. A focus on days on site goes to the hours of the same period, in the picture and for the
keys on a Mac. In the list for large text these stand right above, and the system finds the next place itself.

| What | How |
| --- | --- |
| days on site, their bar and the hairline | go out to the right as one piece, between `Columns.share` and `Columns.shareEnd`. They do not fade |
| hours, bars, notches, marks of now | follow to the right and get longer |
| figure of the week | grows from its foot |
| days in the line and in the opened week | the outline stays, and the day fills up inside it |
| reasons for days off | go and come with their dots. Where other words have room afterwards, the last ones fade out before these fade in |
| ways to work | go with their calendar in the first moment. On the way back their lines fade in where they stand |
| time with the commute | fades where it stands, with `Springs.sign`. Its line closes and opens with `Pose.onSite`, so the rows, the days and the strip go up or down by it |
| columns of the strip | the new column fades in over the last one, which goes in the second half of the way. A grid that was open closes as ever, and its days fill up |
| [line at the target](strip.md#three-lengths-of-time) of a week | each of its columns hides it as far as it is seen itself |
| frame of a rate | goes out with it and fades; the hours of the same month or year get one of their own |

- **Days in the strip.** Days on site stand at the foot of a column, so most of the days have another place
  afterwards. The first frame still shows every day where and as it was. In a column none of them travels
  there, because it would have to pass another one: both columns stand where they are, and only what is seen
  of them changes. From an open grid each day goes from its row straight to its own place and fills up on the
  way. Nothing lies between them there, so each is drawn once.
- **What is no longer known.** The figures of a new reading have no days on site any more. A view keeps the
  last `OnSiteFigures` as long as `Pose.onSite` is above 0 and shows them unchanged. `StripPicture` does this
  for the rates of the months. On the way back the new figures come in at once, and none of them counts up.
- **Hours.** They do not change, because a commute never was work. Its calendar is one of the other calendars
  from the first moment, with its hours in their line and in their list, and leaves them again as soon as it has
  the role. If its events are open then, they close.
- **The word in the settings.** The old words fade where they stand in 0…0.11 s. The frame goes to its new
  place and width in 0.10…0.48 s with the curve (0.25, 1, 0.35, 1). The new words come where they will stand
  in 0.24…0.44 s. The sentence is laid out once, for its end, so that it never breaks on the way.
- **The sentence of the goal** closes in 0.48 s with the same curve and fades in 0…0.15 s. When it comes back
  it opens as long and fades in 0.15…0.40 s.
- **Reduce Motion.** The whole picture fades over in 0.22 s, with the sentences and the open question. Only
  the sentence of the goal goes and comes at once, because the last sentence takes and leaves its line then.

At the start the settings on the device say which of the two it is, before anything has been read. This also
holds for a widget. So nothing of days on site comes and goes there.
