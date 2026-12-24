public import HoursCore

/// Draws the strip of weeks for one moment.
public struct StripPicture: Sendable {
    /// The hours that the longest of all weeks needs, or a few more when all are short.
    let mostHours: Double
    let columns: [Int: WeekColumn]
    let today: Day
    let dates: DateFormat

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

    /// Returns everything that is drawn at the moment of a scale, what lies behind first.
    public func marks(on scale: StripScale) -> [Mark] {
        let picture = FramePicture(scale: scale)
        let marks =
            [hairline(at: scale.frame.top, on: scale)]
            + weeks(scale.visible, on: scale)
            + [TickPicture(scale: scale).now(Weeks.number(of: today))]
            + labels(on: scale) + picture.fades + [picture.frame]
        return marks.filter { $0.opacity > 0 }
    }
}
