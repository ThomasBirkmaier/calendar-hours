# Development

## Set up

Needs Xcode in the version of `.xcode-version`. On Linux, the Swift toolchain in the version of
`.swift-version` is enough for every package that does not need Apple frameworks.

`App/CalendarHours.xcodeproj` holds the app for iPhone and Mac, its widget extension and its UI
tests. The two products are one Swift file each; everything they do lies in the packages. The
settings stand in `App/Config`, none in the project.

```sh
tools/install.sh   # the pinned tools, into .tools/, and the Git hooks
tools/gate.sh      # all checks
tools/format.sh    # lays out all Swift files
```

### On a device of your own

The app is signed for its own team. To run it on your iPhone or Mac, put your own values into these files.
Without a paid membership at Apple there is no iCloud, so take the two keys with `ubiquity` out as well.

| File | What |
| --- | --- |
| `App/Config/Project.xcconfig` | `DEVELOPMENT_TEAM` and `APP_IDENTIFIER` |
| `App/Config/CalendarHours.entitlements`, `App/Config/Mac.entitlements` | the App Group, `group.` and your identifier |
| `Packages/HoursUI/Sources/HoursUI/Start/UserDefaults+Shared.swift` | the same App Group |

An app that you pass on needs a name, an icon and a privacy policy of its own, see also `NOTICE`. The icon
is `App/CalendarHours/AppIcon.icon`, and `PrivacyPolicy` in `App/Config/App-Info.plist` is the address of
the policy. `git grep "Calendar Hours"` finds the name in the settings, the code and the scripts.

## The gate

A change is added only when `tools/gate.sh` passes. The hooks run it too: before a commit, the
checks without a build (`tools/gate.sh --without-build`) on what is staged; before a push of new
commits, all checks. For such a push, the branch is checked out and holds no uncommitted change. The first
line of a commit message is `<kind>: <what it does>`, at most 72 characters and without a full stop at its
end. The kind is `feat`, `fix`, `docs`, `refactor`, `perf`, `test`, `build`, `ci` or `chore`.

| Check | Makes sure that |
| --- | --- |
| `toolchain` | the compiler is the pinned one, and the installed tools are those of `tools/pins.txt` |
| `format` | every Swift file has the layout of swift-format |
| `lint` | every Swift file passes all SwiftLint rules except those that `.swiftlint.yml` names with a reason, and holds no debug output |
| `suppressions` | no comment and no further configuration file switches a finding off, nothing switches a test off or hides its issues, no scheme or test plan leaves a test out, no test drops a task, no Swift code aborts the app, and `#if` stands only where all its code is built |
| `assertions` | every test holds an expectation of its own – an `#expect`, a `#require` or a `confirmation`, in a UI test an `XCTAssert…`, an `XCTUnwrap` or an accessibility audit – and names a criterion in the form below |
| `calendar-writes` | no code calls a method of EventKit that saves, removes or commits, shows a view that does, or asks for the right to add events |
| `network` | no code uses a class or function for connections or holds an address on the web or the start of one, and the app has no right to connect |
| `imports` | every target declares the packages that it imports, the frameworks of Apple that it imports are listed in `tools/packages/imports.js`, and every package lies in this repository |
| `conflicts` | no file holds the marks of a conflict that nobody solved |
| `sizes` | no text file has more than 300 lines, except those that SwiftPM, Xcode and ReqSeq write |
| `manifests` | every package has the strict settings for all targets, the project of the app holds no settings, and all code is Swift in `Sources/<module>/` or `Tests/<module>/` of a package, except the file of the app, the file of its widget extension and the UI tests |
| `packages` | the packages build without a warning, with the versions in `Package.resolved`, and pass their tests in three time zones; in each zone, every test runs and evaluates all its expectations, and the tests run every line of the functions of each package in `FULLY_COVERED` in `tools/packages/list.sh` |
| `unused-code` | the sources of a package use every import and every declaration that is not public, tests not counted |
| `app` | the app, its widget extension and its UI tests build for iPhone and, as the user gets it, for the Mac, without a warning and with the strict settings; the app that the user gets takes no options at its start; their files, on both platforms, and the packages that need Apple frameworks use every import, except that of WidgetKit, and every declaration that is not public |
| `requirements` | `spec/` and `reqseq-practices/` are free of errors and warnings, except for relations to an element that changed since and evidence for an earlier version of a requirement |
| `scripts` | every shell script passes ShellCheck, known by `.sh` or by its first line |
| `workflows` | every workflow is valid and safe, and no action hides steps from this check |
| `site` | the homepage loads nothing from other hosts and keeps nothing on the device, and each file that it names is there |
| `secrets` | neither the files, staged or not, nor the history with the messages of its commits and tags hold a credential |

