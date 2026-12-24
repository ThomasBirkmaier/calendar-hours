# shellcheck shell=bash
# The runs that give no evidence, or that fail although they do. Sourced by selftest.sh.
: "${SOURCE:?selftest.sh is not loaded}" "${SYSTEM:?}"

# Puts one result for a requirement into the place of all evidence.
# Usage: leave_evidence <old or current version of the requirement> [element of JUnit for a failure]
leave_evidence() {
  local file=spec/evidence/seed.xml
  rm -rf spec/evidence
  append "${file}" "<testsuite name=\"Seed\"><testcase classname=\"Seed\"
    name=\"[SR-52ce13288a6a/AK-sygp]\">${2:-}</testcase></testsuite>"
  reqseq evidence enrich-junit "${file}" seed --workspace spec >/dev/null
  if [[ "$1" == old ]]; then
    sed 's/value="n2:[0-9a-f]*"/value="n2:0000000000000000"/' "${file}" >seed.xml
    mv seed.xml "${file}"
  fi
  git add --all
}
accepts_after requirements "evidence of an earlier version" "" leave_evidence old

# Only a Mac can run all tests.
[[ "${SYSTEM}" == Darwin ]] || return 0

# Leaves one small package and puts a result in the place of the UI tests.
# Usage: replace_tests <name of the UI test> <its result>
replace_tests() {
  rm -rf Packages
  mkdir -p Packages/Seed/Sources/Seed Packages/Seed/Tests/SeedTests .git/seed
  cat >Packages/Seed/Package.swift <<'SWIFT'
// swift-tools-version: 6.4
import PackageDescription
let package = Package(
  name: "Seed",
  targets: [.target(name: "Seed"), .testTarget(name: "SeedTests", dependencies: ["Seed"])]
)
SWIFT
  append Packages/Seed/Sources/Seed/Seed.swift 'public func seed() -> Int { 1 }'
  cat >Packages/Seed/Tests/SeedTests/SeedTests.swift <<'SWIFT'
import Seed
import Testing
@Test func `[SR-52ce13288a6a/AK-sygp] seed`() { #expect(seed() == 1) }
SWIFT
  git add --all
  save "test: replace the tests"
  cat >.git/seed/xcrun <<'BASH'
#!/usr/bin/env bash
[[ "$1" == xcresulttool ]] || exec /usr/bin/xcrun "$@"
cat "$(dirname "$0")/ui.json"
BASH
  printf '#!/usr/bin/env bash\n' >.git/seed/xcodebuild
  chmod +x .git/seed/xcrun .git/seed/xcodebuild
  printf '{"testNodes": [{"nodeType": "Test Suite", "name": "SeedTests", "children": [
    {"nodeType": "Test Case", "name": "%s()", "result": "%s"}]}]}' "$1" "$2" >.git/seed/ui.json
  PATH="${PWD}/.git/seed:${PATH}"
}
BOTH=testSeedSR52ce13288a6aAKyrs6SR52ce13288a6aAKsygp
accepts_after evidence "tests that all pass" $'Enriched 2 test cases\nwritten: spec/evidence/' \
  replace_tests "${BOTH}" Passed
refuses_after evidence "a UI test that fails" $'Enriched 2 test cases\nwritten: spec/evidence/
not all UI tests pass' replace_tests "${BOTH}" Failed
refuses_after evidence "a UI test that was skipped" "not all UI tests pass" \
  replace_tests "${BOTH}" Skipped
refuses_after evidence "a UI test for a missing acceptance criterion" "evidence.unknown-element" \
  replace_tests testSeedSR000000000000AK0000 Passed
stop_xcode() {
  replace_tests "${BOTH}" Passed
  printf 'exit 1\n' >>.git/seed/xcodebuild
}
refuses_after evidence "a run that Xcode does not finish" "not all UI tests pass" stop_xcode
break_app() {
  stop_xcode
  printf '{"testNodes": []}' >.git/seed/ui.json
}
refuses_after evidence "an app that does not build" "no UI test ran" break_app
refuses_after evidence "a change that is not committed" $'before the tests:\n?? seed.txt' \
  append seed.txt seed
