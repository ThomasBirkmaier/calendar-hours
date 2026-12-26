# Design

This document says how the app looks and moves. Together with the package `HoursScreen` it is enough to
build every view. Requirements in `spec/` win where they ask for something else.

| Page | What it shows |
| --- | --- |
| [Home](design/home.md) | week, month, year and other calendars at rest; nothing planned, days off, start |
| [Strip](design/strip.md) | weeks, scale, dates, months, cursor and what a hand does with them |
| [Week open](design/week.md) | the days of the week by time of day |
| [Month, year and days on site](design/periods.md) | the other figures that open |
| [Without days on site](design/without-on-site.md) | what is different for somebody without a commute calendar, and the way between both |
| [Other calendars](design/calendars.md) | the line, the list, one calendar on the strip; the hours of its titles and of those of work, with their events |
| [Settings](design/settings.md) | sentences, their questions, first run |
| [Causes, notices and rules](design/states.md) | a calendar is missing, a change is not saved, no access, how the app counts |
| [Widgets](design/widgets.md) | Home Screen and Lock Screen |
| [Everyone and every window](design/access.md) | large text, VoiceOver, an iPhone with a keyboard or a pointer |
| [Mac](design/mac.md) | what stands where in a narrow, a wide and a very wide window |
| [From one arrangement to the next](design/mac-ways.md) | how one of these windows becomes the other |
| [Window on a Mac](design/mac-window.md) | toolbar, settings, menus, pointer, hand, keys, what only a Mac can judge |

## Idea

The app is a measuring instrument with one screen.

- **No theme colour.** True greys, hairlines and one red that means "now".
- **One thing with a body.** A clear glass runner lies over the strip of weeks, on the week that is read.
- **A figure opens in place.** What it is made of comes out of it, and the rest of the screen makes room.
- **Nothing jumps.** What comes or goes moves or fades with the pose, also when it is turned round.
- **Filled is on site, outlined is at home**, in every size from the block of a day to a line of the year.
  Without days on site every day is filled.
- No cards, no plates, and no shadows but those of glass.

## How to read the numbers

- Lengths are points. A text stands on its foot, which is its baseline. `W` is the width of the window.
- All heights count from the top of the safe area, and `Room` gets the size of the safe area. Only
  `ground` goes on beyond it.
- Numbers of the package are not repeated. `Heights`, `Columns`, `EventGrid`, `StripPicture`, `Runner` and
  `WeekPicture` give them, for the `Pose` of the moment. `Room` has the boxes that stand still, such as
  that of the sentences of the settings or of the sheet of a day. `Design` holds their sources.
