# Window on a Mac

What a Mac brings besides the picture: a window with a toolbar, settings of their own, menus, a pointer and
keys. What stands where in the window is in [Mac](mac.md), with the words "column", "page", "sheet", WITH and
WITHOUT.

## Window and toolbar

- One window, its toolbar also in full screen. Closing it ends the app. The system keeps its size and place.
- The least size is a content of 400 × (600 − height of the toolbar), or 400 × 600 as `minSize` of the window.
- The title is "This week" or "Week 38", the subtitle "12 – 18 Oct". The toolbar has no ground and no line.
- On the right stand "Today" and "How it counts", an i, each in the glass of the system. "Today" is there only
  while another week is read, never dimmed, with a chevron to the side on which today lies. In the present
  week a [notice](mac.md#states) can have its place, without glass. The i has a tooltip, because it has no
  word. Its popover is 342 wide and hides the figures below it.
- Behind other windows the system greys the lights and the title, and the runner has no shadow and no light.
  Figures, tones and red stay, because it is read there too. The first click only brings it to the front.
- On many displays two pixels stand for a point. `Pixels` then makes a line of `Design.Line.now` 1.5 wide.

## Settings and first run

- ⌘, opens a window with the [sentences of the iPhone](settings.md), 440 wide and as high as its text. With
  the one about the [other calendars](settings.md#other-calendars) it is a line of 40 higher. The
  [last line](settings.md#the-last-line) takes 36 more, and its alert belongs to this window. After "Delete"
  the sentences stand until the alert has gone, and then the window closes.
- Sentences are 20 in lines of 40, with 26 at the sides, 8 above them and 20 below. In the dark the ground is
  #171717, because no shadow parts black from black. Above 640, or 0.72 of the display, the text scrolls.
- A question opens below its sentence. A click beside it or Escape closes it, a second Escape the window.
  There is no "Done", and Minimize and Zoom are dimmed.
- It first opens 16 beside the main window at the same height, on the right or else on the left. Without room
  there it stands 10 beside the left edge of the display, 8 below the foot of the times. Over a main window
  in full screen it opens in the same place. The system keeps its place.
- Its lower edge stays 10 above the lower edge of `visibleFrame`: when a question makes the window higher, it
  moves up as far as it has to, and back when the question closes.
- When it closes, the focus goes back to where it was in the main window.
- At the first run it opens by itself, with the line about what has been found above the sentences and "Start"
  below them. It works as [on the iPhone](settings.md#first-run) and stays in sight below the text when this
  scrolls, because the holidays are longer than the window.

A pointer needs less than a finger, so a question is smaller than on the iPhone:

| Part | Mac | iPhone |
| --- | --- | --- |
| a choice, what speaks for it | 34 high, 15; 13 | 44 high, 17; 15 |
| a holiday, its date | 40 high, 14; 12 | 48 high, 15; 13 |
| its box | 18, corners 5 | 22, corners 6 |
| a target | 38 high, 15 | 48 high, 17 |
| "−", "+" and "×" | 30, with a sign of 15, that of "×" 11 | 44 |
| switch | that of the system | that of the system |
| first line; "Start" | 15 in 32; 32 high, 14 semibold | 17 in 34; 48 high |
| last line | 36 high, 13 | 40 high, 15 |

**Cause and effect.** The main window stays as it is, and the strip goes to the first week that a change
changes, and back:

- The change is written at once. For a week that a holiday or a target changes, the strip closes to weeks and
  goes there in about 0.5 s. Title and figures turn when it is 1.5 weeks away, the new sums come at 0.12.
- It stays 1.05 s and goes back, a little slower, to the week and the length of time it came from.
- A hand on the strip goes first: all sums are right at once, and the strip stays with the hand.
- While days on site or a calendar are open, and with Reduce Motion, it does not travel. The sums change in a
  fade. All other questions change the sums in place.

## Menus

| Menu | Entries |
| --- | --- |
| Calendar Hours | About · Settings… ⌘, · Services · Hide ⌘H, Hide Others ⌥⌘H, Show All · Quit ⌘Q |
| File | Close ⌘W |
| Edit | that of the system: Undo ⌘Z, Redo ⇧⌘Z · Cut ⌘X, Copy ⌘C, Paste ⌘V, Paste and Match Style ⌥⇧⌘V, Delete, Select All ⌘A · Start Dictation, Emoji & Symbols |
| View: time | Week ⌘1, Month ⌘2, Year ⌘3 · Go to Today ⌘T, Previous Week ⌘←, Next Week ⌘→ |
| View: more | Days on Site ⌘4, Other Calendars ▸ (between the two groups above) · Enter Full Screen |
| Window | Minimize ⌘M, Zoom, Fill, Center, Move & Resize ▸, Bring All to Front, the window |
| Help | How It Counts ⌘I |

- Week, Month and Year say with a tick what the strip frames. They keep what is open for the new length. The
  titles of work stay from a month to a year and back, and ⌘1 leads from them to the week.
- "Days on Site" has a tick while they are open and is dimmed while a calendar is missing, also a commute
  calendar. WITHOUT it is not there, not only dimmed as is usual, because nothing of "on site" exists then.
- "Other Calendars" lists all that are not left out, with a tick at the one on the strip. "Work" is none of them.
- "Previous" and "Next" name what is framed. "Go to Today" is dimmed while the present week is read. Undo
  brings back a removed weekly target while the settings offer it. Redo and the entries for text are dimmed.
  There is no menu "Go", as in Calendar, and no entry of the app has a symbol.
- A command of the menu closes the popover "How it counts" first.
- ⌘I stands for the i on the button of the rules. ⌘? would be usual, but the system opens the menu "Help" with it.

## Pointer

| Over | What it shows | Shape |
| --- | --- | --- |
| a figure that opens | `press` behind it, and behind the name of a month or a year a chevron down | arrow |
| a week on the strip | the week and the line at its target in `ink`, date semibold; label "5 – 11 Oct  38.8 / 36  40%" | open hand |
| a day of the grid | the day in full tone; label "Tue 13 Oct  On site  7.5" | open hand |
| an event in page and sheet | its begin and end in `ink` on the line of the times, a hairline from each to the row | arrow |

- The days on site and the other calendars get no chevron. In their narrow columns it would stand close to
  the figure or push it aside, and `press` already says that they open.
- The label lies in the free band at the top of the strip, 5 below its edge, 18 high, 13 semibold and medium,
  on `ground`, over the middle of its week, 6 clear of the glass and 8 of the window. In the glass is none.
- Where a side of the glass has no room for it, the label first says less: without the share, without the
  target; a recorded day without its place, "Tue 13 Oct  7.5"; a day off without its hours, and then a long
  reason gives way to its kind, such as "Holiday". Then it goes to the other side of the glass. It is never
  cut by the window. For a day of the week in the glass the label stands on the left of the glass.
- The label says "Off" for a week without a working day and "h" behind the hours of one without a target. With
  a calendar on the strip it says "Training 1.5", then the hours alone. A day without anything has none.
- The session keeps a `PointerReading`. It gives it what `Screen.pointed` answers after each move of the
  pointer and each change of the screen, or nil for a window behind, and draws as long as `restsFrom` says:
  `StripPicture.read(by:at:)`, then `marks(on:)` and above them `label(on:width:)`.
- The two hairlines of an event lie over those of the times and end at the upper edge of its block, those of
  a way to work at its line. Times of the scale beside those of the event fade.
- The name of the event stands 12 behind the times, or 12 before them without room there, when its row does
  not say all of it. For an event that takes nearly the whole scale it stands between them. The reason of a
  day off stands before the name when its row has no room for it. A way to work says so: "Train, commute".
- An event is met in the whole height of its row and up to 3 beside it, by the pointer and by a click. Where
  two are, it is the shorter one. Nothing else dims, because a pointer passes many events.
- Nothing opens or moves by the pointer alone. It shows nothing while the strip runs and in a window behind,
  and the strip nothing while a button is held on it. An event stays read then, because the click on it
  keeps it. All that the pointer shows comes and goes in 0.24 s.

## Hand

The empty `ScrollView` of the iPhone is not used on a Mac: it does not scroll by a drag of the mouse, gets
events only over itself, and cannot tell a wheel from a trackpad. The Mac gives `Scroll` its values itself.

- **Drag.** An own `NSPanGestureRecognizer` on the strip begins after 4. The speed is that of the last 90 ms,
  none after a rest of 70 ms. The strip lands on the whole week nearest to place + 0.34 × speed, speed in
  weeks a second and at most 90, in an exponential way with a time constant of 0.16…0.55 s. From these 4
  on the hand is closed and the glass stands out, until the button is up. Before, a button that is held
  does nothing. A click on a running strip only stops it.
- In a year the drag moves the glass. It comes to the pointer in 0.12 s, then it follows and stays there.
- **Two fingers.** A local `NSEvent` monitor for `.scrollWheel` of the main window. Precise deltas move the
  strip everywhere in the window, with the momentum of the system. A swipe takes hold of it once its whole
  way is more than 10 to the side and further to the side than up or down, and moves it from there on. The
  first event decides nothing: its way is about a point, often upright, as fingers roll when they come down.
  So fingers that rest and a swipe up or down move nothing. Momentum alone never takes hold. 90 ms after the
  last event the strip goes to the nearest week.
- **A wheel with notches** counts only over the strip. A notch goes to the week beside the present goal, by
  `Step.visit(week:)`, whatever the strip frames. `Step.move` would go a month on in an open month.
- **Pinch** goes over all widths between a year and a week and ends at the nearest length of time. An open
  month counts as weeks, because both have one width, and stays open when it is the nearest.
- A drag above the strip begins after 4 as well, so a click with an unsteady hand still counts. It does
  nothing in page and sheet. In the column it opens the week and leads on, as on the iPhone.
- A trackpad taps lightly for each week.

## Keys and focus

| Key | What it does |
| --- | --- |
| ←, → and Page Up, Page Down | one week back or on, or four, wherever the focus is in the content; no Home, no End |
| ↑ and ↓ | a longer or a shorter time; on a day the day above or below |
| Space or Return | opens or closes a figure; on a day goes to the next event |
| Escape | one step back: popover, the event that is read or the events of a day, what is open |

- One week or four are `Step.visit(week:)` from the present goal, whatever the strip frames. Only ⌘← and ⌘→
  of the menu are `Step.move`.
- `onKeyPress` and `onExitCommand` stand at the root of the content, which holds everything that takes the
  focus. In the toolbar only Tab, Space and Return do something. The menu works from everywhere.
- Tab goes to the days on site of the week, the days (one stop), October, its days on site, 2026, its days on
  site, "Work", each calendar with its titles and "+2", the strip, "Today" or the question of a notice, "How it
  counts". The hours of the week are a stop only when a click does something. The strip has the focus at the
  start.
- The popover takes the focus and gives it back when it closes. When a figure with the focus stops being a
  button, as the hours of the week when a column gets wider, the focus goes to the days, and back.
- When a button with the focus goes, the one that asks for the same gets it, as the header of the list for
  "+2", otherwise the strip. Without a focus no key would reach the content. So every button of the content
  is a stop, but for the ones that Escape stands for: beside a sheet and beside an open question.
- The ring is a line of `Design.Line.target`, 2 outside of the box of a figure, a day or a calendar, and for
  the strip of the glass. It is seen from the first key without ⌘ to the next click, and only in the window
  in front. That of the system is thick, and around the strip it would be there from the start. Figures take
  the focus when keyboard navigation is on in System Settings.
- The app has a grey accent colour, so the ring is quiet: #2B2B2B, in the dark #DADADA. A person who has
  chosen a colour of their own in System Settings gets this one.

## VoiceOver, widgets and accessibility settings

- **Order:** as [on the iPhone](access.md#voiceover). In page and sheet the days follow the figures of the
  week at all times. The toolbar comes last. The hours of the week are a text, and a button only when a
  click does something. Of the calendars only those are spoken that are seen.
- **A day** says all that the pointer reads in it: "Tuesday, 13 October: 7.5 hours, on site, Commute from
  07:15 to 08:00, Project from 08:15 to 12:30, …". The strip is adjustable and has the figures of the label in
  its value, `StripValue.valueWithFigures`. "+7" says "More calendars". An event that is read follows its day.
- **The meaning of the days** while days on site are open is one sentence, "October: 12 on site, 9 home, 1
  off", in place of one for each rate.
- **Widgets** have the small and the medium size of [Widgets](widgets.md), in full colour on `card` on an
  empty desktop. Behind windows the system takes ground and hue away. Give it opaque greys then: figures,
  bars and full days #FFFFFF, targets #B3B3B3, rails and outlines #999999, hairlines #555555. With Increase
  Contrast targets get #CCCCCC, outlines #F2F2F2, rails #A8A8A8 and hairlines #757575. Red marks get white
  and keep place and length. Full, outlined and notched still say everything.
- **Increase Contrast, Reduce Transparency:** the runner is a sheet in `pane` with a border of 1 in `soft`, as
  on the iPhone. **Show Borders:** figures that open have a hairline frame in `edge`, corners 12, at rest too.
- **Reduce Motion:** arrangements and states change in a fade of 0.22 s.
- **Large text** does not exist on a Mac: `Room.text` is always 1 and the list for large text is not used.
  Page and sheet have no text under 13, the settings none under 12.

## Parts of macOS 27

- **Window:** `Window` as the main scene ends the app when it closes. `defaultSize`, `windowResizability` with
  `.contentMinSize`, `navigationTitle`, `navigationSubtitle`, `toolbarBackgroundVisibility(.hidden, …)`.
- **Toolbar:** `ToolbarSpacer`, flexible before "Today" and fixed behind it; `help`; `popover`.
- **Settings:** `Settings`, `openSettings`, `defaultWindowPlacement`. Places beside another window exist only
  on visionOS, so the place comes from the frames of `NSWindow` and `NSScreen`.
- **Menus:** `CommandGroup` in place of `.toolbar`, `.undoRedo`, `.help`; `Toggle` gives the ticks. The group
  `.pasteboard` stays as it is.
- **Hand:** `NSPanGestureRecognizer`; `NSEvent.addLocalMonitorForEvents(matching: .scrollWheel)`, where
  `hasPreciseScrollingDeltas` is false for a wheel with notches; `MagnifyGesture`;
  `sensoryFeedback(.alignment, trigger:)`; `onContinuousHover`; `pointerStyle` with `.grabIdle` and
  `.grabActive`; `allowsWindowActivationEvents(false)`; `appearsActive`.
- **Keys:** `focusable(interactions:)` with `.edit` for strip and days and `.activate` for figures,
  `onKeyPress`, `onExitCommand`, `focusEffectDisabled` for the own ring; `NSEvent.addLocalMonitorForEvents`
  tells keys and clicks. `defaultFocus` comes too early: there is no strip before the window has a size, so
  the strip takes the focus when it appears. `NSAccentColorName` in `Info.plist` names the grey for the ring.
- **Glass and settings of a person:** `glassEffect(.clear.interactive(), in:)`, `colorSchemeContrast`,
  `accessibilityReduceTransparency`, `accessibilityReduceMotion`, `accessibilityShowBorders`, `displayScale`.
- **Widgets:** `widgetRenderingMode` `.fullColor` and `.vibrant`; `containerBackground(for: .widget)`.

## Only to be judged on a Mac

- Height of the toolbar, whether title, lights and three notices have room at a width of 400, the first place
  of the settings.
- Whether each frame is there in time while an edge is dragged, and the springs at 680 and 1040 meanwhile.
- The glass over the strip at factor 1 and 2, and in a window behind.
- Momentum, the snap to a week, wheels with and without notches, the light tap.
- Focus with keyboard navigation off and on, the grey of its ring, the order of VoiceOver, the greys of
  widgets on any wallpaper.
