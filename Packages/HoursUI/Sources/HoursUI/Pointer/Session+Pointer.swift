import HoursScreen

extension Session {
    /// Follows a pointer over the events above the strip.
    ///
    /// - Parameter event: The one below it, or nil.
    func point(at event: DayEvent?) {
        point { $0.event = event }
    }
}
