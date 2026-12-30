#if os(macOS)
    import HoursScreen
    import Observation

    /// What the bar of the window and the menus tell of the screen.
    ///
    /// The screen changes in every frame while something moves, but these change only with a step
    /// and with a week that stays under the cursor. So neither the bar nor a menu is made anew in
    /// between.
    @MainActor
    @Observable
    final class WindowState {
        /// The figures on show.
        let bar: WindowBar
        /// Where the person is, or nil before the window is there.
        var place: Place?
        /// What the strip goes on by, or nil before the window is there.
        var strip: StripValue?
        /// What the app has to say while the present week is read, also without any figures.
        var notices: [NoticeRow] = []

        /// Creates what is known before there is a window.
        ///
        /// - Parameter clock: Measures how long a week stays under the cursor.
        init(clock: any Clock<Duration>) {
            bar = WindowBar(clock: clock)
        }

        deinit {
            // Nothing has to be given back.
        }
    }
#endif