The coverage does not measure the initial values of constants and the default values of parameters.

A build leaves out the code of a `#if` that does not hold. So the only one allowed is
`#if os(iOS)` or `#if os(macOS)`, not inside of another one, in
`Packages/HoursUI/Sources/HoursUI/Platform`, which the check `app` builds for both.

`calendar-writes`, `network` and `imports` are the inspections that the acceptance criteria
`SR-c8bce72a41d5/AK-k7ch`, `SR-9c601922b170/AK-krhk` and `SR-9c601922b170/AK-sfx4` ask for. They read
the names in the code, so a person still looks at a change that adds a framework to the list.

A package that needs Apple frameworks stands in `APPLE_ONLY` in `tools/packages/list.sh`. Only a Mac
builds it and the app; elsewhere the gate names them as skipped, and CI does not build them at all.
The tests of a package in `ONE_BY_ONE` there run one after another: they share the main actor, and all at
once each of them would wait for the others while its own time runs out.

CI runs the gate in two halves side by side: `tools/gate.sh 1/2` is `unused-code`, which takes as long
as all others, and `2/2` is all others.

`tools/selftest.sh` seeds one mistake for each kind of finding and expects the gate to refuse it.
With `1/2` or `2/2` it runs every second case. CI runs both halves side by side, and only when
something changes that the gate is made of. The gate of a pull request runs the tools of that pull
request, so a person looks at every change to `tools/`, `.githooks/`, `.github/` and the
configuration of the tools.

After a merge, the checks on `main` run again only when its files are not exactly those with which the
pull request has passed.

## Tests

A test that checks an acceptance criterion starts the name of its function with the reference of that
criterion, so `reqseq evidence enrich-junit` finds the requirement:

```swift
@Test
func `[SR-b2fd07b05821/AK-xfw5] overlapping events count once`() { … }
```

A test that looks at a whole way or at many days computes each reading and each picture only once,
takes steps as wide as its limit allows and stays below 1.5 s, so that all tests of
`Packages/HoursScreen` take less than a minute one after the other.

The tests of `Packages/HoursDevice` create events of EventKit only in memory. They never look for
events, save one or ask for the calendar access, so the calendars of the computer stay untouched. In
the folder of the package they also run in the simulator:

```sh
xcodebuild test -scheme HoursDevice -destination 'platform=iOS Simulator,name=iPhone 17'
```

The result of a UI test holds only a name of letters and digits. So a UI test ends its name with the
reference, without the signs in it, as in `testStartSR09f5de7985f6AKwpxd`. ReqSeq finds it there with
`--name-pattern '{prefix}{id}AK{ak}'`. What needs fingers or the home button lies in a file whose name
ends with `+iOS`, which is not built for the Mac, and what needs a pointer or keys in one with `+Mac`. Those
that go by Tab need keyboard navigation to be on in System Settings. The gate builds the UI tests but does
not run them, as they need a simulator. In `App/`:

```sh
xcodebuild test -scheme CalendarHours -destination 'platform=iOS Simulator,name=iPhone 17'
```

