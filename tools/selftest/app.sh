# shellcheck shell=bash
# The mistakes in the app and in what the code reaches out for. Sourced by selftest.sh.
: "${SOURCE:?selftest.sh is not loaded}" "${SYSTEM:?}"

APP=App/CalendarHours/CalendarHoursApp.swift
UI_TEST=App/CalendarHoursUITests/SeedTests.swift
PLATFORM=Packages/HoursUI/Sources/HoursUI/Platform/Seed.swift
READER=Packages/HoursDevice/Sources/HoursDevice/EventKit/Seed.swift

refuses calendar-writes "calls that change a calendar" $'Seed.swift:3
Seed.swift:4\nSeed.swift:8\nSeed.swift:9' "${READER}" <<'SWIFT'
import EventKit
func seed(_ store: EKEventStore, _ event: EKEvent) throws {
    try store.save(event, span: .thisEvent)
    let end = store.commit // not called here
}
extension EKEventStore {
    func seed(_ calendar: EKCalendar) throws {
        try removeCalendar(calendar, commit: true)
        try `remove`(EKEvent(eventStore: self), span: .thisEvent)
    }
}
SWIFT
refuses calendar-writes "the views that change a calendar" "Seed.swift:1" "${READER}" <<'SWIFT'
import EventKitUI
SWIFT
refuses calendar-writes "a question for the right to add events" "App.xcconfig" \
  App/Config/App.xcconfig <<<"INFOPLIST_KEY_NSCalendarsWriteOnlyAccessUsageDescription = Seed"
accepts calendar-writes "the same names in a file without calendars" "${SOURCE}" <<'SWIFT'
func seed(_ days: inout Set<Int>) { days.remove(1) } // import EventKit
SWIFT

refuses network "calls that open a connection" $'Seed.swift:1\nSeed.swift:2\nSeed.swift:3
Seed.swift:4' "${SOURCE}" <<'SWIFT'
let session = URLSession.shared
let page = "https://example.org"
let end = socket(AF_INET, SOCK_STREAM, 0)
components.scheme = "https"
SWIFT
refuses network "the right to open a connection" "App.xcconfig" App/Config/App.xcconfig \
  <<<"ENABLE_OUTGOING_NETWORK_CONNECTIONS = YES"

refuses imports "a package that the target does not declare" "Seed.swift imports HoursDevice" \
  "${SOURCE}" <<'SWIFT'
import HoursDevice
SWIFT
refuses imports "frameworks that nobody has looked at" $'Seed.swift imports Network
Seed.swift imports CFNetwork\nSeed.swift imports WebKit' "${SOURCE}" <<'SWIFT'
public import Network
@preconcurrency import class CFNetwork.CFHTTPMessage
import `WebKit`
SWIFT
refuses imports "a package that the app does not link" "CalendarHoursApp.swift imports HoursCore" \
  "${APP}" <<<"import HoursCore"
add_foreign_packages() {
  local project=App/CalendarHours.xcodeproj/project.xcproj
  change_manifest 'package.dependencies = [.package(path: "../../../Seed")]'
  change_manifest 'package.dependencies += [.package(url: "https://example.org/seed", from: "1.0.0")]'
  awk '{ print } /"packages": \[/ {
    print "{ \"kind\": \"remote\", \"repository\": \"https://example.org/app\" },"
    print "{ \"kind\": \"local\", \"path\": \"../../outside\" },"
  }' "${project}" >seed.xcproj
  mv seed.xcproj "${project}"
}
refuses_after imports "software from outside" "/Seed
https://example.org/seed
https://example.org/app
../../outside" add_foreign_packages

refuses suppressions "conditions outside of their folder" $'Seed.swift:1\nSeed.swift:3' \
  "${READER}" <<'SWIFT'
#if os(macOS)
    let seed = 1
#elseif canImport(UIKit)
    let seed = 2
#endif
SWIFT
refuses suppressions "conditions that no build of the gate meets" $'Seed.swift:1\nSeed.swift:3
Seed.swift:6\nSeed.swift:9' "${PLATFORM}" <<'SWIFT'
#if !DEBUG
#endif
#if RELEASE && os(iOS)
#endif
#if os(iOS)
#elseif os(macOS)
#endif
#if os(iOS)
    #if os(macOS)
    #endif
#endif
SWIFT
accepts suppressions "a condition that asks for the system" "${PLATFORM}" <<'SWIFT'
#if os(iOS)
#else
#endif
#if os(macOS) // the window
#endif
SWIFT
refuses suppressions "UI tests that are switched off" $'SeedTests.swift:2\nSeedTests.swift:3' \
  "${UI_TEST}" <<'SWIFT'
import XCTest
func skip() throws { throw XCTSkip("flaky") }
func expect() { XCTExpectFailure("flaky") }
SWIFT
leave_tests_out() {
  local scheme=App/CalendarHours.xcodeproj/xcshareddata/xcschemes/CalendarHours.xcscheme
  sed 's/skipped = "NO"/skipped = "YES"/' "${scheme}" >seed.xcscheme
  mv seed.xcscheme "${scheme}"
  append App/Seed.xctestplan "{}"
}
refuses_after suppressions "a scheme that leaves tests out" $'CalendarHours.xcscheme:
App/Seed.xctestplan' leave_tests_out
refuses assertions "a UI test with another name for Objective-C" "SeedTests.swift:3" \
  "${UI_TEST}" <<'SWIFT'
