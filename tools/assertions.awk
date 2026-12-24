# Prints the place of every Swift Testing test that holds no expectation.
function report() {
  if (test != "" && !asserts) print test
  test = ""
}
FNR == 1 { report() }
{ sub(/\/\/.*/, "") }
/@Test/ {
  report()
  test = FILENAME ":" FNR
  asserts = 0
}
/#expect|#require|confirmation[(]|Issue[.]record[(]/ { asserts = 1 }
END { report() }
