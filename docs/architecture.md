# Architecture

Calendar Hours reads the calendars of an iPhone or a Mac. It shows the worked hours against a weekly
target and, for somebody who wants to know it, the share of days on site, for each week, month and
year, in one screen and in widgets.

It changes no calendar, has no server and holds no code of third parties. Requirements are in `spec/`,
terms in `glossary.md`, the gate in `development.md`, the look and the movement of every screen in
[`design.md`](design.md).

## Packages

```mermaid
flowchart TD
    App["CalendarHours<br/>app for iPhone and Mac"] --> UI
    Widgets["Widgets<br/>extension"] --> UI
    UI["HoursUI<br/>views, gestures, widget provider"] --> Screen
    UI --> Device
    UI --> Core
    Screen["HoursScreen<br/>places, movement, picture, texts"] --> Core
    Device["HoursDevice<br/>EventKit, storage, iCloud"] --> Core
    Core["HoursCore<br/>rules, settings, readings"]
```

| Package | Owns | May not know | Runs on |
| --- | --- | --- | --- |
| `HoursCore` | days and periods, evaluation, settings and how they merge, `Snapshot`, `Reading`, `Moment`, number formats, `WidgetSchedule` | EventKit, storage, screens, the current time | Linux, Mac |
| `HoursScreen` | where the person is, what a touch means, what moves, every mark, every word, the pages of the widgets | SwiftUI, EventKit, storage, fonts, the platform, the current time | Linux, Mac |
| `HoursDevice` | EventKit, the store of the settings, iCloud, when to read again | `HoursScreen`, any view | Mac |
| `HoursUI` | puts marks and texts on the screen, turns gestures into `Step`, `Scroll` and `Drag`, holds the `Session` | rules, sums, words and positions: it asks for them | Mac |

The two targets in `App/` hold one file each: `@main` and the wiring. `#if os(…)` stands only in
`HoursUI/Platform/`. A package imports only what its manifest declares; the gate checks this, because
the compiler lets the dependency of a dependency through.

## The way of the data

```mermaid
flowchart LR
    EK[(EventKit)] -->|"Snapshot: access,<br/>calendars, events"| Model[HoursModel]
    Store[SettingsStore] -->|SettingsDocument| Model
    Store -->|SettingsDocument| Page
    Store <--> Cloud[(UserDefaults, iCloud)]
    Model -->|Reading| Page[HomePage and marks]
    Clock["day, time zone, access"] -->|Moment| Page
    Hand["finger, pointer, keys"] -->|"Step, Scroll, Drag"| Screen
    Screen -->|"place, pose"| Page
    Page --> Views
    Screen -->|"days to read"| Model
```

1. `EventKitSource.snapshot(of:clock:)` returns access, calendars and events of one state in one
   call. It looks a second time when the store changes meanwhile, so an access that ends or a
   calendar that goes never leaves zero hours behind, but a cause.
2. `Reading(snapshot, settings)` evaluates it. A changed setting evaluates the same snapshot again,
   without another look at the calendars.
3. `HoursModel` keeps the newest reading. It reads again after a change of the calendars, the day, the
   time zone or the days on show, and joins changes that come within 0.1 s. A reading covers whole
   years: today's year and that of the period on show, each with the year before and after it.
4. `Screen` is a value with the whole state of the screen. Only steps, touches and new facts change it.
5. `HomePage` holds every text of the screen, `StripPicture` every mark. The page is made from the
   reading, the settings with what `SettingsMemory` remembers, the screen and the moment, the marks
   from the reading, the screen and the moment. No text and no sum is kept. The texts of events, hundreds
   in a year, are made only for the rows that are seen.

`Evaluation` keeps one record for each day. Every sum is asked for when it is shown: a year costs
less than 0.1 ms. So no cache of sums or texts exists that could disagree with the days.

## Where the person is

There is one screen. `Place` is an anchor day, one enum for what is open, the day whose events are on
show, whether the rules lie above it, and whether days on site are counted. Week, month and year are
the periods around the anchor day, so they always agree.

- When the strip reaches a week, the anchor is today if the week holds today, otherwise its Thursday.
  A day that is tapped shows its events and moves the anchor only to its week.
- A step to another month or year leads to the week of today if today lies there, otherwise to the week
  of its first Thursday. As long as the month or the year is open, it stays on show there, also when
  this week holds today and today still lies in the one before. Once it is closed, the week shows the
  month and the year of its own anchor.
- An open year stays on show in all weeks that touch it. From an open month, a tap on a week that it
  shares with another one can lead into that one.
- A month or a year is framed as all weeks that touch it, so none of its days is missing.
- Without days on site, neither a rate nor the remaining days can be open. When they end while a rate
  is open, the hours of the same month or year are, and in a week nothing. So the strip frames the same
  period, and the hours take the room with the movement that every other change has. The question for
  the goal closes as well.
