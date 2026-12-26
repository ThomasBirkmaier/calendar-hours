/// The sizes of the page without calendar access that a window of a Mac has smaller than a phone.
struct AccessSizes: Equatable {
    /// The page of a phone, which stands above the part of the screen that the thumb rests on.
    private enum Screen {
        static let title = 34.0
        static let detail = 17.0
        static let button = 50.0
        static let air = 14.0
        static let free = 0.08
    }

    /// The page of a window, in the middle of what its title bar leaves.
    private enum Window {
        static let title = 30.0
        static let detail = 15.0
        static let button = 36.0
        static let air = 8.0
        static let free = 0.0
    }

    static let screen = Self(
        title: Screen.title,
        detail: Screen.detail,
        button: Screen.button,
        air: Screen.air,
        free: Screen.free,
    )
    static let window = Self(
        title: Window.title,
        detail: Window.detail,
        button: Window.button,
        air: Window.air,
        free: Window.free,
    )

    /// The size of the title.
    let title: Double
    /// The size of the reason below it and of the words of the button.
    let detail: Double
    /// The least height of the button, and its least room above and below large words.
    let button: Double
    let air: Double
    /// The part of the width that stays free at the foot.
    let free: Double
}
