public import HoursCore

/// Draws the strip of weeks for one moment.
public struct StripPicture: Sendable {
    /// The hours that the longest of all weeks needs, or a few more when all are short.
    let mostHours: Double
    let columns: [Int: WeekColumn]
    let today: Day
    let dates: DateFormat

    /// The number of the present week.
    var present: Int { Weeks.number(of: today) }

    /// Creates the picture.
    ///
    /// - Parameters:
    ///   - columns: The weeks by their numbers. A week that is missing has not been read yet.
    ///   - today: The day of today.
    ///   - dates: The format of the dates below the strip.
    public init(_ columns: [Int: WeekColumn], today: Day, dates: DateFormat) {
        self.columns = columns
        self.today = today
        self.dates = dates
        mostHours = columns.values.flatMap { [$0.hours, $0.target ?? 0] }
            .reduce(Design.Strip.leastHours, max)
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
    public func runner(on scale: StripScale) -> Runner {
        let shape = RunnerShape(on: scale)
        let box = shape.box
        let weeks = scale.week(at: box.left)...scale.week(at: box.right)
        let cursor = CursorPicture(
            target: TargetPicture(columns: columns, scale: scale),
            present: present,
        )
        let marks = self.weeks(weeks, on: scale, isOnGlass: true)
            .filter(\.isSeen)
            .map { $0.sharp(on: scale.pixels) }
        return Runner(
            box: scale.pixels.box(box),
            rest: scale.pixels.box(shape.rest),
            radius: shape.radius,
            marks: marks + cursor.gaps.filter(\.isSeen),
            labels: dates(in: shape.labelBox, on: scale).filter(\.isSeen),
            labelBox: shape.labelBox,
            cursor: cursor.marks.filter(\.isSeen).map { $0.sharp(on: scale.pixels) },
        )
    }
}
