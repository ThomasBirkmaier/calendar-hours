@testable import HoursScreen

extension ColumnPicture {
    /// Returns the marks of the week, what lies behind first.
    func marks() -> [Mark] { bodies.flatMap(\.marks) }
}
