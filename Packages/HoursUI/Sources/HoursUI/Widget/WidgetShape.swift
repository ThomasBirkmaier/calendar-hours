import HoursScreen

/// The sizes of a widget, each of which has an arrangement of its own.
enum WidgetShape {
    /// The small square on the Home Screen and on the desktop.
    case small
    /// The wide one beside it.
    case medium
    /// The large square on the Home Screen of the iPhone.
    case large
    /// The same square with seven weeks as columns.
    case weeks
    /// The rectangle on the Lock Screen.
    case rectangle
    /// The circle on the Lock Screen.
    case circle
    /// The line above the time on the Lock Screen.
    case line

    /// Whether it lies on the wallpaper, where the system gives all colours.
    var isOnWallpaper: Bool {
        switch self {
        case .small, .medium, .large, .weeks: false
        case .rectangle, .circle, .line: true
        }
    }

    /// Whether it is a large square, which has weeks that a tap can choose.
    var isLarge: Bool { self == .large || self == .weeks }

    private var formOfHours: WidgetPage.Form {
        switch self {
        case .small: .small
        case .medium: .medium
        case .large: .large
        case .weeks: .sevenWeeks
        case .rectangle: .rectangle
        case .circle, .line: .lockScreen
        }
    }

    /// Returns what the page of a widget has room for in this size.
    func form(of topic: WidgetTopic) -> WidgetPage.Form {
        switch topic {
        case .hours: formOfHours
        case .month: isOnWallpaper ? .roundMonth : .month
        case .periods: .roundWeek
        case .weeks: .sevenWeeks
        }
    }
}
