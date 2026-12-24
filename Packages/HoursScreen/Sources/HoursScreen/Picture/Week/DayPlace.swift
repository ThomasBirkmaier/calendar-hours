public import HoursCore

/// Where the row of a day lies in the opened week, whose texts are in the `DayRow` with the same
/// day.
public struct DayPlace: Hashable, Sendable, Identifiable {
    /// The day.
    public let id: Day
    /// The whole row, which is what a tap on the day has to hit and what answers to it.
    public let box: Box
    /// The weekday.
    public let weekday: TextPlace
    /// The number of the day in its month.
    public let number: TextPlace
    /// The hours, or what stands for none.
    public let hours: TextPlace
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
        let seen = picture.day.rowSeen * space.seen
        // Now has only one colour, so it is there at once.
        let isThere = picture.side >= max(clear, 1.0.half) && seen > 1.0.half
        let come = seen * picture.side.part(of: clear...1)
        let foot = picture.level + Design.DayTime.textFoot * space.text
        let place = { (left: Double, side: Label.Side, style: TextStyle, tone: Tone) in
            TextPlace(
                spot: Spot(left: left, top: foot),
                side: side,
                style: style.grown(by: space.text),
                tone: tone,
                opacity: tone == .now ? (isThere ? 1 : 0) : come,
            )
        }
        id = times.day
        // As wide as the frame around a figure, so that a touch lies below it on the same edges.
        let side = Design.OpenFigure.side
        box = Box(
            left: side,
            top: picture.level - picture.row.half,
            width: space.room.size.width - side - side,
            height: picture.row,
        )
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
    }

    /// Returns the part of the way sideways after which no block stands where the name of the day
    /// comes.
    private static func clear(_ picture: DayPicture) -> Double {
        typealias Time = Design.DayTime
        let start = picture.whole.lowerBound
        let end = picture.space.columns.left + (Time.date + Time.nameAir) * picture.space.text
        guard start < end else { return 0 }
        return picture.day.events
            .map { event in
                let goal = picture.scale.places(of: event.times).lowerBound
                // An event that is about to go takes its claim along.
                return end.part(of: start...max(goal, end)) * event.presence
            }
            .reduce(0, max)
            .clamped(to: Design.Spread.nameComes)
    }
}
