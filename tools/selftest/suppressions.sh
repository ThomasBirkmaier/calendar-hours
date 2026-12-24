# shellcheck shell=bash
# The ways to hide a finding that the check has to refuse. Sourced by selftest.sh.
: "${SOURCE:?selftest.sh is not loaded}" "${TEST:?}"

# These words stand apart from the names of their tools, or the check would refuse this file.
off=disable
ignore=ignore
allow=allow

refuses suppressions "a switched-off linter" "Seed.swift:1: // swiftlint" "${SOURCE}" <<'SWIFT'
// swiftlint:disable:next force_unwrapping
SWIFT
refuses suppressions "a warning that no longer counts" "Seed.swift:1: @diagnose" \
  "${SOURCE}" <<'SWIFT'
@diagnose(DeprecatedDeclaration, as: ignored, reason: "seed") func seed() {}
SWIFT
refuses suppressions "calls that end the app" \
  $'Seed.swift:1: func\nSeed.swift:2: func\nSeed.swift:3: func\nSeed.swift:4: func
Seed.swift:5: func' "${SOURCE}" <<'SWIFT'
func first() { abort() }
func second() { exit(0) }
func third() { Foundation.exit(0) }
func fourth() { assert(false) }
func fifth(_ value: Int?) -> Int { unsafe value.unsafelyUnwrapped }
SWIFT
refuses suppressions "a comment for ShellCheck" "tools/seed.sh:1" tools/seed.sh \
  <<<"# shellcheck ${off}=all"
refuses suppressions "a comment for zizmor" "seed.yml:1" .github/workflows/seed.yml \
  <<<"on: push # zizmor: ${ignore}[excessive-permissions]"
refuses suppressions "a comment for gitleaks" "seed.txt:1: a comment" seed.txt <<<"# gitleaks:${allow}"

refuses suppressions "tests that are switched off" \
  $'SeedTests.swift:2\nSeedTests.swift:3\nSeedTests.swift:4\nSeedTests.swift:5
SeedTests.swift:6\nSeedTests.swift:7\nSeedTests.swift:8\nSeedTests.swift:9' \
  "${TEST}" <<'SWIFT'
import Testing
@Test(.disabled("flaky")) func first() { #expect(Bool(false)) }
@Test(.enabled(if: false)) func second() { #expect(Bool(false)) }
@Test func third() { withKnownIssue { #expect(Bool(false)) } }
@Test func fourth() throws { try Test.cancel("flaky") }
@Test(.filterIssues { _ in false }) func fifth() { #expect(Bool(false)) }
@Test(.compactMapIssues { _ in nil }) func sixth() { #expect(Bool(false)) }
@Test func seventh() { Task { #expect(Bool(false)) } }
@Test func eighth() { _ = Task.detached(priority: .low) { #expect(Bool(false)) } }
SWIFT
refuses suppressions "a test that the gate does not run" "SeedTests.swift:1" "${TEST}" <<'SWIFT'
import XCTest
SWIFT

add_configurations() {
  local file
  for file in .gitleaks.toml .gitleaksignore .shellcheckrc .github/zizmor.yml \
    .github/actionlint.yaml Packages/HoursCore/Sources/.swiftlint.yml \
    Packages/HoursCore/Sources/.swift-format; do
    append "${file}" "seed: true"
  done
}
refuses_after suppressions "more files that set tools up" ".gitleaks.toml
.gitleaksignore
.shellcheckrc
.github/zizmor.yml
.github/actionlint.yaml
Packages/HoursCore/Sources/.swiftlint.yml
Packages/HoursCore/Sources/.swift-format" add_configurations

add_disabled_button() {
  append Packages/HoursUI/Sources/HoursUI/Seed.swift 'import SwiftUI
let seed = Button("Save") {}.disabled(true) // not an exit (yet)'
}
accepts_after suppressions "a button that is switched off" "" add_disabled_button
accepts suppressions "words that only look like a switched-off test" "${TEST}" <<'SWIFT'
import Testing
@Test
func `a word such as withKnownIssue`() async {
    let task = Task { "Give it a try! Merry Christmas!" }
    #expect(await task.value.isEmpty == false)
    #expect(Sync() == .disabled(reason: "No account"))
}
SWIFT

delete_files() {
  find Packages/HoursCore -name '*.swift' -exec rm {} +
}
accepts_after suppressions "deleted files that are not staged" "" delete_files
