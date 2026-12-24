public import HoursCore

/// Draws the strip of weeks for one moment.
public struct StripPicture: Sendable {
    /// The hours that the longest of all weeks needs, or a few more when all are short.
    let mostHours: Double
    let columns: [Int: WeekColumn]
    let today: Day
    let dates: DateFormat
    /// The weeks that were otherwise before this picture, as they were.
    private(set) var last: [Int: WeekColumn] = [:]

    /// The number of the present week.
    var present: Int { Weeks.number(of: today) }

    /// Creates the picture.
    ///
    /// - Parameters:
    ///   - columns: The weeks by their numbers. A week that is missing has not been read yet.
    ///   - today: The day of today.
    ///   - formats: How the device writes the dates below the strip.
    public init(_ columns: [Int: WeekColumn], today: Day, formats: Formats) {
        self.columns = columns
        self.today = today
        dates = formats.dates
        mostHours = columns.values.flatMap { [$0.hours, $0.target ?? 0] }
            .reduce(Design.Strip.leastHours, max)
    }

    /// Lets the picture come out of another one that is on show.
    ///
    /// - Parameters:
    ///   - other: The picture on show.
    ///   - scale: The scale of this moment.
    /// - Returns: The same picture, in which each week goes evenly from what it is on the screen to
    ///   what it is now, and one that has not been read before grows from its line. `Screen.fit`
    ///   says when they set out.
    public func replacing(_ other: Self, on scale: StripScale) -> Self {
        let seen = other.columns(on: scale)
        var picture = self
        picture.last = columns.reduce(into: [:]) { last, week in
            let before = seen[week.key] ?? week.value.ungrown
            if before != week.value { last[week.key] = before }
        }
        return picture
    }

    /// Returns the weeks as they are at the moment of a scale.
    func columns(on scale: StripScale) -> WeekColumns {
        WeekColumns(now: columns, last: last, part: scale.pose.renewal)
    }

    /// Returns everything that is drawn beside the glass at the moment of a scale, what lies behind
    /// first.
    ///
    /// The last mark is the sheet below the glass, which covers the strip.
    public func marks(on scale: StripScale) -> [Mark] {
        let picture = FramePicture(scale: scale)
        let marks =
            [hairline(at: scale.frame.top, on: scale)]
            + weeks(scale.visible, on: scale, isOnGlass: false)
            + [TickPicture(scale: scale).now(present)]
            + labels(on: scale) + picture.fades + [picture.frame, RunnerShape(on: scale).sheet]
        return marks.filter(\.isSeen).map { $0.sharp(on: scale.pixels) }
    }

    /// Returns the glass at the moment of a scale with everything that is seen in it.
    ///
    /// Its rims do not bend the weeks for someone who wants less transparency or more contrast.
    public func runner(on scale: StripScale, isBent: Bool = true) -> Runner {
        let shape = RunnerShape(on: scale)
        let bend = isBent ? Bend(shape, on: scale) : nil
        let labelBox = isBent ? shape.labelBox : shape.box
        let weeks = scale.week(at: shape.box.left)...scale.week(at: shape.box.right)
        let cursor = CursorPicture(
            target: TargetPicture(columns: columns(on: scale), scale: scale),
            present: present,
        )
        let marks = self.weeks(weeks, on: scale, isOnGlass: true)
            .filter(\.isSeen)
            .compactMap { mark in
                guard let bend else { return mark.sharp(on: scale.pixels) }
                return bend.seen(mark, on: scale.pixels)
            }
        return Runner(
            box: scale.pixels.box(shape.box),
            rest: scale.pixels.box(shape.rest),
            radius: shape.radius,
            marks: marks + cursor.gaps.filter(\.isSeen),
            labels: dates(in: labelBox, on: scale).filter(\.isSeen),
            labelBox: labelBox,
            cursor: cursor.marks.filter(\.isSeen).map { $0.sharp(on: scale.pixels) },
        )
    }
}
