import Foundation
public import HoursCore

/// Draws the strip of weeks for one moment.
public struct StripPicture: Sendable {
    private let columns: [Int: WeekColumn]
    /// The hours that fill the height.
    private let most: Double
    private let today: Day
    private let dates: DateFormat

    /// Creates the picture.
    ///
    /// The longest of all weeks fills the height, so the columns keep their heights while the
    /// strip runs from year to year.
    ///
    /// - Parameters:
    ///   - columns: The weeks by their numbers. A week that is missing has not been read yet.
    ///   - today: The day of today.
    ///   - dates: The format of the dates below the strip.
    public init(_ columns: [Int: WeekColumn], today: Day, dates: DateFormat) {
        self.columns = columns
        self.today = today
        self.dates = dates
        most = columns.values.flatMap { [$0.hours, $0.target ?? 0] }
            .reduce(Design.Strip.leastHours, max)
    }

    /// Returns everything that is drawn, what lies behind first.
    public func marks(_ pose: Pose, on scale: StripScale) -> [Mark] {
        let share = pose.share.clamped(to: 0...1)
        let weeks = scale.visible.flatMap { number in
            marks(ofWeek: number, on: scale, share: share)
                .map { $0.faded(to: scale.visibility(of: number)) }
        }
        return (weeks + scale.labels(dates, today: today)).filter { $0.opacity > 0 }
    }

    private func marks(ofWeek number: Int, on scale: StripScale, share: Double) -> [Mark] {
        guard let column = columns[number] else { return [] }
        let days = ColumnPicture(
            column: column,
            scale: scale,
            middle: scale.middle(of: number),
            pointsPerHour: max(scale.frame.height - Design.Strip.head, 0) / most,
            share: share,
        )
        return days.marks()
    }
}
