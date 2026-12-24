# Prints every line that switches a finding of the compiler or a linter off, or that aborts the app.
/swiftlint:(disable|enable)|swift-format-ignore/ ||
/@diagnose *[(]|@unchecked +Sendable|@preconcurrency|nonisolated[(]unsafe/ ||
/try!|as!|fatalError *[(]|preconditionFailure *[(]|precondition *[(]|assertionFailure *[(]/ {
  print FILENAME ":" FNR ": " $0
}
