#if os(macOS)
    import HoursScreen

    extension Session {
        /// Returns the rows of the opened week that are seen once everything rests.
        ///
        /// There are some while the strip runs to another week too, so the keys keep their place.
        ///
        /// - Parameters:
        ///   - text: How much larger than by default the device shows text.
        ///   - density: How many pixels lie side by side in one point of the screen.
        /// - Returns: The rows, without those that the sheet of a day covers.
        func seenDays(text: Double, density: Double) -> [DayPlace] {
            let moment = moment(ofFrame: restsFrom)
            guard screen.room.fits, let figures = figures(at: moment) else { return [] }
            let week = week(at: moment, figures.week.note)
            let measures = measures(at: moment, text: text, density: density)
            let openDay = openDay(of: figures, in: week, measures)
            return days(in: week).filter { openDay?.hides($0) != true }
        }
    }
#endif
