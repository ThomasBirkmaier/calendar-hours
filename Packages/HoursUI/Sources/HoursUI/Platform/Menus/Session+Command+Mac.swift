#if os(macOS)
    import HoursScreen

    extension Session {
        /// Does what a menu asks for, after the rules and the events of a day are gone.
        ///
        /// Beside these events a tap only takes them away, but a menu names what it does.
        ///
        /// - Parameter step: The step, which hides the rules itself, or nil when all is as asked.
        func command(_ step: Step?) {
            if case .tap = step, let day = screen.place.shownDay { take(.day(day)) }
            if let step { take(step) } else { closeRules() }
        }

        /// Hides the rules when they are on show.
        ///
        /// The system closes their window also after a step that has already hidden them.
        func closeRules() {
            if screen.place.showsRules { take(.rules) }
        }
    }
#endif