import XCTest
final class SeedTests: XCTestCase {
    @objc(testSeed)
    func `[SR-b2fd07b05821/AK-xfw5] seed`() {}
}
SWIFT
refuses assertions "a reference in a UI test that its result does not hold" \
  "SeedTests.swift:4: the name of the function does not end with SR<id>AK<key>" \
  "${UI_TEST}" <<'SWIFT'
import XCTest
final class SeedTests: XCTestCase {
    @objc(testSeed)
    func `[SR-b2fd07b05821/AK-xfw5] seed`() { XCTAssertTrue(true) }
}
SWIFT
refuses assertions "a UI test that names a requirement without its criterion" \
  "SeedTests.swift:3: the name of the function does not end with SR<id>AK<key>" \
  "${UI_TEST}" <<'SWIFT'
import XCTest
final class SeedTests: XCTestCase {
    func testSeedSRb2fd07b05821xfw5() { XCTAssertTrue(true) }
}
SWIFT
refuses assertions "a UI test that names a criterion with underscores" \
  "SeedTests.swift:3: the name of the function does not end with SR<id>AK<key>" \
  "${UI_TEST}" <<'SWIFT'
import XCTest
final class SeedTests: XCTestCase {
    func testSeed_SR_b2fd07b05821_AK_xfw5() { XCTAssertTrue(true) }
}
SWIFT
accepts assertions "a UI test that names two criteria" "${UI_TEST}" <<'SWIFT'
import XCTest
final class SeedTests: XCTestCase {
    func testSeedSRb2fd07b05821AKxfw5SRb2fd07b05821AKwpxd() { XCTAssertTrue(true) }
}
SWIFT
accepts assertions "a UI test that lets the system judge" "${UI_TEST}" <<'SWIFT'
import XCTest
final class SeedTests: XCTestCase {
    func testSeed() throws {
        try XCUIApplication().performAccessibilityAudit()
    }
}
SWIFT
add_setting_to_project() {
  local project=App/CalendarHours.xcodeproj/project.xcproj
  awk '{ print } /"targets": \[/ {
    print "{ \"build-settings\": { \"SWIFT_STRICT_MEMORY_SAFETY\": \"NO\" } },"
  }' "${project}" >seed.xcproj
  mv seed.xcproj "${project}"
}
refuses_after manifests "a setting in the project of the app" "holds settings" add_setting_to_project
refuses assertions "a UI test without an expectation" "SeedTests.swift:4" "${UI_TEST}" <<'SWIFT'
import XCTest
final class SeedTests: XCTestCase {
    @MainActor
    func testSeed() {
        XCUIApplication().launch()
        if Int("x") == 1 { XCTFail("wrong") }
    }

    private func check(_ value: Int) {
        XCTAssertEqual(value, 1)
    }
}
SWIFT

# Everything from here on needs Xcode.
[[ "${SYSTEM}" == Darwin ]] || return 0

refuses app "a mistake that only the build for the iPhone meets" "Platform/Seed.swift:2" \
  "${PLATFORM}" <<'SWIFT'
#if os(iOS)
    let seed: Int = "seed"
#endif
SWIFT
refuses app "a warning of Xcode" "Traditional headermap style" App/Config/App.xcconfig \
  <<<"ALWAYS_SEARCH_USER_PATHS = YES"
refuses app "a target without a strict setting" "Widgets for iOS is built without -strict-memory" \
  App/Config/Widgets.xcconfig <<<"SWIFT_STRICT_MEMORY_SAFETY = NO"
refuses app "a strict setting that only the build for the user lacks" \
  "for macOS is built without -strict-memory" App/Config/Release.xcconfig \
  <<<"SWIFT_STRICT_MEMORY_SAFETY = NO"
refuses app "an app for the user that takes options at its start" "takes options at its start" \
  App/Config/Release.xcconfig <<<"TAKES_START_OPTIONS = YES"
refuses app "an app for the iPhone of the user that takes options at its start" \
  "takes options at its start" \
  App/Config/Release.xcconfig <<<"TAKES_START_OPTIONS[sdk=iphone*] = YES"
refuses app "a declaration that nothing uses" "unused_declaration" "${APP}" <<'SWIFT'
func seed() {}
SWIFT
refuses app "a declaration for the iPhone that nothing uses" "unused_declaration" \
  "${PLATFORM}" <<'SWIFT'
#if os(iOS)
    func seed() {}
#endif
SWIFT
refuses app "a declaration for the UI tests of the Mac that nothing uses" "unused_declaration" \
  "${UI_TEST%.swift}+Mac.swift" <<'SWIFT'
func seed() {}
SWIFT
leave_package_out_of_app() {
  cp -R Packages/HoursCore Packages/Extra
  sed 's/APPLE_ONLY="/&Extra /' tools/packages/list.sh >seed.sh
  mv seed.sh tools/packages/list.sh
}
refuses_after "gate app" "a package for Apple that the app does not contain" "does not contain Extra" \
  leave_package_out_of_app
refuses app "a project that Xcode would write in another way" "write the project in Xcode's form" \
  App/CalendarHours.xcodeproj/project.xcproj <<<""
