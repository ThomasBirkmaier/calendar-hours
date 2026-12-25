#if os(macOS)
    import HoursScreen

    extension Session {
        /// Goes on by a number of weeks, whatever the strip frames, or back for a negative number.
        ///
        /// Each call counts from the week to which the strip already goes.
        func go(weeks count: Int) {
            take(.visit(week: Weeks.number(of: screen.place.day) + count))
        }
    }
#endif
