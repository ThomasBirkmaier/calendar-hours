import HoursCore

extension ReadEvent {
    private typealias Reading = Design.Reading

    /// Creates the event that is read, as it stands at rest in a week, or nil when the week does
    /// not hold it.
    ///
    /// - Parameters:
    ///   - reading: Which event it is, and how much of it is seen.
    ///   - week: The week with the events that stand in the rows.
    ///   - space: The room of the rows at rest.
    ///   - formats: How the device writes times.
    ///   - clock: How each hour of the day is written.
    ///   - ruler: Tells the widths of the texts.
    init?(
        _ reading: EventReading,
        in week: WeekTimes,
        _ space: RowSpace,
        _ formats: Formats,
        _ clock: [String],
        _ ruler: Ruler,
    ) {
        let position = reading.event.position
        guard let number = week.days.firstIndex(where: { $0.day == reading.event.day }),
            let time = week.days[number].times(of: position)
        else { return nil }
        let day = week.days[number]
        let text = day.texts(formats)[position]
        self.init(
            day: number,
            times: time,
            isCommute: day.events[position].isCommute,
            ends: [text.start, text.end].map { ruler.measured($0, Reading.time) },
            seen: reading.seen,
        )
        let rows = WeekRows(week, in: space, clock, ruler)
        let scale = TimeScale(hours: rows.frame.hours, places: space.times)
        let title = Wording.joined([
            EventBlock.shortened(text.title).first, text.kind?.lowercased(),
        ])
        let row = rows.days[number]
        // The row says why the day is off, unless its events leave no room for that.
        let reason = row.notes.isEmpty ? day.dayOff.first : nil
        if reason != nil || !row.names(title, of: time, in: day) {
            place(Wording.joined([reason, title]), on: scale, in: space, ruler)
        }
        cover(rows.frame, week.calendar.flatMap(ruler.calendar), on: scale, in: space)
    }

    /// Places the name where there is room for all of it: behind the times, before them or between
    /// them.
    ///
    /// Without room anywhere, it is cut where most of it is seen.
    private mutating func place(
        _ text: String,
        on scale: TimeScale,
        in space: RowSpace,
        _ ruler: Ruler,
    ) {
        let both = texts(on: scale, until: space.right).map(\.span)
        let (behind, before) = (
            space.right - both[1].upperBound - Reading.gap,
            both[0].lowerBound - Reading.gap - space.left,
        )
        let between = both[1].lowerBound - both[0].upperBound - Reading.gap - Reading.gap
        let rooms = [(Side.behind, behind), (.before, before), (.between, between)]
        let whole = ruler.measured(text, Reading.name)
        let largest = rooms.dropFirst().reduce(rooms[0]) { $1.1 > $0.1 ? $1 : $0 }
        let (place, room) = rooms.first { whole.width <= $0.1 } ?? largest
        side = place
        name =
            whole.width <= room ? whole : ruler.cut(text, before: "", Reading.name, in: room)
    }

    /// Finds what of the scale makes room, because it would touch one of the texts.
    private mutating func cover(
        _ frame: RowFrame,
        _ calendar: MeasuredText?,
        on scale: TimeScale,
        in space: RowSpace,
    ) {
        let spans = texts(on: scale, until: space.right)
            .map { text in
                (text.span.lowerBound - Reading.near)...(text.span.upperBound + Reading.near)
            }
        let hours = frame.times.map(\.value)
            .filter { hour in
                let (middle, side) = (scale.place(of: hour.hour), hour.text.width.half)
                return spans.contains { $0.overlaps((middle - side)...(middle + side)) }
            }
        covered = Set(hours.map(\.hour))
        coversCalendar =
            calendar.map { name in
                spans.contains { $0.overlaps(space.left...(space.left + name.width)) }
            } ?? false
    }
}

extension ReadEvent {
    /// Creates the event that is read on the way of the strip, of the calendar and of the
    /// arrangement, or nil when nothing of it is seen.
    ///
    /// It comes and goes with its week and with its calendar, and is away while the rows go to
    /// another arrangement.
    ///
    /// - Parameters:
    ///   - reading: The event, and how much of it is seen when everything rests.
    ///   - pair: The weeks between which the strip stands.
    ///   - change: The way of the strip from the one to the other.
    ///   - space: Where they stand.
    ///   - formats: How the device writes times.
    ///   - clock: How each hour of the day is written.
    ///   - ruler: Tells the widths of the texts.
    init?(
        _ reading: EventReading,
        in pair: WeekPair,
        _ change: WeekChange,
        _ space: WeekSpace,
        _ formats: Formats,
        _ clock: [String],
        _ ruler: Ruler,
    ) {
        let seen = reading.seen * pair.source.seen * space.notes
        let events = zip(pair.times, [change.last, change.next])
            .compactMap { times, part -> Self? in
                guard let times, seen * part > 0 else { return nil }
                let now = EventReading(reading.event, seen: seen * part)
                return Self(now, in: times, space.restOfRows, formats, clock, ruler)
            }
        guard let event = events.first else { return nil }
        self = event
    }
}
