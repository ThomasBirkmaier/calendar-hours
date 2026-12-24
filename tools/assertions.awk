# Prints every test that holds no expectation, and every one that names an acceptance
# criterion in a form that ReqSeq passes over. The layout that the check `format` enforces shows where
# a test starts, with its attribute at the start of a line, and where it ends: in the line of its
# function or at a closing brace right below the attribute.
function report() {
  if (test != "" && !asserts) print test ": holds no expectation"
  test = ""
}
FNR == 1 {
  report()
  xctest = 0
}
{
  sub(/(^|[^:])\/\/.*/, "") # an address holds two slashes as well
  match($0, /^ */)
}
/import +([a-z]+ +)?XCTest/ { xctest = 1 }
# XCTest finds a test by its name for Objective-C, which an attribute can give.
/^ *@Test([^A-Za-z]|$)/ || (xctest && /^ *([@A-Za-z]+ +)*(func |@objc[(])test/) {
  report()
  test = FILENAME ":" FNR
  edge = RLENGTH
  asserts = body = 0
}
test == "" { next }

{ ends = body && RLENGTH == edge && substr($0, edge + 1, 1) == "}" }
!body {
  head = $0
  if (/(^| )func /) {
    body = 1
    ends = /} *$/
  }
  # Swift Testing passes on the name of the function, XCTest only the one for Objective-C, which
  # holds nothing but letters, digits and underscores.
  if (xctest) gsub(/SR[0-9a-f]+AK[a-z][0-9a-z]+/, "", head)
  else sub(/func `(\[SR-[0-9a-f]+\/AK-[0-9a-z]+\] )+/, "", head)
  if (head ~ /(^|[^A-Za-z0-9])(SR|AK)-/ || (xctest && head ~ /SR_*[0-9a-f][0-9a-f][0-9a-f]/)) {
    form = xctest ? "end with SR<id>AK<key>" : "start with [SR-<id>/AK-<key>]"
    print FILENAME ":" FNR ": the name of the function does not " form
  }
}
# A recorded issue alone is no expectation: a run that never comes by it proves nothing.
body && (/#expect|#require|XCT(Assert|Unwrap)|[.]performAccessibilityAudit/ ||
/(^|[^A-Za-z.])confirmation *[({]/) { asserts = 1 }
ends { report() }
END { report() }
