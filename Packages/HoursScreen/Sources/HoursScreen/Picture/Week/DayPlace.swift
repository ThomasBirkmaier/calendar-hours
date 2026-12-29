public import HoursCore

/// Where the row of a day lies in the opened week, whose texts are in the `DayRow` with the same
/// day.
public struct DayPlace: Hashable, Sendable, Identifiable {
    /// The day.
    public let id: Day
    /// The whole row, which is what a tap on the day has to hit and what answers to it.
    public let box: Box
    /// How high the blocks of its events are, in the middle of the row.
    public let block: Double
    /// The weekday.
    public let weekday: TextAnchor
    /// The number of the day in its month.
    public let number: TextAnchor
    /// The hours, or what stands for none.
    public let hours: TextAnchor
    /// Its events where the days always stand, as soon as more than half of them is seen and each
    /// stands at its time.
    let events: [EventPlace]
}

extension DayPlace {
    /// Creates the place of a day.
    ///
    /// Its texts come together, as soon as no block stands in the way of its name any more.
    init(_ times: DayTimes, isToday: Bool, _ picture: DayPicture) {
        typealias Text = Design.Text
        let space = picture.space
        let columns = space.columns
        let clear = Self.clear(picture)
        let seen = picture.row.seen * space.seen * space.words
        // Now has only one colour, so it is there at once.
        let isThere = picture.side >= max(clear, 1.0.half) && seen > 1.0.half
        let come = seen * picture.side.part(of: clear...1)
        // The hours are larger, but stand on the foot of the others.
        let foot = picture.level + Text.weekday.grown(by: space.text).foot
        // The hours are those of a calendar, and the name of the day stays when another comes.
        let place = { (left: Double, side: Label.Side, style: TextStyle, tone: Tone) in
            TextAnchor(
                spot: Spot(left: left, top: foot),
                side: side,
                style: style.grown(by: space.text),
                tone: tone,
                opacity: tone == .now ? (isThere ? 1 : 0) : come,
            )
        }
        id = times.day
        box = Self.box(picture)
        block = picture.row.block
        weekday = place(columns.left, .leading, isToday ? Text.today : Text.weekday, .ink)
        number = place(
            columns.left + Design.DayTime.date * space.text,
            .trailing,
            isToday ? Text.dateOfToday : Text.date,
            isToday ? .now : .soft,
        )
        hours = place(
            columns.right,
            .trailing,
            Text.hours,
            times.entry.hours > 0 ? .ink : .soft,
        )
        .faded(to: space.source.seen)
        events = come * space.source.seen > 1.0.half ? Self.events(of: times, picture) : []
    }

    /// Returns the whole row of a day.
    ///
    /// It is as wide as the frame around a figure, so that a touch lies below it on the same edges.
    private static func box(_ picture: DayPicture) -> Box {
        let (columns, height) = (picture.space.columns, picture.row.height)
        let side = Design.Columns.margin - Design.OpenFigure.side
        return Box(
            left: columns.left - side,
            top: picture.level - height.half,
            width: columns.right - columns.left + side + side,
            height: height,
        )
    }

    /// Returns the events of a day where the days always stand, and none in the column.
    ///
    /// On the way there it has none until its blocks are at their times.
    private static func events(of times: DayTimes, _ picture: DayPicture) -> [EventPlace] {
        guard picture.space.room.arrangement.isWide, picture.side == 1 else { return [] }
        return times.events.indices.compactMap { position in
            times.times(of: position)
                .map { time in
                    let event = DayEvent(day: times.day, position: position)
                    return EventPlace(event: event, span: picture.scale.places(of: time))
                }
        }
    }

    /// Returns the part of the way sideways after which neither a block nor a dot stands where the
    /// name of the day comes.
    private static func clear(_ picture: DayPicture) -> Double {
        typealias Time = Design.DayTime
        let end = picture.space.columns.left + (Time.date + Time.nameAir) * picture.space.text
        let way = { (start: Double, goal: Double) in
            // The dot of a day full of work comes to rest right beside the date.
            let limit = min(end, goal)
            return start < limit ? limit.part(of: start...goal) : 0
        }
        let events = picture.day.events.map { event in
            let goal = picture.scale.places(of: event.times).lowerBound
            // An event that is about to go takes its claim along.
            return way(picture.whole.lowerBound, goal) * event.presence
        }
        let radius = Design.DayLine.dot
        let dots = picture.dots.map { dot in
            way(dot.value.line - radius, dot.value.row - radius) * dot.part
        }
        // On the way to the events of a calendar, those that go take their claim along as well.
        let most = (events + dots).reduce(0, max) * picture.space.source.seen
        return most.clamped(to: Design.Spread.nameComes)
    }
}
