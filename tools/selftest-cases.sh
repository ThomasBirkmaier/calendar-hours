# shellcheck shell=bash
# The mistakes that the checks have to refuse. Sourced by selftest.sh.
: "${SOURCE:?selftest.sh is not loaded}" "${TEST:?}"

refuses format "two statements in one line" "DoNotUseSemicolons" "${SOURCE}" <<'SWIFT'
let first = 1; let second = 2
SWIFT
refuses lint "a public type without a doc comment" "missing_docs" "${SOURCE}" <<'SWIFT'
public struct Seed {}
SWIFT
refuses lint "a force unwrap" "force_unwrapping" "${SOURCE}" <<'SWIFT'
func seed(_ value: Int?) -> Int { value! }
SWIFT
refuses suppressions "a switched-off linter" "Seed.swift:1: // swiftlint" "${SOURCE}" <<'SWIFT'
// swiftlint:disable:next force_unwrapping
SWIFT
refuses suppressions "a warning that no longer counts" "Seed.swift:1: @diagnose" \
  "${SOURCE}" <<'SWIFT'
@diagnose(DeprecatedDeclaration, as: ignored, reason: "seed") func seed() {}
SWIFT
refuses assertions "a test without an expectation" "SeedTests.swift:1" "${TEST}" <<'SWIFT'
@Test func empty() { _ = 1 } // #expect
SWIFT
refuses scripts "an unquoted variable" "SC2086" tools/seed.sh <<'SH'
#!/usr/bin/env bash
echo $1
SH
refuses workflows "an unpinned action with every right" "unpinned-uses" \
  .github/workflows/seed.yml <<'YML'
on: push
jobs:
  seed:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
YML
refuses packages "a compiler warning" "'unused' was never used" "${SOURCE}" <<'SWIFT'
func seed() { let unused = 1 }
SWIFT
refuses packages "a declaration that nothing uses" "unused_declaration" "${SOURCE}" <<'SWIFT'
func seed() {}
SWIFT
refuses packages "a manifest without the strict settings" "does not end with" \
  Packages/HoursCore/Package.swift <<'SWIFT'
package.targets.removeAll { $0.name == "Seed" }
SWIFT
refuses packages "a failing test" "Expectation failed" "${TEST}" <<'SWIFT'
import Testing
@Test func seed() { #expect(Bool(false)) }
SWIFT
refuses packages "a line that no test runs" "no test runs" "${SOURCE}" <<'SWIFT'
/// Seed.
public func seed() -> Int { 1 }
SWIFT
refuses packages "a test for an acceptance criterion that does not exist" "unknown acceptance criterion" \
  "${TEST}" <<'SWIFT'
import Testing
@Test func `[SR-000000000000/AK-0000] seed`() { #expect(Bool(true)) }
SWIFT
lines="$(printf '# %s\n' {1..301})"
refuses sizes "a script with 301 lines" "tools/seed.sh" tools/seed.sh <<<"${lines}"
token="$(printf 'aB3dE5fG7hJ9%.0s' 1 2 3)"
refuses secrets "a GitHub token" "leaks found" seed.txt <<<"key = \"ghp_${token}\""
