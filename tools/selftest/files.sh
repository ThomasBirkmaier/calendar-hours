# shellcheck shell=bash
# The mistakes that the checks of single files have to refuse. Sourced by selftest.sh.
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
refuses lint "a forced try and a forced cast in a test" $'force_try\nforce_cast' \
  "${TEST}" <<'SWIFT'
func seed(_ value: Any) { try! check(value as! Int) }
SWIFT
refuses lint "debug output" "debug_output" "${SOURCE}" <<'SWIFT'
func seed() { print("here") }
SWIFT
refuses lint "a Swift file in a new folder" "no_magic_numbers" Widget/Seed.swift <<'SWIFT'
func seed(_ value: Int) -> Int { value + 1_234 }
SWIFT

refuses assertions "a test without an expectation" "SeedTests.swift:1" "${TEST}" <<'SWIFT'
@Test func empty() { _ = 1 } // #expect
SWIFT
refuses assertions "a test above a helper with an expectation" "SeedTests.swift:2" \
  "${TEST}" <<'SWIFT'
struct SeedTests {
    @Test
    func empty() {
        _ = 1
    }

    private func check(_ value: Int) {
        #expect(value == 1)
    }
}
SWIFT

refuses assertions "a test that at most records an issue" "SeedTests.swift:1" "${TEST}" <<'SWIFT'
@Test func seed() { if Int("x") == 1 { Issue.record("wrong") } }
SWIFT
refuses assertions "references that ReqSeq passes over" $'SeedTests.swift:1\nSeedTests.swift:2
SeedTests.swift:3\nSeedTests.swift:4' "${TEST}" <<'SWIFT'
@Test func `[SR-b2fd07b05821-AK-xfw5] a hyphen`() { #expect(true) }
@Test func `SR-b2fd07b05821/AK-xfw5 no brackets`() { #expect(true) }
@Test func `[AK-xfw5] no requirement`() { #expect(true) }
@Test("[SR-b2fd07b05821/AK-xfw5] in the attribute") func seed() { #expect(true) }
SWIFT
accepts assertions "expectations after a local function, an address and a name with @Test" \
  "${TEST}" <<'SWIFT'
@Suite("What @Test does")
struct SeedTests {
    @Test
    func `[SR-b2fd07b05821/AK-xfw5] [SR-b2fd07b05821/AK-0000] a local function`() {
        func double(_ value: Int) -> Int { value * 2 }
        #expect(double(2) == 4)
    }

    @Test
    func `an address`() {
        load("https://example.org") { #expect($0 == 200) }
    }
}
SWIFT

refuses scripts "an unquoted variable in a hook of the coding agent" "SC2086" \
  .claude/hooks/seed.sh <<'SH'
#!/usr/bin/env bash
echo $1
SH
refuses scripts "an unquoted variable" "SC2086" tools/seed.sh <<'SH'
#!/usr/bin/env bash
echo $1
SH
refuses scripts "an unquoted variable in a script without .sh" "SC2086" tools/seed <<'SH'
#!/usr/bin/env bash
echo $1
SH

lines="$(printf '# %s\n' {1..301})"
refuses sizes "a script with 301 lines" "tools/seed.sh" tools/seed.sh <<<"${lines}"
refuses sizes "another text file with 301 lines" "tools/seed.awk" tools/seed.awk <<<"${lines}"

refuses conflicts "a conflict that nobody solved" $'docs/seed.md:1\ndocs/seed.md:5' docs/seed.md \
  <<<"$(printf '%s\n' '<<<<<<< HEAD' one ======= two '>>>>>>> seed')"

refuses workflows "an action with steps of its own" ".github/actions/seed/action.yml" \
  .github/actions/seed/action.yml <<'YML'
name: Seed
description: Seeds.
runs:
  using: composite
  steps:
    - run: echo $SEED
      shell: bash
YML
refuses workflows "an unpinned action with every right" "unpinned-uses" \
  .github/workflows/seed.yml <<'YML'
on: push
jobs:
  seed:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
YML
refuses workflows "a job that needs a missing job" 'needs job "gate" which does not exist' \
  .github/workflows/seed.yaml <<'YML'
name: Seed
on: push
permissions: {}
jobs:
  seed:
    name: Seed
    needs: gate
    runs-on: ubuntu-24.04
    steps:
      - run: true
YML
