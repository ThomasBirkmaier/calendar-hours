/// What has room in the row of a day beside its name and its hours, and how much of it is seen.
struct WeekRow {
    /// The names of its events.
    let names: [[WeekChange.Seen<EventName>]]
    /// The middle of the dot for a day off.
    let dot: Double
    /// Why the day is off or that it holds no event.
    let notes: [WeekChange.Seen<DayNote>]

    /// Returns the row on the way to that of the same day in the next arrangement.
    func mixed(with next: Self, _ change: WeekChange) -> Self {
        Self(
            names: zip(names, next.names).map { change.seen($0, $1) },
            dot: dot.mixed(with: next.dot, change.part),
            notes: change.seen(notes, next.notes) { $0.mixed(with: $1, change.part) },
        )
    }

    /// Returns whether it says the whole name of an event, which stands in a block of its own.
    func names(_ title: String, of time: ClosedRange<Double>, in day: DayTimes) -> Bool {
        zip(day.blocks, names)
            .contains { block, names in
                block.times == time && names.contains { $0.value.text.text == title }
            }
    }
}

extension WeekRow {
    /// Creates the row of a day.
    ///
    /// What stands there for a day off or for one without an event goes before the names beside the
    /// events.
    ///
    /// - Parameters:
    ///   - words: Why the day is off or that it holds no event, in ever shorter forms.
    ///   - day: Its events.
    ///   - names: Their names.
    ///   - scale: The scale of the times of day.
    ///   - space: The room of the row.
    ///   - ruler: Tells the widths of the texts.
    init(
        _ words: [String],
        _ day: DayTimes,
        _ names: [EventName?],
        on scale: TimeScale,
        in space: RowSpace,
        _ ruler: Ruler,
    ) {
        // The room for what stands at the end of the row for no hours.
        let dash = ruler.measured(Wording.noFigure, Design.Text.hours).width
        let place = { (names: [EventName?]) in
            let blocks = zip(day.blocks, names)
                .map { block, name in
                    let place = scale.places(of: block.times)
                    return name?.room(beside: place) ?? place
                }
            return DayOffPlace(
                words,
                beside: blocks + day.commutes.map(scale.places),
                in: space.times,
                until: space.right - dash - Design.DayTime.dotAir,
                ruler,
            )
        }
        let inside = names.map { $0?.place == .inside ? $0 : nil }
        let places = [names, inside].lazy.map { (names: $0, place: place($0)) }
        let chosen = places.first { $0.place.note != nil || words.isEmpty } ?? places[0]
        self.init(
            names: chosen.names.map { WeekChange.Seen.all([$0]) },
            dot: chosen.place.dot,
            notes: WeekChange.Seen.all([chosen.place.note]),
        )
    }
}
