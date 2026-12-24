extension Sequence where Element == CalendarEvent {
    /// Returns the events by what their titles mean.
    ///
    /// Many events share few titles, so each title is read only once.
    func byMeaning() -> [TitleMeaning: [CalendarEvent]] {
        Dictionary(grouping: self, by: \.title)
            .reduce(into: [:]) { $0[$1.key.meaning, default: []] += $1.value }
    }
}
