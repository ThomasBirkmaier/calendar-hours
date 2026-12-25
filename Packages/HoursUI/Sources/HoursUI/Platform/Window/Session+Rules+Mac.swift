#if os(macOS)
    import HoursScreen

    extension Session {
        /// Hides the rules when they are on show.
        ///
        /// The system closes their window also after a step that has already hidden them.
        func closeRules() {
            if screen.place.showsRules { take(.rules) }
        }
    }
#endif
