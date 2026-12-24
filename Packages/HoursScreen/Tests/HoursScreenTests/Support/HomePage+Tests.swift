@testable import HoursScreen

extension HomePage {
    /// The figures, or nil when there is no calendar access.
    var figures: HomeFigures? {
        if case .figures(let figures) = self { figures } else { nil }
    }
}
