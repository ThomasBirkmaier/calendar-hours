# Development

## Set up

Needs Xcode in the version of `.xcode-version`. On Linux, the Swift toolchain in the version of
`.swift-version` is enough for every package that does not need Apple frameworks.

```sh
tools/install.sh   # the pinned tools, into .tools/, and the Git hooks
tools/gate.sh      # all checks
tools/format.sh    # lays out all Swift files
```

## The gate

A change is added only when `tools/gate.sh` passes. The hooks run it too: before a commit, the
checks without a build (`tools/gate.sh --without-build`) on what is staged; before a push of new
commits, all checks. For such a push, the branch is checked out and holds no uncommitted change.

| Check | Makes sure that |
| --- | --- |
| `toolchain` | the compiler is the pinned one, and the installed tools are those of `tools/pins.txt` |
| `format` | every Swift file has the layout of swift-format |
| `lint` | every Swift file passes all SwiftLint rules except those that `.swiftlint.yml` names with a reason, and holds no debug output |
| `suppressions` | no comment and no further configuration file switches a finding off, nothing switches a test off or hides its issues, no test drops a task, and no Swift code aborts the app |
| `assertions` | every test holds an `#expect`, a `#require` or a `confirmation` of its own, and names a criterion in the form below |
| `conflicts` | no file holds the marks of a conflict that nobody solved |
| `sizes` | no text file has more than 300 lines, except those that SwiftPM, Xcode and ReqSeq write |
| `manifests` | every package has the strict settings for all targets, and all code is Swift in `Sources/<module>/` or `Tests/<module>/` of a package |
| `packages` | the packages build without a warning, with the versions in `Package.resolved`, and pass their tests in three time zones; in each zone, every test runs and evaluates all its expectations, and the tests run every line of the functions of each package in `FULLY_COVERED` in `tools/packages/list.sh` |
| `unused-code` | the sources of a package use every import and every declaration that is not public, tests not counted |
| `requirements` | `spec/` and `reqseq-practices/` are free of errors and warnings, except for relations to an element that changed since |
| `scripts` | every shell script passes ShellCheck, known by `.sh` or by its first line |
| `workflows` | every workflow is valid and safe, and no action hides steps from this check |
| `secrets` | neither the files, staged or not, nor the history with the messages of its commits and tags hold a credential |

The coverage does not measure the initial values of constants and the default values of parameters.
`#if` is refused in tests and in the packages in `FULLY_COVERED`, because no build compiles all the
code around it.

A package that needs Apple frameworks stands in `APPLE_ONLY` in `tools/packages/list.sh`. Only a Mac
builds it; elsewhere the gate names it as skipped, and CI does not build it at all.

`tools/selftest.sh` seeds one mistake for each kind of finding and expects the gate to refuse it.
The gate of a pull request runs the tools of that pull request, so a person looks at every change to
`tools/`, `.githooks/`, `.github/` and the configuration of the tools.

## Tests

A test that checks an acceptance criterion starts the name of its function with the reference of that
criterion, so `reqseq evidence enrich-junit` finds the requirement:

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

Change the version file or the line in `tools/pins.txt`, with the checksum of the new archive. Then
run `tools/install.sh` and `tools/selftest.sh`.
