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

refuses network "calls that open a connection" $'Seed.swift:1\nSeed.swift:2\nSeed.swift:3' \
  "${SOURCE}" <<'SWIFT'
let session = URLSession.shared
let page = "https://example.org"
let end = socket(AF_INET, SOCK_STREAM, 0)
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
  change_manifest 'package.dependencies = [.package(url: "https://example.org/seed", exact: "1.0.0")]'
  change_manifest 'package.targets.append(.binaryTarget(name: "Seed", path: "Seed.xcframework"))'
  awk '{ print } /"packages": \[/ {
    print "{ \"kind\": \"remote\", \"repository\": \"https://example.org/app\" },"
  }' "${project}" >seed.xcproj
  mv seed.xcproj "${project}"
}
refuses_after imports "software of third parties" "https://example.org/seed
https://example.org/app
no folder Packages/HoursCore/Sources/Seed" add_foreign_packages

refuses suppressions "conditions outside of their folder" $'Seed.swift:1\nSeed.swift:3' \
  "${READER}" <<'SWIFT'
#if os(macOS)
    let seed = 1
#elseif canImport(UIKit)
    let seed = 2
#endif
SWIFT
refuses suppressions "a condition that no build of the gate meets" $'Seed.swift:1\nSeed.swift:3' \
  "${PLATFORM}" <<'SWIFT'
#if !DEBUG
#endif
#if os(iOS) && RELEASE
#endif
SWIFT
refuses suppressions "UI tests that are switched off" $'SeedTests.swift:2\nSeedTests.swift:3' \
  "${UI_TEST}" <<'SWIFT'
import XCTest
func skip() throws { throw XCTSkip("flaky") }
func expect() { XCTExpectFailure("flaky") }
SWIFT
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
refuses app "a declaration that nothing uses" "unused_declaration" "${APP}" <<'SWIFT'
func seed() {}
SWIFT
leave_package_out_of_app() {
  cp -R Packages/HoursCore Packages/Extra
  sed 's/APPLE_ONLY="/&Extra /' tools/packages/list.sh >seed.sh
  mv seed.sh tools/packages/list.sh
}
refuses_after app "a package for Apple that the app does not contain" "does not contain Extra" \
  leave_package_out_of_app
refuses app "a project that Xcode would write in another way" "write the project in Xcode's form" \
  App/CalendarHours.xcodeproj/project.xcproj <<<""
