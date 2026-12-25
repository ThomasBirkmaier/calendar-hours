import HoursCore

/// The weeks and days of the month or the year that is read, or what lies between two of them.
struct Framed {
    /// The weeks.
    ///
    /// All that touch the period belong to it, so none of its days is missing.
    let weeks: Stretch
    /// The weeks of the month, also while a year is read.
    let month: Stretch
    /// The days of the month.
    private let days: Stretch
    private let pose: Pose

    /// Creates what is framed in a pose.
    init(_ pose: Pose) {
        self.pose = pose
        let first = Months.month(Int(pose.month.rounded(.down)))
        let next = first.advanced(by: 1)
        let part = pose.month - pose.month.rounded(.down)
        month = Self.weeks(of: first).mixed(with: Self.weeks(of: next), part)
        weeks = month.mixed(with: pose.weeksOfYear, pose.framesYear)
        days = Self.days(of: first).mixed(with: Self.days(of: next), part)
    }

    private static func weeks(of period: Period) -> Stretch {
        let numbers = Weeks.touching(period)
        return Stretch(first: Double(numbers.lowerBound), last: Double(numbers.upperBound))
    }

    private static func days(of period: Period) -> Stretch {
        Stretch(
            first: number(of: period.days.lowerBound),
            last: number(of: period.days.upperBound),
        )
    }

    private static func number(of day: Day) -> Double {
        number(of: day.weekday, in: Weeks.number(of: day))
    }

    private static func number(of weekday: Weekday, in week: Int) -> Double {
        Double(week * Weekday.allCases.count + weekday.rawValue)
    }

    /// Returns how far a day belongs to what is read, from 0 to 1.
    ///
    /// Only a month leaves out days of its weeks, those of the months beside it.
    func share(of weekday: Weekday, in week: Int) -> Double {
        1 - pose.oneMonth * (1 - days.share(of: Self.number(of: weekday, in: week)))
    }
}
