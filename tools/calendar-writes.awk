# Prints every line of code that could create, change or delete a calendar event. The compiler lets
# only a file that imports EventKit call it, so the names of its methods count only there, whatever
# they belong to. The views of EventKitUI save events themselves.
function report() {
  if (eventkit) printf "%s", calls
  eventkit = 0
  calls = ""
}
FNR == 1 { report() }
{ sub(/(^|[^:])\/\/.*/, "") } # an address holds two slashes as well
/EventKitUI|WriteOnlyAccess/ {
  print FILENAME ":" FNR ": " $0
  next
}
/import +([a-z]+ +)?EventKit/ { eventkit = 1 }
/(^|[^A-Za-z0-9_])(save|saveCalendar|remove|removeCalendar|commit)([^A-Za-z0-9_:]|$)/ {
  calls = calls FILENAME ":" FNR ": " $0 "\n"
}
END { report() }
