# Calendar Hours

An app for iPhone and Mac that reads your working hours from the calendars you keep anyway. It shows
each week, month and year against your weekly target and, if you want to know it, your share of days
on site. It is in the making and not out yet.

## How it counts

- **The calendar is the only truth.** The app never changes an event. What is planned counts like
  what is done.
- **Hours** are the time covered by events of the work calendar. Two events at the same time count
  once, and a gap is a break.
- **The target** is set for a week from Monday to Friday, and can change with the first day of any
  month. Vacation, sickness and a holiday without work lower it by one fifth for each day.
- **On site** is a day with a commute, and a day off counts as one. Commutes stand in a calendar of their own,
  so they are no work. Who has none sees nothing of it.
- **Other calendars** have their hours as well, without a target.

`spec/` holds the exact rules as requirements, and the [glossary](docs/glossary.md) the terms.

## What it does without

No account, no server, no tracking, no code of third parties. Events never leave the device and are
not stored. Only the settings go to the user's own iCloud, so that iPhone and Mac show the same.

## How it is built

Swift and SwiftUI for the current iOS and macOS, in four packages:

| Package | What it does |
| --- | --- |
| `HoursCore` | the rules: days, periods, hours, targets, settings |
| `HoursScreen` | what stands where, how it moves and what it says, as plain values |
| `HoursDevice` | the calendars, the storage and iCloud |
| `HoursUI` | the views, the gestures and the widgets |

The first two know nothing of Apple's frameworks, so their tests run on Linux too. `App/` holds only
the app, its widget extension and the UI tests.

| Page | What it tells |
| --- | --- |
| [Architecture](docs/architecture.md) | the packages, the way of the data, the rules that keep the figures true |
| [Design](docs/design.md) | the look and the movement of every screen |
| [Development](docs/development.md) | the gate, the tests, the evidence, the release |

## Start

It needs a Mac with the Xcode of `.xcode-version`. On Linux, the Swift of `.swift-version` builds
`HoursCore` and `HoursScreen`.

```sh
tools/install.sh   # the pinned tools and the Git hooks
tools/gate.sh      # all checks
```

Then open `App/CalendarHours.xcodeproj`. With `-invented 2027-01-13` among the arguments of the
scheme, a debug build shows invented calendars instead of your own.

## From a need to its test

Every need, requirement and decision is a file in `spec/`, written with
[ReqSeq](https://github.com/ThomasBirkmaier/ReqSeq). A test names the criterion that it checks:

```swift
@Test
func `[SR-b2fd07b05821/AK-xfw5] overlapping events count once`() { … }
```

```sh
.tools/bin/reqseq workspace check --workspace spec      # what is wrong or out of date
.tools/bin/reqseq evidence degree --workspace spec      # how much is verified
```

A change comes in by a pull request and only when the gate has passed. No warning is left standing and
no test is switched off.
