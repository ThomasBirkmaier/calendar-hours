/// What has room in the row of a day beside its name and its hours, and how much of it is seen.
struct WeekRow {
    /// The names of its events.
    let names: [[WeekChange.Seen<EventName>]]
    /// The middle of the dot for a day off, and two of them on the way to an arrangement in which
    /// it stands on another side of the events.
    let dots: [WeekChange.Seen<DayOffPlace.OnSide<Double>>]
    /// Why the day is off or that it holds no event.
    let notes: [WeekChange.Seen<DayOffPlace.OnSide<DayNote>>]

    /// Returns the row on the way to that of the same day in the next arrangement.
    ///
    /// - Parameters:
    ///   - next: The row there.
    ///   - change: The way of the names.
    ///   - dayOff: The way of the dot and of what stands behind it.
    /// - Returns: The row, in which both find another place while nothing of them is seen when they
    ///   would cross an event otherwise.
    func mixed(with next: Self, _ change: WeekChange, _ dayOff: WeekChange) -> Self {
        Self(
            names: zip(names, next.names).map { change.seen($0, $1) },
            dots: dayOff.seen(dots, next.dots) { dot, next in
                dot.joined(with: next) { $0.mixed(with: $1, dayOff.part) }
            },
            notes: dayOff.seen(notes, next.notes) { note, next in
                note.joined(with: next) { $0.mixed(with: $1, dayOff.part) }
            },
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
        // A click opens no list of the day where the days always stand, so there a reason beside
        // events stands in full, or it is read with one of these.
        let isWhole = space.isWide && !day.times.isEmpty
        // The room for what stands at the end of the row for no hours.
        let dash = ruler.measured(Wording.noFigure, Design.Text.hours).width
        let placeBeside = { (names: [EventName?]) in
            let blocks = zip(day.blocks, names)
                .map { block, name in
                    let place = scale.places(of: block.times)
                    return name?.room(beside: place) ?? place
                }
            return DayOffPlace(
                isWhole ? Array(words.prefix(1)) : words,
                beside: blocks + day.commutes.map(scale.places),
                in: space.times,
                until: space.right - dash - Design.DayTime.dotAir,
                ruler,
            )
        }
        let inside = names.map { $0?.place == .inside ? $0 : nil }
        let places = [names, inside].lazy.map { (names: $0, place: placeBeside($0)) }
        let chosen = places.first { $0.place.note != nil || words.isEmpty } ?? places[0]
        let place = chosen.place
        self.init(
            names: chosen.names.map { WeekChange.Seen.all([$0]) },
            dots: WeekChange.Seen.all([DayOffPlace.OnSide(side: place.side, value: place.dot)]),
            notes: WeekChange.Seen.all([
                place.note.map { DayOffPlace.OnSide(side: place.side, value: $0) }
            ]),
        )
    }
}