- The package has all that the views need, for an iPhone and for a Mac.
  [Not in the views yet](#not-in-the-views-yet) tells what they do not take from it.
- Sizes of text and distances from a foot or from the middle of a line are those of the default text size.
  Above the strip they grow with the factor that `Room` gets as `text`: `.system(size: 15 * text)`. So
  does the height of all that holds a text, such as a day of the week or a row of the settings. Widths,
  distances from left to right, lines, corners, icons and all that belongs to the strip keep their size.
  Only the columns of weekday and date get wider with the text, in the opened week and in `EventGrid` alike,
  because both stand in the first one. What follows them begins further to the right: the times of day and
  the titles on the sheet of a day. `DayPlace`, `EventGrid` and `DaySheet` have it.
- No figure and no name of a period ends with "…". Where the room is too small, the text gets smaller. As the
  widths do not grow with the text, the least size is divided by the factor too: `HomeMeasures.least(_:)`.
  At rest that is 0.7 of the size.
- Two numbers such as 74…86 are for a screen 402 wide and for one 420 wide, and mixed evenly between them.
  A "narrow screen" is less than 410 wide.
- "Goes in 0…0.3 of `opening`" means: its opacity falls evenly to nothing in this part of the way.
- "Spring 0.42" is `.spring(duration: 0.42, bounce: 0)`. A bounce is named only when there is one.
- Words are examples, and what `Wording` has goes first. For all others the words of these pages count
  until `Page` has them.

## Colours

Each colour has these four values. `TonePalette` gives those of a `Tone` to the marks of the strip. All
greys have equal parts of red, green and blue. The contrast is that on `ground`, for light and dark.

| Name | Light | Dark | Light, high contrast | Dark, high contrast | Contrast | Used for |
| --- | --- | --- | --- | --- | --- | --- |
| `ground` | #F8F8F8 | #070707 | #F8F8F8 | #070707 | | the background of everything |
| `ink` | #111111 | #F2F2F2 | #111111 | #F2F2F2 | 17.8, 18.0 | figures, names, bars of hours, target of the week that is read, notches, cursor away from the present week |
| `soft` | #626262 | #989898 | #3A3A3A | #CCCCCC | 5.7, 7.0 | words that stand back, targets in figures, chevrons, days off, targets of all other weeks |
| `line` | #D2D2D2 | #303030 | #8A8A8A | #757575 | | hairline between things |
| `edge` | #A3A3A3 | #626262 | #6A6A6A | #969696 | | hairline of frames, scales and words that can be tapped |
| `site` | #2B2B2B | #DADADA | #111111 | #F2F2F2 | 13.3, 14.4 | a day on site, always filled |
| `siteText` | #FFFFFF | #0B0B0B | #FFFFFF | #0B0B0B | 14 on `site` | text on `site` |
| `home` | #444444 | #B4B4B4 | #111111 | #F2F2F2 | 9.2, 9.7 | a day at home, always an outline and never filled |
| `siteAway` | #8A8A8A | #686868 | #686868 | #8E8E8E | 3.3, 3.6 | a day on site beside the glass |
| `awayText` | #111111 | #F2F2F2 | #FFFFFF | #0B0B0B | 5.5, 5.0 on `siteAway` | text on `siteAway` |
| `homeAway` | #767676 | #8C8C8C | #4A4A4A | #BDBDBD | 4.3, 6.0 | a day at home beside the glass |
| `rail` | #7C7C7C | #7A7A7A | #555555 | #A8A8A8 | 3.9, 4.7 | the thin rest of a bar up to its target |
| `now` | #E0101A | #FF453A | #E0101A | #FF453A | 4.6, 5.9 | now, and nothing else |
| `switchOn` | #2B2B2B | #8C8C8C | #2B2B2B | #8C8C8C | | the switch of the system when it is on |
| `press` | black 5 % | white 8 % | black 5 % | white 8 % | | what a finger touches |
| `rim` | black 35 % | white 35 % | black 60 % | white 50 % | | the edge of a dot in the colour of a calendar |
| `pane` | #FFFFFF | #121212 | #FFFFFF | #121212 | | glass with Reduce Transparency, sheet with the events of a day |
| `card` | #FFFFFF | #181818 | #FFFFFF | #181818 | | background of the widgets |
| `paneBelowGlass` | #FFFFFF | #000000 | – | – | | the sheet below the runner |
| `contour` | black 20 % | white 12 % | – | – | | hairline around the runner |
| `shadow` | black 16 % | black 35 % | – | – | | shadow below the runner |
| `depth` | black 9 % | white 9 % | – | – | | the close shadow of the runner and its rims |

- `paneBelowGlass` is black in the dark because the glass of the system adds about 31 of 255 to it. It is
  seen as #202020. With Reduce Transparency or Increase Contrast there is no glass, so the last four of
  these are not used and the sheet is `pane`. The package knows only the tone `pane`: the view paints it
  in `paneBelowGlass` while there is glass, and in `pane` without it.
- `now` stands for now, never for bad: the cursor on the present week, the mark and the date of today, the
  target up to today, and the present week when the glass is elsewhere. No figure of hours is red. It
  switches and never fades into another colour. The dot of a red calendar in the opened list can be as red as
  `now`. It stands in a column of dots before a name.
- The colours of a person's calendars appear as dots before the name: 8.8 in the settings, 8 in the opened
  list, nowhere else.
- `rim` lies inside the edge of such a dot, over its colour, so that a white calendar is seen in the light and
  a black one in the dark. It is `Design.Line.hair` wide, with high contrast `Design.Line.fine`, which are the
  same where a point has only two pixels. It does not grow with the text.
- With high contrast every mark with a meaning reaches at least 5 on `ground`, except `now`, which stays.
- Differentiate Without Colour needs nothing more. Fill and outline tell the places apart, and now is told
  by its place and its form.

The system draws its own glass. These values serve only where glass has to be drawn by hand, such as in a
picture of the app:

| Name | Light | Dark | Used for |
| --- | --- | --- | --- |
| `glass` | white 62 % | #262626 55 % | body of the buttons, over a blur of 12 |
| `panel` | #FCFCFC 78 % | #1E1E1E 72 % | body of the panel, over a blur of 22 |
| `shine` | white | white 50 % | light on the edge, at the top left and at the bottom right corner |
| `glint` | black 10 % | white 7 % | the edge at the two other corners |
| `glow` | white 16 % | white 18 % | light around the finger |
| `switchOff` | #8A8A8A | #3E3E3E | body of a switch that is off; the knob is always white |

Shine and glint are 0.67 wide, just inside the contour. Each fades out by itself, because a mix of both is
a dull grey line. `depth` is strongest beside the edge and gone after the width of the rim. In a button it
is an inner shade with a Gaussian blur of 3.5, and of 6 while it is pressed.

## Lines and corners

`Design.Line` has the widths. All of them are thirds of a point.

| Name | Width | What |
| --- | --- | --- |
| `hair` | 0.333 | hairlines in `line` and `edge`, scales, contour of glass, `rim` of a dot |
| `fine` | 0.667 | rail of a bar; outline of a day at home in the year and in the small line of the week |
| `plain` | 1 | outline of a day at home everywhere else, hairline of the cursor |
| `target` | 1.333 | target of a week on the strip, notches at a target or a goal, ring of the cursor |
| `now` | 1.667 | marks of now, way to work |

- A bar is 4 high, and 7 for the days on site of the week while they are open. Its corners have a quarter
  of its height.
- Every straight edge lies on whole pixels, at a `displayScale` of 2 as well as of 3. The strip does this
  with `Pixels`; the views and widgets round width and place in the same way.
- Two lines never lie side by side. A frame lies exactly on the hairlines between the rows and takes their
  place.
- Corners: 4 for a day in the line of the week, 5 for an event of an open day, 8 for a word that can be
  tapped, 12 for a frame and for the sheet with the events of a day, 14 for what a finger touches. The
  strip has its own in `Design.Column`.
- Every corner is a part of a circle: `style: .circular`, which has to be written down because
  `RoundedRectangle` and `.rect(cornerRadius:)` have another one by themselves. The package bends round
  corners, and only so do glass, clip and marks lie on each other.

## Type

The font of the system in few sizes. Figures have digits of equal width (`.monospacedDigit()`).

| Size | Weight | Tone | What |
| --- | --- | --- | --- |
| `Heights.figureSize` | medium | `ink` | hours of the week |
| `Heights.shareSize` | medium | `ink` | days on site of the week |
| `Heights.targetSize` | regular | `soft` | target of the week, "/ 36" |
| 34 | semibold | `ink` | title of the page without access |
| 22 | regular, semibold for the words in it | `soft`, `ink` | sentences of the settings |
| 20 | semibold; regular for the target | `ink`; `soft` | names and figures of month and year |
| 17 | semibold for a name or a figure, otherwise regular | `ink`, `soft` | name and dates of the week, choices, buttons |
| 15 | regular; semibold for a figure and for the last line of the settings | `soft`; `ink` for a figure | other calendars, titles, days and events, split of the days, causes, last line of the settings |
| 13 | regular, medium or semibold | `soft`, `ink` | scales, dates, letters of days, events on the sheet of a day, notices, small notes, the time with the commute |

- The two large figures of the week have a tracking of −0.045 of their size. A digit has air at its side,
  so a large figure goes over its edge: the hours by 0.04 of their size to the left, the days on site by
  0.03 to the right.
- "Off" and "–" in place of the hours have 0.66 of their size and are `soft`.
- Digits roll in 0.42 s, and only those that change: `.contentTransition(.numericText(value:))` with the
  number that each figure has beside its text. They roll only when the figure has come to rest: no finger
  holds the strip and it runs slower than 4 weeks per second. Otherwise the figure switches at once. Between
  a word and a figure it fades over in 0.26 s.
- What stands behind a figure, such as its target, moves to the right at once when the figure gets longer,
  and back to the left with spring 0.31.
- A name that is too long for its room ends with "…". On the strip it takes a shorter form, see `Label`,
  whose `style` also says how large and how bold it is. Only names and titles from the calendars are cut
  like this, never a text of the app.

## What can be touched

| Sign | Form | Meaning |
| --- | --- | --- |
| chevron down | 10 × 5, line 1.5 with round ends, `soft` | the one hint at rest that figures open. It stands 14 behind the target of the week and is there only while nothing is open |
| chevron up | 9.2 × 4.6, the same line | the way back. It stands behind the name of what is open, or behind the hours of an open calendar |
| framed word | hairline in `edge`, corners 8, semibold | opens a question |
| semibold word in `soft` without a frame | | does something at the end of the settings |
| semibold figure behind a soft name | | opens this calendar |
| "Work" in `ink` before the calendars | | opens the titles of work |
| title in `ink` with a semibold figure | | opens its events |
| glass | | a button of the bar |

- A distance to a chevron goes to its middle.
- A framed word lies above all other boxes, so a tap on it never counts for a figure behind it.
- Every figure is a `Button` with the box given on its page, at least 44 high where there is space. The
  boxes of a column touch one another, so no tap falls between two.
- A touched box is filled with `press`, corners 14. It comes in 0.05 s and goes in 0.35 s. There is none
  while the strip or the rows move.
- What is open has a frame: a hairline in `edge` with corners of 12 around the whole figure. It lies on the
  hairlines and on the marks of the week, below the texts. When another figure of a month, of a year or of
  the days on site opens, it travels there with the spring of the pose. The open week has a frame of its
  own that comes and goes in its place, because the days are in the way. The strip has the same frame around
  the same time. `Room.frames` gives them all.

| Open | Frame from left to right | Frame from top to bottom |
| --- | --- | --- |
| hours of the week | 8 to `Columns.line` | 21 above `Heights.headline` to 29 below `Heights.figure`, or 13 below it without days on site |
| hours of a month or a year | 8 to `Columns.line` | the row, with the line of the time with the commute |
| days on site of the week | `Columns.line` to `W` − 8 | 21 above `Heights.headline` to `Heights.month` |
| days on site of a month or a year | `Columns.line` to `W` − 8 | the row |

[Without days on site](design/without-on-site.md) the frames of the hours end at `W` − 8.

The frame of the open week comes with the finger, in 0.3…0.9 of `opening`. The settings have none. The list,
one calendar on the strip and the titles of work bring none, but an open month or year keeps its own.

## Glass

Glass is in four places and nowhere else. On a Mac the buttons and the panel belong to the toolbar and have
the glass of the system, see [Window on a Mac](design/mac-window.md).

1. the runner over the strip, see [Strip](design/strip.md),
2. the buttons at the bottom, see [Home](design/home.md),
3. the panel of rules, see [Causes, notices and rules](design/states.md),
4. the round widgets of the Lock Screen, with `AccessoryWidgetBackground()`.

Rows, blocks, frames, settings, widgets of the Home Screen, the sheet with the events of a day and the one
button of the page without access are not glass. No glass has a tint, not even "Done".

## Movement

`Pose` has everything that moves the picture and the rows, `Design.Movement` its springs. Views ask for
the `Heights` and `Columns` of the moment in each frame. They never animate a place of their own that
depends on them. The line of the week and its days follow the strip from week to week and have no springs
of their own. What only a view knows moves by these springs:

| What | Spring |
| --- | --- |
| bars, rails, notches and marks of now go to a new value | 0.41 |
| on a Mac: line below the name of the calendar on the strip | 0.42 |
| the name of the period makes room for that of an open calendar | 0.42 |
| a calendar is missing: bars, rails, notches, hairlines and the ring; figures and words are cut | 0.42 |
| chevron and note of a month or a year that is open | 0.42 |
| places in the line of other calendars, also when "Work" makes room | 0.36 |
| a title opens or closes: the rows below it, its chevron and the way of the list | 0.36 |
| sheet with the events of a day | 0.28 |

A light tick is felt for each week that passes under the cursor while a finger moves the strip, and when a
changed setting takes effect: `.sensoryFeedback(.selection, trigger:)`.

## Settings of the system

- **Reduce Motion.** `Screen` goes to its goal at once. The view crosses from the old picture to the new
  one in 0.22 s, evenly and as a whole. Runner and buttons still grow under a finger, without bounce.
- **Reduce Transparency.** Runner, buttons and panel are plain sheets in `pane` with a border of 1 in
  `soft`, also while they are pressed. There is no light, no shadow and no bend. A week still turns from
  grey to ink at the edge of the runner. The system does this for its own glass; what the app draws around
  it reads `accessibilityReduceTransparency`.
- **Increase Contrast.** The same sheets, and the colours for high contrast. The view reads
  `colorSchemeContrast`.
- **Large text.** Where `Room.fits` says that the picture does not fit, the screen is a [list](design/access.md).

## Not in the views yet

`HoursScreen` has these, and views in `HoursUI` still go a way of their own. A line goes with its view.

| `HoursScreen` | What it replaces in `HoursUI` |
| --- | --- |
| `Pose.daysOnSite`, whose days on site are seen, on every way | `HomeMemory.daysOnSite(at:)` and `Place.Open.unitOnSite` |
| `HoursFigure.withCommute` with `Room.placeOfCommute(in:_:)` and `Room.heightOfCommute(onSite:)` | nothing: a new view beside `HoursText`, and a line in `WeekGroup` and `PeriodGroup` of the list for large text. In `HomeMeasures+Boxes` the 15 below the foot of the open week, which are 15 and this line |
| `RateSplit.shortestText` | the split of a year in `PeriodRate` where the short form would be smaller than 11, at a width of 375 from a text of 1.24 on |
| `Facts(_:by:at:use:)`, with it the sentence and the question `.others` in `SettingsPage`, and `ChoiceState.leftOut` | first `SentencesView`, which takes the last sentence for the goal and shows no goal when `.others` is the last one; then `News.facts` without a `CalendarUse`, so that at most "Some" stands there. `HoursModel.look` has to make `CalendarUse(snapshot)` away from the main actor and to keep it beside the snapshot, as it does with `colors`. In `CalendarsView` the widest text of all rows, in `ChoiceRow` the tones of a row that stands back |
| `Room.calendarDot(in:)`, `Room.calendarText(in:)` | nothing: `CalendarCellView` begins with the name. `CalendarDot` belongs to the settings and has their size |

### In a window on a Mac

There the views still show the iPhone below a toolbar. `hasTitleBar: true`, for the first `Room` and each one
after it, turns on all that [Mac](design/mac.md) tells, so it comes with the views for it and not before.

| `HoursScreen` | What it replaces in `HoursUI` on a Mac |
| --- | --- |
| `Room` with `hasTitleBar`: no headline, no buttons at the foot | `WindowSize.leastHeight` of 620, which is 548 then. A lower one is the list for large text today |
| `Room.columns(_:of:)`, `Heights.month` and `Heights.year` with `stacked` and `seen` | the one set of columns in `HomeMeasures`, and rows whose hours always end at the right |
| `Pose.standing` | `Pose.opening` for the difference and the space between hours and target |
| `Heights.opened` | `Pose.opening` for the bar of the days on site of the week, the line of the calendars and the hairline above it, which a page has although its days stand |
| `Pose.shareAbove` | `Pose.share` in `HomeMeasures` for all above the strip: hours, bars, signs, names and splits of the three periods and the line of the calendars, which stay as they are in a page. Only the strip goes on with `share` |
| `HoursFigure.isButton` | the hint at rest, the box and the stop of the hours of the week, which are always there |
| `Place.open(in:)` | `Place.open` in `Session.days(in:)` and wherever the open week is meant |
| `WeekDrawing.event(at:)`, `Step.event` and `EventReading`, whose `seen` is a fade of 0.24 s | the sheet of a day. For the pointer over an event there is no view yet, nor for a click on one |
| `PointerReading`, `Screen.pointed`, `StripPicture.read(by:at:)` and `label(on:width:)` | nothing: a pointer over the strip shows nothing yet |
| `Room.index(_:)`, `Room.besideChevron(_:)`, `Room.rateTitle(_:)` | nothing: the index line above the strip, the room of a chevron behind "On site" and how much is seen of these words |
| `Room.title(of:before:_:width:)`, `Room.size(ofHours:behind:_:width:)`, `Room.text(of:_:width:)` | nothing: the short name of a month, smaller hours behind it and the short form of the days that it still needs |
| `OtherCalendars.grid` in `Room.calendarGrid(_:)`, and while that is empty `OtherCalendars.page(where:)` in `Room.others(_:)`; `DayKey` in both | the list of all calendars and the chevron behind an open one, below whose name a line stands instead |
| `Room.placeOfCommute(in:_:)` in a page and a sheet, with `besideName` and `note` | nothing: below the week it is there at all times. In the year of a low sheet it ends at `Columns.hours` on the foot of the name, as far as `besideName` says. "Target today" goes by `note` as well, but only beside a time with the commute |
| `Heights.othersSeen` for all that stands there, also the list and the titles; `Heights.notes` for "Target today" | nothing: both are 1 on an iPhone |
| `HomeFigures.allOthers` | `others?.all` in the menu, which is empty while something else has their place |
| `Place.beside`, `HomeFigures.settingsBeside`, `ShownSettings.undo` | the settings above the figures; Undo in the menu, which does nothing yet |
| `Step.frame` | `Place.step(toFrame:)` |
| `Room.rows(of:)` | the heights in `NoticeItem` |
| `StripValue.valueWithFigures` | `StripValue.value` for VoiceOver |
| `SpokenHome`, in which the hours of the week can be a text and a day can have nothing to tap | `HomeMeasures.stops`, which finds the place of an element by what a tap does |
