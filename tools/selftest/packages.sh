# shellcheck shell=bash
# The mistakes in a package that the checks have to refuse. Sourced by selftest.sh.
: "${SOURCE:?selftest.sh is not loaded}" "${TEST:?}" "${SYSTEM:?}"

MANIFEST=Packages/HoursCore/Package.swift

# Puts a line into the manifest, in front of the strict settings.
change_manifest() {
  awk -v line="$1" '/^for target in/ { print line } { print }' "${MANIFEST}" >seed.swift
  mv seed.swift "${MANIFEST}"
}

refuses manifests "a manifest without the strict settings" "does not end with" \
  "${MANIFEST}" <<'SWIFT'
package.targets.removeAll { $0.name == "Seed" }
SWIFT
add_version() {
  cp "${MANIFEST}" Packages/HoursCore/Package@swift-6.4.swift
}
refuses_after manifests "a manifest for one version of Swift" "Package@swift-6.4.swift" add_version
add_unsafe_flags() {
  change_manifest 'package.targets.first?.cSettings = [.unsafeFlags(["-w"])]'
}
refuses_after manifests "unsafe flags" "uses unsafe flags" add_unsafe_flags
rename_package() {
  mv Packages/HoursCore Packages/HoursText
}
refuses_after manifests "a listed package that is gone" "names HoursCore, but" rename_package
move_package() {
  mv Packages/HoursCore "Packages/Hours Core"
}
refuses_after manifests "a package with a space in its name" "Packages/Hours Core" move_package
UNCHECKED="App/Seed.swift
Packages/HoursCore/Extra/Seed.swift
Packages/HoursCore/Sources/Seed.swift
Packages/HoursCore/Sources/HoursCore/seed.c"
add_unchecked_code() {
  local file
  while IFS= read -r file; do append "${file}" ""; done <<<"${UNCHECKED}"
}
refuses_after manifests "code that nothing checks" "${UNCHECKED}" add_unchecked_code
add_harmless_code() {
  append Packages/HoursCore/DerivedData/Seed.swift "enum Seed {}"
  change_manifest "// Without unsafeFlags, which no package may use."
}
accepts_after manifests "products of a build and a comment" "" add_harmless_code

refuses unused-code "a declaration that nothing uses" "unused_declaration" "${SOURCE}" <<'SWIFT'
func seed() {}
SWIFT
leave_file_out() {
  append "${SOURCE}" "func seed() {}"
  change_manifest 'package.targets.first?.exclude = ["Seed.swift"]'
}
refuses_after unused-code "a file that the build does not compile" "names a compiler call for" \
  leave_file_out

refuses packages "a warning of the compiler" "'unused' was never used" "${SOURCE}" <<'SWIFT'
func seed() { let unused = 1 }
SWIFT
refuses packages "a warning of SwiftPM" "which are unhandled" \
  Packages/HoursCore/Sources/HoursCore/Seed.txt <<<"Seed"

add_dependency() {
  change_manifest 'package.dependencies = [.package(url: "file:///seed", branch: "main")]'
}
refuses_after packages "a dependency without a fixed version" "a resolved file is required" \
  add_dependency

# The first package in the order of the names, so the check stops at it.
add_failing_package() {
  cp -R Packages/HoursCore Packages/Extra
  append Packages/Extra/Tests/HoursCoreTests/SeedTests.swift 'import Testing
@Test func seed() { #expect(Bool(false)) }'
}
refuses_after packages "a failing test in a package that no list names" \
  $'Packages/Extra\nExpectation failed' add_failing_package
refuses packages "a test that fails in one time zone" "tests in Europe/Berlin
tests in America/Los_Angeles
tests in Pacific/Auckland
Expectation failed" "${TEST}" <<'SWIFT'
import Foundation
import Testing
@Test func seed() { #expect(TimeZone.current.secondsFromGMT() < 11 * 3_600) }
SWIFT
refuses packages "an issue that counts as a warning" "recorded a warning" "${TEST}" <<'SWIFT'
import Testing
@Test func seed() { if Int("1") != 99 { Issue.record("wrong", severity: .warning) } }
SWIFT
refuses packages "a test without cases" $'skipped tests\nseed(_:)' "${TEST}" <<'SWIFT'
import Testing
@Test(arguments: [1].filter { $0 > 1 }) func seed(_ number: Int) { #expect(number > 1) }
SWIFT
refuses packages "a test that the build leaves out" "tests, but" "${TEST}" <<'SWIFT'
import Testing
#if os(Windows)
@Test func seed() { #expect(Bool(false)) }
#endif
SWIFT
refuses packages "expectations that never run" "expectation at ${TEST}:4
expectation at ${TEST}:6
expectation at ${TEST}:7
leave out the code at ${TEST}:8
expectation at ${TEST}:12
expectation at ${TEST}:14" "${TEST}" <<'SWIFT'
import Foundation
import Testing
@Test func value() async {
    if let number = Int("x") { #expect(number == 99) }
    #expect(Int("x") == nil)
    if TimeZone.current.identifier == "Pacific/Auckland" { #expect(Int("x") == nil) }
    if let number = Int("x") { await confirmation { confirm in confirm(count: number) } }
    #if os(Windows)
        #expect(Bool(false))
    #endif
    guard let number = Int("x") else { return }
    #expect(number == 99)
}
func forgotten() { #expect(Bool(false)) }
SWIFT

add_uncovered_code() {
  append "${SOURCE}" 'public func seed() -> Int { 1 }'
  append Packages/HoursCore/Sources/HoursCore/Windows.swift '#if os(Windows)
public func seed() -> Int { 1 }
#endif'
  append Packages/HoursCore/Sources/HoursExport/Export.swift 'public enum Export {}'
  change_manifest 'package.targets.append(.target(name: "HoursExport"))'
}
refuses_after packages "code that no test runs" "no test runs ${SOURCE}:1
leave out the code at Packages/HoursCore/Sources/HoursCore/Windows.swift:1
does not name Packages/HoursCore/Sources/HoursExport/Export.swift" add_uncovered_code
add_code_without_functions() {
  append Packages/HoursCore/Sources/HoursCore/Shape.swift 'public enum Shape { case round }'
  append Packages/HoursCore/Sources/HoursCore/Clock.swift \
    'public protocol Clock { var value: Int { mutating get } }'
  append "${TEST}" 'import Testing
@Suite("What @Test does") struct SeedTests {
    @Test func seed() { #expect(Bool(true)) }
}'
}
accepts_after packages "files without a function that could run" "" add_code_without_functions
refuses packages "a test for a missing acceptance criterion" "evidence.unknown-element" \
  "${TEST}" <<'SWIFT'
import Testing
@Test func `[SR-000000000000/AK-0000] seed`() { #expect(Bool(true)) }
SWIFT

leave_package_out() {
  local list=tools/packages/list.sh
  sed 's/APPLE_ONLY="/&HoursCore /' "${list}" >seed.sh
  mv seed.sh "${list}"
}
if [[ "${SYSTEM}" != Darwin ]]; then
  accepts_after gate "a package for the Mac, by name" "✓ packages (skipped here: HoursCore" \
    leave_package_out
fi
