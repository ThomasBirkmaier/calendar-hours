import HoursScreen

/// The sizes of a widget, each of which has an arrangement of its own.
enum WidgetShape {
    /// The small square on the Home Screen and on the desktop.
    case small
    /// The wide one beside it.
    case medium
    /// The rectangle on the Lock Screen.
    case rectangle
    /// The circle on the Lock Screen.
    case circle
    /// The line above the time on the Lock Screen.
    case line

    /// What the page of the widget has room for.
    var form: WidgetPage.Form {
        switch self {
        case .small: .small
        case .medium: .medium
        case .rectangle, .circle, .line: .lockScreen
        }
    }

    /// Whether it lies on the wallpaper, where the system gives all colours.
    var isOnWallpaper: Bool { form == .lockScreen }
}
