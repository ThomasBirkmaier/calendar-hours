#if os(macOS)
    import HoursCore
    import HoursScreen

    extension Session {
        /// Returns the rows of the days that are seen once everything rests, because the week is
        /// open or because they always stand there.
        ///
        /// There are some while the strip runs to another week too, so the keys keep their place.
        ///
        /// - Parameter density: How many pixels lie side by side in one point of the screen.
        /// - Returns: The rows, without those that the sheet of a day covers.
        func seenDays(density: Double) -> [DayPlace] {
            let moment = moment(ofFrame: restsFrom)
            guard screen.room.fits, let figures = figures(at: moment) else { return [] }
            let week = week(at: moment, figures.week.note, in: .full)
            let measures = measures(at: moment, density: density)
            let openDay = openDay(of: figures, in: week, measures)
            return days(in: week).filter { openDay?.hides($0) != true }
        }

        /// Does what a click on one of these rows does, or where they always stand, what a key
        /// does: it reads the next event of the day.
        func press(on day: Day) {
            let row = figures(at: moment(ofFrame: restsFrom))?.week.days.content?
                .first { $0.id == day }
            if let row { take(row.step) }
        }
    }
#endif
