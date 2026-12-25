#if os(macOS)
    import HoursScreen

    extension Session {
        /// Does what a key asks for.
        func press(_ key: ContentKey) {
            switch key {
            case .weeks(let count): go(weeks: count)
            case .longer: command(screen.place.step(longerBy: 1))
            case .shorter: command(screen.place.step(longerBy: -1))
            }
        }
    }
#endif
