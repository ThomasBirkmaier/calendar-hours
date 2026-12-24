public import HoursCore

/// Draws the strip of weeks for one moment.
public struct StripPicture: Sendable {
    /// The hours that the longest of all weeks needs, or a few more when all are short.
    let mostHours: Double

    private let columns: [Int: WeekColumn]
    private let today: Day
    private let dates: DateFormat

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

    /// Returns everything that is drawn at the moment of a scale, what lies behind first.
    public func marks(on scale: StripScale) -> [Mark] {
        let weeks = scale.visible.flatMap { number -> [Mark] in
            guard let column = columns[number] else { return [] }
            let part = scale.visibility(of: number)
            return ColumnPicture(column: column, number: number, scale: scale).marks()
                .map { $0.faded(to: part) }
        }
        return (weeks + scale.labels(dates, today: today)).filter { $0.opacity > 0 }
    }
}
