import HoursCore

/// How far the weeks and days have their full tone, from 0 to 1, in one of the two drawings of the
/// strip.
///
/// Beside the glass, what belongs to the month or the year that is read stands out a little. Below
/// the glass everything has its full tone.
struct Nearness {
    private let pose: Pose
    private let framed: Framed
    private let isOnGlass: Bool

    /// Creates the nearness for the drawing below the glass or for the one beside it.
    init(_ pose: Pose, isOnGlass: Bool) {
        self.pose = pose
        self.isOnGlass = isOnGlass
        framed = Framed(pose)
    }

    /// Returns the nearness of a week.
    func week(_ number: Int) -> Double {
        let place = Double(number)
        // Among full bars alone it would hide which week is read.
        let inYear = Design.Nearness.inYear * pose.onSite
        let most = Design.Nearness.inMonth.mixed(with: inYear, pose.framesYear)
        let beside = framed.weeks.share(of: place) * most * pose.framing
        // In a year several weeks lie below the glass, and only the one at the cursor is read.
        let below = 1.0.mixed(with: max(beside, 1 - abs(place - pose.week)), pose.year)
        return isOnGlass ? below : beside
    }

    /// Returns the nearness of a day.
    func day(_ weekday: Weekday, in number: Int) -> Double {
        week(number) * framed.share(of: weekday, in: number)
    }
}
