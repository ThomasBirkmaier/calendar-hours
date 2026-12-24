@testable import HoursScreen

extension HomePage {
    /// The figures, or nil when there is no calendar access.
    var figures: HomeFigures? {
        if case .figures(let figures) = self { figures } else { nil }
    }
    /// What stands there instead of the figures, or nil with calendar access.
    var noAccess: NoAccessPage? {
        if case .noAccess(let page) = self { page } else { nil }
    }
    /// The settings, or nil as long as they are closed.
    var settings: SettingsPage? {
        if case .settings(let page) = figures?.opened { page } else { nil }
    }
}
