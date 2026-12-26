extension EventIndex {
    /// The titles of the timed events of each calendar without a role, and under nil those of the
    /// work events, in the order of the alphabet.
    var titles: [CalendarID?: [TitleEvents]] {
        let actual = work.mapValues { $0.filter { !$0.event.isCommute } }
        return other.reduce(into: [nil: Self.titles(of: actual)]) { all, calendar in
            all[calendar.key] = Self.titles(of: calendar.value)
        }
    }

    /// Returns the titles of the events of some days.
    ///
    /// Many events share few titles, so each title is read only once.
    private static func titles(of days: [Day: [Share]]) -> [TitleEvents] {
        let all = days.flatMap { day, shares in shares.map { (day: day, share: $0) } }
        let byTitle = Dictionary(grouping: all, by: \.share.event.title)
        return Dictionary(grouping: byTitle, by: \.key.meaning)
            .map { meaning, spellings in
                let shares = spellings.flatMap(\.value)
                return TitleEvents(
                    meaning: meaning,
                    place: [meaning.sortedText] + spellings.map(\.key.text).sorted(),
                    hours: Dictionary(grouping: shares, by: \.day)
                        .mapValues { hours(of: $0.map(\.share)) },
                    events: shares.map(\.share).filter(\.isStart).map(\.event).sorted(),
                )
            }
            .sorted { $0.place.lexicographicallyPrecedes($1.place) }
    }
}