- `Place.follow(_:)` closes what new facts leave nothing of. `HomePage` asks it as well, in the same frame.
- Midnight changes only `today`. On another day than that of the last use, the app starts anew in the current week.

## What stands on the screen

`HomePage` is why there is no access, or the figures with everything around them: what needs an answer,
what is open, the day on show, the buttons. It is made of smaller pages, each in the same way: from what
it tells of, `Facts` and `Formats`. `Facts` hand out a reading only as long as it counts.

- A figure and a day carry their `Step`, a choice its `SettingsChange`, and any other words a `Tap`.
  Whoever shows them hands it on and decides nothing.
- Days on site are optional. `SettingsDocument.daysOnSite` is the only place that says whether they are
  used: as long as at least one title is a commute title. Without them no `DayRecord` has an
  attendance, and a page has no `OnSiteFigures`, its one part with the rate, the split and the goal.
  `Facts` take it from the reading, so it changes with the figures, and before the first one from the
  settings, so nothing comes and goes at the start.
- `OpenState` says what is open or still seen while it closes. What nobody has asked for is nil, and
  a figure knows whether what it is made of is open.
- Each text has its sentence for VoiceOver beside it, and `SpokenHome` puts the figures in order.
- `ShownSettings` are what is set or, at the first start, what the app has found in the calendars. The
  reading follows them, so the person sees at once what an answer does. Until “Start” a change is only
  an answer that `SettingsMemory` keeps. Who leaves the settings without it has set nothing, and
  settings that another device has made take the place of the answers at once.
- The sentences and their questions follow the settings on show, also while the reading is still behind
  them. So the goal opens as soon as its sentence is there.
- The same memory brings back what has just been removed: a weekly target for five seconds, and the
  on-site goal until the app is quit. Nothing of it is stored.
- The settings open on their own once after the start, when no calendar that is known has a role.

## Rules that keep the figures true

1. **The figures tell of the week under the cursor** in every frame. Only the movement knows the goal.
   Two journeys that no hand has begun are exceptions: the glide at the start, and the way of the strip
   from the settings to a week and back. There the figures already are those of the goal, and a hand on
   the strip ends the journey at once.
2. **No figure without a reason.** A `Slot` holds a figure, nothing to show, `waiting`, or `withheld`
   with its cause. Each slot has its own cause: a missing vacation calendar leaves the actual hours, a
   missing work calendar leaves the hours of the other calendars.
3. **`Moment` is newer than any reading.** Day, time zone and access are taken at once when the app
   comes back, at midnight and when they change. Without access all figures go at once; in another
   time zone they wait for the next reading.
4. **A figure that is no longer true is cut, never faded**, and so is a word. Someone still reads a
   figure that fades. Bars and hairlines may fade, because nobody takes a figure from them.
5. **One change, one frame.** After a change of a setting, every value and every mark changes in the
   same frame. What glides afterwards is the view of it. A control shows the stored setting at once.
   When the strip first goes to the week that changes, this frame is the one in which it arrives.
6. **A reading is replaced as a whole**, never in parts, and never moves the strip. It closes only what
   it no longer knows: the events of a calendar that has got a role or left the device, those of a day
   without a row, and everything about days on site without a commute title.
7. **A cause stands in the box of the figure it replaces**, so the strip never moves under a finger.
8. **There is one `EKEventStore` in a process**, and no call that changes a calendar.

## Movement

`Motion` holds twelve numbers: the week under the cursor, the zoom from week to year, the opening of
the week, the share, the room that days on site have beside the hours, the settings, the events of a
calendar, the hours that fill the height of the strip, the first and the last week of the year, the
month that is framed, and how far a finger has hold of the strip. Each is a `Track`: at rest, held by a
finger, or on its way. A way is a closed formula of time, so a frame asks for its moment and stores
nothing. A new goal takes over place and speed. With Reduce Motion everything is there at once, and so
it is when the clock is set back.

