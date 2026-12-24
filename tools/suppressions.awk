# Prints every line that switches a finding of a tool off, keeps a test from failing or aborts the
# app. The patterns are written so that they do not match themselves.
function refuse() {
  print FILENAME ":" FNR ": " $0
}
FNR == 1 {
  swift = FILENAME ~ /[.]swift$/
  testing = attribute = 0
}

# Comments for gitleaks, ShellCheck and zizmor, in whatever file they stand. The first kind stands
# beside a credential, so its line is not printed.
/gitleaks[:]allow/ {
  print FILENAME ":" FNR ": a comment for gitleaks"
  next
}
/shellcheck[ \t].*(disable|extended-analysis|external-sources) *=/ || /zizmor: *ignore/ {
  refuse()
  next
}
!swift { next }
/swiftlint:(disable|enable)|swift-format-ignore/ {
  refuse()
  next
}

# From here on only code counts, not what a comment says; an address holds two slashes as well.
{ sub(/(^|[^:])\/\/.*/, "") }
/@diagnose *[(]|@unchecked +Sendable|@preconcurrency|nonisolated[(]unsafe|[.]unsafelyUnwrapped/ ||
/fatalError *[(]|preconditionFailure *[(]|precondition *[(]|assertionFailure *[(]/ ||
/(^|[^.A-Za-z0-9_])(assert|_?abort|_?exit) *[(]/ ||
/(Swift|Darwin|Foundation|Glibc)[.](assert|_?abort|_?exit) *[(]/ {
  refuse()
  next
}

# The gate runs only Swift Testing, so a test of XCTest never runs.
/import +([a-z]+ +)?XCTest/ {
  refuse()
  next
}
/import +([a-z]+ +)?Testing/ { testing = 1 }
!testing { next }
/withKnownIssue *[({]|Test[.]cancel *[(]|[.](filterIssues|compactMapIssues) *[({]/ { refuse() }
# A test can end before a task whose result it drops, and then nobody sees what fails in there.
/(^|[{;]|_ =) *Task(<.*>)?([.][A-Za-z]+)? *[({]/ {
  print FILENAME ":" FNR ": the test does not wait for this task"
}
# Only an attribute switches a test off; a value may have the same name.
/@(Test|Suite)/ { attribute = 1 }
attribute && /[.](disabled|enabled) *[({]/ { refuse() }
/(^| )(func|struct|class|actor|enum) / { attribute = 0 }
