# Development

## Set up

Needs Xcode in the version of `.xcode-version`. On Linux, the Swift toolchain in the version of
`.swift-version` is enough for `Packages/HoursCore`; the gate leaves out the other packages there.

```sh
tools/install.sh   # the pinned tools, into .tools/, and the Git hooks
tools/gate.sh      # all checks
tools/format.sh    # lays out all Swift files
```

## The gate

A change is added only when `tools/gate.sh` passes. The hooks run it too: the checks without a build
before each commit, all of them before each push.

| Check | Makes sure that |
| --- | --- |
| `toolchain` | the compiler is the pinned one |
| `format` | every Swift file has the layout of swift-format |
| `lint` | every Swift file passes all SwiftLint rules except those that `.swiftlint.yml` names with a reason |
| `suppressions` | nothing switches a finding off or aborts the app |
| `assertions` | every test expects something |
| `sizes` | no file has more than 300 lines |
| `packages` | the packages build without a warning and without unused code, pass their tests in three time zones, and tests run every line of `HoursCore` |
| `requirements` | `spec/` and `reqseq-practices/` are consistent |
| `scripts` | every shell script passes ShellCheck |
| `workflows` | every workflow is valid and safe |
| `secrets` | neither the files nor the history hold a credential |

`tools/selftest.sh` seeds one mistake for each kind of finding and expects the gate to refuse it.

## Tests

A test that checks an acceptance criterion starts its name with the reference of that criterion, so
`reqseq evidence enrich-junit` finds the requirement:

```swift
@Test
func `[SR-b2fd07b05821/AK-xfw5] overlapping events count once`() { … }
```

The tests of `Packages/HoursDevice` create events of EventKit only in memory. They never look for
events, save one or ask for the calendar access, so the calendars of the computer stay untouched. In
the folder of the package they also run in the simulator:

```sh
xcodebuild test -scheme HoursDevice -destination 'platform=iOS Simulator,name=iPhone 17'
```

## Raise a version

Change the version file or the line in `tools/pins.txt`, with the checksum of the new archive, and
run `tools/selftest.sh`.
