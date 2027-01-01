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
   without another look at the calendars. `CalendarUse(snapshot)` says how long each calendar has been
   used. No figure depends on it: `Facts` take it only for the settings, which offer all calendars by it.
   `HoursModel` makes it with each look, away from the main actor, together with the reading.
3. `HoursModel` keeps the newest reading, and the `time` for the line of now. It reads again after a
   change of the calendars, the day, the time zone or the days on show, and joins changes within 0.1 s. A
   reading covers whole years: today's and that of the period on show, each with the ones beside it.
4. `Screen` is a value with the whole state of the screen. Only steps, touches and the next page of the list
   of calendars change it, and new facts, which close what they do not know any more.
5. `HomePage` holds every text of the screen, `StripPicture` and `WeekPicture` every mark. The page is
   made from the reading, the settings with what `SettingsMemory` remembers, the screen and the moment,
   the marks from the reading, the screen and the moment. No text and no sum is kept. The texts of
   titles and events, hundreds in a year, are made only for the rows that are seen.

`Evaluation` keeps one record for each day read, however long an event lasts, and the events of each title
with its hours of each day. Every sum is asked for when it is shown: a year costs less than 0.1 ms, and its
titles up to 0.5 ms when each of 1,500 events has its own. So no cache of sums or texts exists that could
disagree with the days. Each frame asks for days off, so `Snapshot` keeps the few all-day events by themselves.

## Where the person is

There is one screen and nothing to navigate. `Place` says which day the person reads, what is open and
what lies above it. [Where the person is](places.md) has its rules.

## What stands on the screen

`HomePage` is why there is no access, or the figures with everything around them: what needs an answer,
what is open, the day on show, the buttons. It is made of smaller pages, each in the same way: from what
it tells of, `Facts` and `Formats`. `Facts` hand out a reading only as long as it counts.

- A figure and a day carry their `Step`, a choice its `SettingsChange`, and any other words a `Tap`.
  Whoever shows them hands it on and decides nothing.
- Days on site are optional. `SettingsDocument.daysOnSite` alone says whether they are used: as long as a
  calendar has the role commute. Without them no `DayRecord` has an attendance, and a page has no
  `OnSiteFigures`, its one part with the rate, the split and the goal. `Facts` take it from the reading,
  so it changes with the figures, and before the first one from the settings, so nothing comes and goes.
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
- The settings open on their own once after the start, as long as no calendar has ever had a role, or
  none since all settings were deleted.

## Rules that keep the figures true

1. **The figures tell of the week under the cursor** in every frame, and between two years of the nearer
   one. Only the movement knows the goal. Three ways that no hand has begun are exceptions: the glide at
   the start, the way from the settings to the week that a change begins with and back, and the way to
   the present week when the settings close. There the figures already are those of the goal, or of the
   place before as long as the goal is not near. `Screen.day(at:)` knows which, and the line of the week
   shows the same week. A hand on the strip ends each of them at once.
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
   When the strip first goes to the week that changes, this frame is the one in which it arrives. Until
   then `Screen.tellsOfLastFacts(at:)` says that the page keeps the `Facts` that were on show when the strip
   set out. `Session` has them as `lastNews`, with the `Moment` of now. Both pictures keep them on their
   own. A second change on the way does not replace them.
6. **A reading is replaced as a whole**, never in parts, and never moves the strip. It closes only what
   it no longer knows, also below the settings: the titles of a calendar that has got a role, is left out or
   has gone from the device, those of work without all of its calendars, the events of a day without a row, and
   everything about days on site without a commute calendar.
7. **A cause stands in the box of the figure it replaces**, so the strip never moves under a finger.
8. **There is one `EKEventStore` in a process**, and no call that changes a calendar.

## Movement

`Pose` names every number that moves the picture, such as the week under the cursor, the zoom from week
to year or how far a finger has hold of the glass. `Motion` holds a `Track` for each of them: at rest,
held by a finger, or on its way, after which a second one can be planned. A calendar on the strip has one
of its own, so it can give way to another one, and that one to a third, without a jump.
A way is a closed formula of time, so a frame asks for its moment and stores nothing. A new goal
takes over place and speed. With Reduce Motion everything is there at once, except for the glass, which
grows under a finger without a swing. Everything is also there at once when the clock is set back.

Each week holds the cursor for a short moment, and three ways of the strip begin without a hand. What
this asks of the app stands in [Ways of the strip](strip-ways.md).

