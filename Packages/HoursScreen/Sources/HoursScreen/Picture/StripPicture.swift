import Foundation

/// Draws the strip of weeks for one moment.
public struct StripPicture: Sendable {
    private let columns: [Int: WeekColumn]
    /// The hours that fill the height.
    private let most: Double

    /// Creates the picture.
    ///
    /// The longest of all weeks fills the height, so the columns keep their heights while the
    /// strip runs from year to year.
    ///
    /// - Parameter columns: The weeks by their numbers. A week that is missing has not been read
    ///   yet.
    public init(_ columns: [Int: WeekColumn]) {
        self.columns = columns
        most = columns.values.flatMap { [$0.hours, $0.target ?? 0] }
            .reduce(Design.Strip.leastHours, max)
    }

    /// Returns everything that is drawn, what lies behind first.
    public func marks(_ pose: Pose, on scale: StripScale) -> [Mark] {
        let share = pose.share.clamped(to: 0...1)
        return scale.visible
            .flatMap { number in
                marks(ofWeek: number, on: scale, share: share)
                    .map { $0.faded(to: scale.visibility(of: number)) }
            }
            .filter { $0.opacity > 0 }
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