## Evidence

The command runs the tests of all packages and the UI tests and writes what they show into a new file
in `spec/evidence`. From there, ReqSeq knows which requirements are verified:

```sh
tools/evidence.sh
.tools/bin/node .tools/bin/reqseq evidence degree --workspace spec
```

It tests a copy of the last commit, which the file names, and refuses changes that are not committed.
A UI test that fails stands in the file as well, and then the command fails. A run that skipped a test
or that Xcode did not finish writes no file. The UI tests run on the iPhone 17 of the simulator, or on
the one whose name follows the command, and then on the Mac itself, which they keep busy: nobody can use it
meanwhile, and keyboard navigation has to be on in System Settings. Files of earlier runs stay as they are.

Evidence is recorded once before each release, not with every change. After a change to a requirement,
its earlier results no longer count: ReqSeq warns, the gate lets that pass, and `tools/release.sh`
uploads nothing until a new run is in the repository. Neither of them sees that only the code has
changed since the last run. Which test is evidence for a criterion stands in `architecture.md`, “Tests
and evidence”.

## Look at the app on a Mac of GitHub

The gate builds the app for the Mac but does not start it, and nothing else here runs it on the system
that it needs. A push to a branch below `mac/` starts `tools/mac.sh` on a Mac of GitHub with macOS 27:

```sh
git push origin HEAD:mac/<name>
```

Beside it run the whole gate, with the parts that Linux leaves out, and `tools/evidence.sh`. The log has the
file of the evidence as packed text between `evidence-begin` and `evidence-end`.

`tools/mac.sh` builds the app with the newest Xcode there, takes pictures of its window with invented
calendars and runs the UI tests. The commit is signed for that machine alone, so the app has neither its group
nor its store in iCloud there. A warning does not end the build, because that Xcode can be another one than
the pinned one. Each part has a time limit, and the next one runs even after a failure. When the system does
not let a script use the menus and keys of the app, the pictures show the whole screen, and those of the UI
tests stand in for the rest. Everything that it finds stands in the log, the pictures as text between
`picture-begin` and `picture-end`.

## Start with invented calendars

A debug build takes options at its start. `-invented 2027-01-13` shows invented calendars in which it
stays noon of that day, so no real event gets into a picture and the week is always the same. With a
day that cannot be read it is noon of today, still with invented calendars:

```sh
xcrun simctl launch booted com.thomasbirkmaier.calendar-hours -invented 2027-01-13
```

With `-access denied` or `-access undecided` the calendars are out of reach. With `-settings empty`
nothing is set yet, as at the first start, and with `-settings missing` the vacation lies in a calendar
that is not there any more.

`TAKES_START_OPTIONS` in `App/Config/Debug.xcconfig` allows these options. In every other build the key in the
`Info.plist` stays empty. The check `app` looks for it in the app for the Mac that the user gets and
in the settings of the one for the iPhone.

With `-measure YES` the app writes to the log how long a touch takes to be reported and drawn, and for
each movement the refreshes of the display, those that are missing, those without a drawing, and the
time that a drawing takes. On an iPhone that is connected:

```sh
xcrun devicectl device process launch --console --device <name> \
  --environment-variables '{"OS_ACTIVITY_DT_MODE": "YES"}' \
  <identifier of the app> -invented 2027-01-13 -measure YES
```

A simulator says nothing about these times. Whether the display shows each frame in time, only the
template Animation Hitches of Instruments can tell.

## The homepage

`site/` holds exactly the files that visitors get, without a build: two pages, their styles, one
script and the pictures. The comment at the top of `site/js/page.js` tells its idea.

No merge puts the page online, because it tells of the app that people can get, and the main branch
is ahead of that. When a release is out, somebody starts the workflow `Site` on the main branch:

```sh
gh workflow run site.yml
```

It delivers `site/` as https://thomasbirkmaier.github.io/calendar-hours/. Pages has to be on before, in the
settings of the repository, with GitHub Actions as its source.

