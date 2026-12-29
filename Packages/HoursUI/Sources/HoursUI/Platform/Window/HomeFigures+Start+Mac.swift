#if os(macOS)
    import HoursScreen

    extension HomeFigures {
        /// What sets the proposal of the first start or asks for the holidays, or nil later on.
        var start: TapText? {
            switch settings.tap {
            case .start, .step(.tap(.settings(.some))): settings
            default: nil
            }
        }
    }
#endif