**An empty `ScrollView` moves the strip on an iPhone, a `StripHand` on a Mac, and a `Canvas` draws it.**
The scroll view brings touch and momentum. It does not follow a pressed pointer, so the
[hand](design/mac-window.md#hand) reports the same phases and offsets for a pointer, a trackpad and a
wheel. Nothing in both can be seen.

- Only the change of its offset counts, and only between touch and rest. So the scroll view can go
  back to its middle at each rest, and the strip has no end.
- A change is divided by the width of a week at that moment, so the zoom may run meanwhile.
- `ScrollTargetBehavior` asks the screen for the landing: always a whole week, or a whole year when a
  `YearPull` leads there. On the glass of a year the cursor follows the finger, and nothing runs on.
- A touch is a tap only when it finds the strip at rest and no other finger, and when nothing else
  happens before it leaves: no movement, pinch, pull, swipe or step. A tap would undo it.
- `StripHand` reports a click as a touch that lands and leaves at once, so all this holds for a mouse as
  well: a click while the strip runs or zooms, whatever has sent it off, only stops it.
- After a step during its momentum, the scroll view runs on unseen. Nothing stops it, for no click waits.
- The view reports a finger that ends the momentum before the rest, and the rest only when no finger
  is on the strip any more. Otherwise a finger that has only stopped the strip leaves as a tap.
- `scrollTo` while the strip still runs takes effect only with `CATransaction.flush()` right after it.
- The scroll view is sent to its middle when it appears, as a place that it gets with its creation can
  be lost. A step of more than 100 000 points is this way to the middle and moves no weeks.
- A new value of `Session` can make SwiftUI update its views at once, and their actions change the
  session again. So each change waits for the end of the one before.

**Touches come from an own recogniser of UIKit or AppKit that lies on top**, because `DragGesture`
reports a resting finger only after about 770 ms, the recogniser after 18 to 26 ms. The scroll view
never reports its phase `tracking`, and `interacting` only about 30 ms after a movement has begun.
Buttons of the system's bottom bar take 24 ms and need no detour. (iPhone 16 Pro Max, iOS 27.3)

Three recognisers share the screen, and none ends another one. That of the strip gives a `Touch`: the
first finger lands, the last one leaves. `StripScroll` joins it with the scroll view: the strip rests
when no finger holds it and the scroll view stands still. After a quick flick the scroll view reports
only later that it moves, so the end waits 0.1 s for it. On a Mac, a fourth one gives the clicks, and
`StripHand` makes a `Touch` of each click and of a pointer that has gone 4 points; two fingers take hold
with their first way. The glass grows only when a finger or a pointer comes down on it, as that of the
system does: `Touch` says where it is, and `Screen` knows where the glass lies. Two fingers and a wheel
are nowhere. `StripScroll` reports `lifted` when the last finger leaves.

Above the strip, a recogniser gives a `Drag`: down opens the week, across goes on by the period of the
row where the finger came down. Its direction is that of the speed at the beginning, as the way is still
zero there. A pinch changes the zoom and frames the nearest period. Two touches never hold one number: the
last one takes it over from where it is seen. When `AppFront` says that the app has left the front, no finger
holds anything any more, because the system tells the end of a pinch only once the fingers are lifted.

## Drawing

- A `Mark` has a form, such as a block, a line or a label, and a `Tone` that names a meaning and not a
  colour. One list of marks serves the app, the widgets, the touches, VoiceOver and the tests. Frames,
  the scale, the fading edges and the sheet below the glass are marks like all others.
- An open mark takes away what was drawn before it in the same layer.
- A `Label` carries its text in ever shorter forms, how large and how bold it is, and a room that at rest
  no other label shares. The first form that fits is drawn.
- `StripPicture` is made from the `Facts` of a reading and draws the weeks with everything that stands
  below them. It takes its figures from `Facts.hours(of:in:of:)` and `Facts.rate(of:)`, as `PeriodPart`
  does, so none differs from that of the page. It makes each for its frame and keeps only day numbers.
- A pointer reads without moving anything. So `PointerReading` stands beside `Screen` and not in it.
- `WeekPicture` is made from the strip and draws the week above it, see [`week.md`](design/week.md).
- `Pose.onSite` gives the hours the room of the days on site, see [the page](design/without-on-site.md).
  Most days have another place then, so `ChangingWeeks.layers(of:)` draws both columns of a week meanwhile.
- `Pixels` lays all straight edges between two pixels of the screen. The strip itself stays where the
  pose has it, otherwise the weeks would tremble.
- `TimelineView(.animation)` drives five `Canvas` and pauses when everything rests: the strip, the contour
  and the shadows of the glass, above the glass its rims and what is seen in it, and the week above the
  strip. The strip has about 500 marks at most in a frame on a phone, and up to 1,300 in a wide window.
- Three layers lie above the strip: empty buttons to touch, `HomePicture` to see, `HomeVoice` to hear. The
  sheet of a day, `DayLayer`, lies above the first two, and `HomeVoice` speaks for it too. Only for the titles
  of a calendar or of work one view, `EventsLayer`, does all three.
- `Design` holds every number of the design that a value needs, once. Fonts, colours, glass and all that only
  a view can do stand in [`design.md`](design.md). `Wording` holds every sentence, `MenuWords` the menus.
- `Room` gives every height, the two columns, the frames around the open figures, the sizes of figures and
  the boxes for lists, the sheet of a day and notices, for a size of the window and of the text. The view
  only measures how many lines a title takes. When the text is too large, the screen is a list instead.
- `Arrangement` says whether a window is a column, a page or a sheet, see [Mac](design/mac.md). `WideRoom` has
  the places of page and sheet, and `Room` mixes all three by `Pose.page` and `Pose.sheet`.
- 120 frames per second need `CADisableMinimumFrameDurationOnPhone` in the `Info.plist`. The limit is
  5 ms of hitches per second on an iPhone. A nearly empty strip missed none of 2,884 frames there.

**A runner of glass lies over the week that is read**, and `StripPicture` draws the weeks twice by the
same rules: `marks` beside the glass in quiet tones, `runner` in the glass in full tone.

- The glass of the system gives only its light and the answer to a finger. On a plain ground it shows
  neither an edge nor a shadow, so the app draws both. It is no lens for the strip either, because it
  mirrors and tears figures and fine lines below its rims, and hides a shade there.
- So below the glass lie only its sheet and, around it, its contour and its shadows. Above it lie, in
  this order, its rims and what is seen in it: the weeks within its form, then the dates and hours that it
  meets, the names of the months and the cursor, which all go on beyond it. The weeks have a layer of
  their own, because open marks among them must not take away the sheet.
- `Bend` moves the points of the outlines in the rims, as a round edge moves the light. The view gets
  finished outlines. A mark that touches no rim keeps its form, and so do the small lines below the
  columns. With Reduce Transparency or Increase Contrast the view asks for a runner without bend.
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
run until everything rests. What runs for long hangs on `.task` of the root view and ends with it. After
an `await`, a cancelled task changes nothing.

## Widgets

The provider in `HoursUI` reads EventKit itself and merges the settings of the app group with those that
iCloud has brought to the device, because the app may not have run for days. `WidgetPage` is a value
like `HomePage`: its rows bring the same lines and marks, for the week the `WeekLine` of its days.
`WidgetSchedule` plans entries for now, for the time from which the figures are old, for tomorrow, and for
each new week and month until the end of the next month, so a widget moves on without a new reading.

No change of a calendar wakes a widget. It reads every 30 minutes at best. On the Home Screen and on the
desktop, figures older than two hours show their time, with the weekday or the date when it was another
day. The app asks for a reload after each change, at most once in a second, and when it leaves the
foreground. A setting from another device reaches the widget at its next reading. Filled and outlined
carry the meaning, because the system tints widgets, and what is open is cut out and not painted. The
small widgets and the round one of the week show a `Glance` of a page, the other round ones a `Tally`. In
the large ones a tap on a `Week` runs the App Intent `ReadWeek`, which keeps a `WeekChoice` on this device.

## Accessibility

Every figure has one element in `HomeVoice` with its full sentence, which stays the same while something
opens. The picture and its empty buttons are silent, and the titles of a calendar or of work speak for
themselves. The strip is one adjustable element with the period that it goes to, on a Mac with its
figures. Its parts are lists as well, for large text and VoiceOver: `PeriodPart`, `AttendanceDay`.

## Tests and evidence

| What | How | Where |
| --- | --- | --- |
| rules, texts, movement, picture | on values, with invented calendars, and with random touches in any order | Linux and Mac, every line of `HoursCore` and `HoursScreen` |
| reading, settings, access | with an invented source and storage | Mac |
| a criterion | with the reference in the name: one about a rule on the evaluation, one that says "shows …" on `HomePage`, for each figure at least once; one UI test for each surface compares what is spoken with the same `HomePage` | Linux; simulator |
| rate of frames, touch on glass, iCloud, reload of widgets | by hand on devices, noted with device and version | before a release |

A passed test is evidence for a criterion only when the surface exists and its UI test passes. UI
tests use XCTest, everything else Swift Testing. On a Mac, the gate also builds the app for the iPhone
with warnings as errors, because `swift build` never compiles that code.

## Decisions

| Decision | Reason | What lost, and why |
| --- | --- | --- |
| a package without SwiftUI for state and picture | most of what can be wrong is tested in seconds | view models in `HoursUI`: only a simulator could test them |
| an empty `ScrollView` moves the strip on an iPhone, an own hand on a Mac | the momentum of the iPhone for free; on a Mac a pressed pointer and a swipe from everywhere in the window move it too | an own momentum on the iPhone: foreign to the hand. `DragGesture`: it reports a resting finger far too late. Visible content in the scroll view: it cannot change its scale under the finger |
| an anchor day | one value, three periods | a week: an open month or year would change in a week that it shares with another one |
| the app bends the weeks in the glass itself | sharp in every frame, and the points are tested | the glass as a lens: it mirrors and tears what lies below its rims. Slices of the picture: 4 ms for a frame, and they look torn |
| closed formulas for movement | any moment can be asked, by a frame and by a test | `withAnimation`: a finger cannot catch what is seen |
| settings in `UserDefaults` and the key-value store of iCloud | a few kilobytes, merged by the time of each choice | CloudKit or a database: more than the data needs |
| a deletion of all settings is a time, stored beside them, that ends every older choice | no device can bring them back, however late it comes | an empty place: the next device would fill it again |
| English words as Swift literals | the app has one language | a string catalog: a second place for each sentence |
