# Prints every line that switches a finding of a tool off, keeps a test from failing or aborts the
# app. The patterns are written so that they do not match themselves.
function refuse() {
  print FILENAME ":" FNR ": " $0
}
FNR == 1 {
  swift = FILENAME ~ /[.]swift$/
  testing = attribute = inside = 0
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
# A scheme can leave tests out, too.
FILENAME ~ /[.]xcscheme$/ && /<(Skipped|Selected)Tests>|skipped *= *"YES"/ { refuse() }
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

# A build leaves out the code of a condition that does not hold, and then nobody sees what is wrong
# in it. In one folder a condition asks for the system and nothing else, and the check `app` builds
# for both. Inside of another condition it would again leave code out.
/^ *#(if|elseif)/ {
  if (inside || !/^ *#if os[(](iOS|macOS)[)] *$/ ||
  FILENAME !~ /^Packages\/HoursUI\/Sources\/HoursUI\/Platform\//) refuse()
  inside = 1
  next
}
/^ *#endif/ { inside = 0 }

# The gate runs only Swift Testing, so elsewhere a test of XCTest would look as if it ran.
/import +([a-z]+ +)?XCTest/ && FILENAME !~ /^App\/CalendarHoursUITests\// {
  refuse()
  next
}
/import +([a-z]+ +)?(Testing|XCTest)/ { testing = 1 }
!testing { next }
/XCTSkip|XCTExpectFailure|withKnownIssue *[({]|Test[.]cancel *[(]|[.](filterIssues|compactMapIssues) *[({]/ { refuse() }
# A test can end before a task whose result it drops, and then nobody sees what fails in there.
/(^|[{;]|_ =) *Task(<.*>)?([.][A-Za-z]+)? *[({]/ {
  print FILENAME ":" FNR ": the test does not wait for this task"
}
# Only an attribute switches a test off; a value may have the same name.
/@(Test|Suite)/ { attribute = 1 }
attribute && /[.](disabled|enabled) *[({]/ { refuse() }
/(^| )(func|struct|class|actor|enum) / { attribute = 0 }
