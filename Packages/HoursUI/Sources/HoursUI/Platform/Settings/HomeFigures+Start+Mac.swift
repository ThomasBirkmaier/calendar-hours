#if os(macOS)
    import HoursScreen

    extension HomeFigures {
        /// What sets the proposal of the first start, or nil later on.
        var start: TapText? { if case .start = settings.tap { settings } else { nil } }
    }
#endif
