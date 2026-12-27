import HoursScreen

/// The sizes of a widget, each of which has an arrangement of its own.
enum WidgetShape {
    /// The small square on the Home Screen and on the desktop.
    case small
    /// The wide one beside it.
    case medium
    /// The large square on the Home Screen of the iPhone.
    case large
    /// The rectangle on the Lock Screen.
    case rectangle
    /// The circle on the Lock Screen.
    case circle
    /// The line above the time on the Lock Screen.
    case line

    /// Whether it lies on the wallpaper, where the system gives all colours.
    var isOnWallpaper: Bool {
        switch self {
        case .small, .medium, .large: false
        case .rectangle, .circle, .line: true
        }
    }

    /// Returns what the page has room for in the widget of the month or in that of the hours.
    func form(isOfMonth: Bool) -> WidgetPage.Form {
        if isOfMonth { return isOnWallpaper ? .roundMonth : .month }
        return switch self {
        case .small: .small
        case .medium: .medium
        case .large: .large
        case .rectangle, .circle, .line: .lockScreen
        }
    }
}