**The strip is moved by an empty `ScrollView` and drawn by a `Canvas`.** The scroll view brings touch,
momentum, trackpad and wheel of the platform; nothing in it can be seen. A Mac needs a hand of its own,
see [Window on a Mac](design/mac-window.md#hand). Until it has one, the scroll view serves there too.

- Only the change of its offset counts, and only between touch and rest. So the scroll view can go
  back to its middle at each rest, and the strip has no end.
- A change is divided by the width of a week at that moment, so the zoom may run meanwhile.
- `ScrollTargetBehavior` asks the screen for the landing: always a whole week.
- In a year the strip stands still, the cursor follows the finger, and nothing runs on.
- A touch is a tap only when it finds the strip at rest and no other finger, and when nothing else
  happens before it leaves: no movement, pinch, pull, swipe or step. A tap would undo it.
- A mouse reports a click but no touch before it. So a click does not count while the strip runs or
  zooms, whatever has sent it off, nor within 0.3 s after the scroll view has come to rest.
- After a step during its momentum, the scroll view runs on unseen. Nothing stops it, for no click waits.
- The view reports a finger that ends the momentum before the rest, and the rest only when no finger
  is on the strip any more. Otherwise a finger that has only stopped the strip leaves as a tap.
- `scrollTo` while the strip still runs takes effect only with `CATransaction.flush()` right after it.
- The scroll view is sent to its middle when it appears. On a Mac, a place that it gets with its
  creation is lost in up to one start out of five, because the content has no width yet. A step of
  more than 100 000 points is this way to the middle and moves no weeks.
- A new value of `Session` can make SwiftUI update its views at once, and their actions change the
  session again. So each change waits for the end of the one before.

**Touches come from an own recogniser of UIKit or AppKit that lies on top**, because `DragGesture`
reports a resting finger only after about 770 ms, the recogniser after 18 to 26 ms. The scroll view
never reports its phase `tracking`, and `interacting` only about 30 ms after a movement has begun.
Buttons of the system's bottom bar take 24 ms and need no detour. (iPhone 16 Pro Max, iOS 27.3)

Three recognisers share the screen, and none ends another one. That of the strip gives a `Touch`: the
first finger lands, the last one leaves. `StripScroll` joins it with the scroll view: the strip rests
when no finger holds it and the scroll view stands still. After a quick flick the scroll view reports
only later that it moves, so the end waits 0.1 s for it. On a Mac, only clicks are touches; a trackpad
or a wheel takes hold of the strip when the scroll view begins to move. The glass stands out only
under a finger: `StripScroll` reports `lifted` when the last one leaves, and at once for a trackpad.

Above the strip, a recogniser gives a `Drag`: down opens the week, across goes on by one period. Its
direction is that of the speed at the beginning, because the way is still zero there. A
pinch changes the zoom and frames the nearest period. Two touches never hold the same number: the
last one takes it over from where it is seen. When the app leaves the front, no finger holds anything
any more, because the system tells the end of a pinch only once the fingers are lifted.

The days of a week come loose from the last to the first and spread only when they are clear of each
other. A home day that would have to pass a day on site on its way into the grid fades over instead.

When days on site end while a rate is open, the first frame still shows every day where it was, now all
alike. Then the days glide from the grid into their columns, and only the dots of the others fade.

## Drawing

- A `Mark` has a form, such as a block, a line or a label, and a `Tone` that names a meaning and not a
  colour. One list of marks serves the app, the widgets, the touches, VoiceOver and the tests. Frames,
  the scale, the fading edges and the sheet below the glass are marks like all others.
- An open mark takes away what was drawn before it in the same layer.
- A `Label` carries its text in ever shorter forms and a room that no other label shares. The first
  form that fits is drawn.
- `StripPicture` draws the weeks, their dates and the months. Still missing are the events with their
  titles, hours and days off in the opened week, and the values of `PeriodPart` below the weeks and
  months of an open period. A change of the settings does not yet move the strip to the week it changes.
- Nothing is drawn by `Pose.onSite` yet. Without days on site their column stays empty, and
  `SR-07caefd9bcf7/AK-wqmj` has no test, until `Columns` gives this room to the hours.
- `Pixels` lays all straight edges between two pixels of the screen. The strip itself stays where the
  pose has it, otherwise the weeks would tremble.
- `TimelineView(.animation)` drives three `Canvas` and pauses when everything rests: the strip, the
  contour and the shadows of the glass, and above the glass what is seen in it. They are an overlay of
  the scroll view. A frame has about 500 marks at most on a phone, and up to 1,300 in a wide window.
- Three layers lie above the strip: empty buttons to touch, `HomePicture` to see, `HomeVoice` to hear.
- `Design` holds every number of the design that a value needs, once. Fonts, colours, glass and all that only
  a view can do stand in [`design.md`](design.md). `Wording` holds every sentence, in English.
- `Room` gives every height, the two columns, the sizes of the figures and the boxes for lists, the sheet
  of a day and notices, for a size of the window and of the text. The view only measures how many lines a
  title takes. When the text is too large for the picture, the screen is a list of the same `HomePage`.
- 120 frames per second need `CADisableMinimumFrameDurationOnPhone` in the `Info.plist`. The limit is
  5 ms of hitches per second on an iPhone. A nearly empty strip missed none of 2,884 frames there.

**A runner of glass lies over the week that is read**, and `StripPicture` draws the weeks twice by the
same rules: `marks` beside the glass in quiet tones, `runner` in the glass in full tone.

- The glass of the system gives only its light and the answer to a finger. On a plain ground it shows
  neither an edge nor a shadow, so the app draws both. It is no lens for the strip either, because it
  mirrors and tears figures and fine lines below its rims.
- So below the glass lie only its sheet and, around it, its contour and its shadows. Above it lies, in
  this order, what is seen in it: the weeks within its form, the dates within `labelBox`, the names of
  the months that the glass would cover, and the cursor, which reaches beyond the glass. The weeks have
  a layer of their own, because open marks among them must not take away the sheet.
- `Bend` moves the points of the outlines in the rims, as a round edge moves the light. The view gets
  finished outlines. A mark that touches no rim keeps its form, and nothing is bent below the line of
  the columns. With Reduce Transparency or Increase Contrast the view asks for a runner without bend.
- Under a finger the glass of the system grows by itself. So the glass gets the box `rest`, and
  everything that the app draws around it and in it follows `box`. Near an edge of the screen `rest`
  gets narrower by as much as the glass grows, so `box` never leaves the screen.

## Concurrency

| Where | What | Why |
| --- | --- | --- |
| main actor | `Session`, `HoursModel`, `SettingsStore`, pose, page, marks | views read them, and a frame costs 0.7 ms, or 1.6 ms with the rate of a year open (M1 Pro) |
| actor `EventKitSource` | the event store and its queries | the first query after a restart takes seconds |
| `@concurrent` function | the evaluation | it takes longer than a frame |

`Session` owns the screen, the model and the settings. Every touch, step and reading changes the
screen in its `change`, which notes the moment, tells `StripLanding` and the model, and lets the frames
run until everything rests. What runs for long hangs on `.task` of the root
view and ends with it. After an `await`, a cancelled task changes nothing.

## Widgets

The provider in `HoursUI` reads EventKit itself and merges the settings of the app group with those that
iCloud has brought to the device, because the app may not have run for days. `WidgetPage` is a value
like `HomePage`: its rows bring the same lines and marks, for the week the `WeekLine` of its days.
`WidgetSchedule` plans an entry for now, for the time from which the figures are old, and for each new
day, week and month until the end of the next month, so a widget moves on without a new reading.

No change of a calendar wakes a widget. It reads every 30 minutes at best. On the Home Screen and on
the desktop, figures older than two hours show their time, with the weekday when it was another day
of this week and with the date from the next week on. The Lock Screen has no room for it. The app asks
for a reload after each change, at most once in a second, and when it leaves the foreground. A setting
from another device reaches the widget at its next reading. Filled and outlined carry the meaning,
because the system tints widgets, and what is open is cut out and not painted. The small and the round
widgets show a `Glance` of a page: of the week, or of the month for somebody who chooses that widget.

## Accessibility

Every figure has one element in `HomeVoice` with its full sentence, which stays the same while something
opens. The picture and its empty buttons are silent. The strip is one adjustable element with the period
that it goes to. Its parts are lists as well, for large text and VoiceOver: `PeriodPart`, `AttendanceDay`.

## Tests and evidence

| What | How | Where |
| --- | --- | --- |
| rules, texts, movement, picture | on values, with invented calendars, and with random touches in any order | Linux and Mac, every line of `HoursCore` and `HoursScreen` |
| reading, settings, access | with an invented source and storage | Mac |
| a criterion "shows …" | on `HomePage`, with the reference in the name; one UI test for each surface compares what is spoken with the same `HomePage` | Linux; simulator |
| rate of frames, touch on glass, iCloud, reload of widgets | by hand on devices, noted with device and version | before a release |

A passed test is evidence for a criterion only when the surface exists and its UI test passes. UI
tests use XCTest, everything else Swift Testing. On a Mac, the gate also builds the app for the iPhone
with warnings as errors, because `swift build` never compiles that code.

## Decisions

| Decision | Reason | What lost, and why |
| --- | --- | --- |
| a package without SwiftUI for state and picture | most of what can be wrong is tested in seconds | view models in `HoursUI`: only a simulator could test them |
| an empty `ScrollView` moves the strip | momentum, wheel and trackpad of each platform for free | an own momentum: more code, and foreign to the hand. `DragGesture`: it reports a resting finger far too late. Visible content in the scroll view: it cannot change its scale under the finger |
| an anchor day | one value, three periods | a week: an open month or year would change in a week that it shares with another one |
| the app bends the weeks in the glass itself | sharp in every frame, and the points are tested | the glass as a lens: it mirrors and tears what lies below its rims. Slices of the picture: 4 ms for a frame, and they look torn |
| closed formulas for movement | any moment can be asked, by a frame and by a test | `withAnimation`: a finger cannot catch what is seen |
| settings in `UserDefaults` and the key-value store of iCloud | a few kilobytes, merged by the time of each choice | CloudKit or a database: more than the data needs |
| English words as Swift literals | the app has one language | a string catalog: a second place for each sentence |