The page promises to load nothing from other hosts and to set no cookies, and the check `site` holds
it to that. Each page also carries a policy with which the browser refuses other hosts, scripts inside
the page and fonts. `privacy.html` tells what the app reads, stores and sends. It changes together with
the app, and so does the date at its foot. The app leads to it with `PrivacyPolicy` in
`App/Config/App-Info.plist`, and App Store Connect has the same address.

After a change, try it in a browser. This needs Node with Playwright and its Chromium:

```sh
tools/site/check.sh
```

The pictures of the app are in `docs/app`, taken with invented calendars on an iPhone 16 Pro Max and
stored without loss. `tools/site/pictures.json` says which piece of each one the page shows. The command
makes them all anew, with the one that a link to the page shows. It also needs Python with Pillow. With
names such as `settings` it makes only these:

```sh
tools/site/pictures.sh
```

The Lock Screen is still a drawing after [the design of the widgets](design/widgets.md), because
`docs/app/widget-lock-{light,dark}.webp` is missing. A picture whose file is missing stays as it is.

While the hand moves the glass, the head of the app is text that lies exactly on its picture. So
with another layout of the app the places in the page change too, all of them in points of its
screen, below the 69 of the status bar:

- `LINE`, `SHARE`, `RULE` and `GATE` in `site/js/page.js`
- in `site/css/page.css` the block "the app", the fields that can be touched and, for a wide window,
  the two hairlines at 242.67 and 737
- `--y`, `--s` and `data-wide`, the width of a text, in `site/index.html`

With other figures, the events, the texts of the pictures (`alt`) and `span` in `page.js` change.

`README.md` shows the same page: the glass while it runs over the week, and the app with a number open.
After a change to the page or its pictures, this makes its pictures in `docs/readme` anew:

```sh
tools/site/readme.sh
```

## Release

This is the way of the app to TestFlight. A release on GitHub, with its tag and its notes, is described in
[releases](releases/README.md).

The command makes the app for the iPhone and the Mac from the newest state of the main branch, signed
for TestFlight, and leaves both in `App/.build/release`. It uploads them only with `--upload`. An
upload that fails does not stop the other one. To repeat only the failed one, name its system at the
end: `tools/release.sh --upload macOS`.

```sh
tools/release.sh --upload
```

It refuses a state that GitHub has not passed and runs the gate again. The last self-test on the main
branch must have passed, too, even if it ran on an earlier commit. An upload is refused while a
requirement has failed or outdated evidence. Without any evidence TestFlight still takes the build,
while the App Store will need some. The App Store gets the very build that the testers have tried: after the
upload, somebody chooses it by hand in App Store Connect, and until then only the own team has it.

The number of the build is the count of commits on the main branch: it grows with each change, needs
no memory, and tells which state a build holds. The version for users stands in
`App/Config/Project.xcconfig`.

`PrivacyPolicy` in `App/Config/App-Info.plist` is the address of the privacy policy, the same as in App
Store Connect. If it were empty, “Privacy policy” would open nothing, so an upload is refused then.

`App/Config/Mac.entitlements` holds all rights of the app on a Mac. The script gives them to the app
itself, because Xcode does so only for a Mac that is registered at Apple.

The Mac needs `gh`, signed in to GitHub, and a key for App Store Connect as
`~/.appstoreconnect/private_keys/AuthKey_<ID of the key>.p8`. The environment names its
`ASC_KEY_ID` and `ASC_ISSUER_ID`, or a file `~/.appstoreconnect/<name>.env` does, with a line for
each. None of this ever belongs in the repository.

`App/CalendarHours/AppIcon.icon` is the icon of the app for all sizes and looks, a document of Icon
Composer.

## Raise a version

Change the version file or the line in `tools/pins.txt`, with the checksum of the new archive. Then
run `tools/install.sh` and `tools/selftest.sh`.
