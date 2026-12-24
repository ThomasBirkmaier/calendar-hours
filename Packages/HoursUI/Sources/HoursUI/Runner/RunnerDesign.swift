/// The lengths of the runner, in points.
///
/// Each group has the width, the radius of the corners, the width of the rim, and how far the
/// runner reaches below the line on which the weeks stand.
enum RunnerDesign {
    /// The runner over a week.
    enum Week {
        static let width = 64.0
        static let radius = 16.0
        static let rim = 9.5
        static let foot = 26.0
    }

    /// The runner over a week while the strip shows a quarter.
    enum Month {
        static let width = 41.0
        static let radius = 8.0
        static let rim = 7.0
        static let foot = 26.0
    }

    /// The runner over the weeks around the cursor while the strip shows a year.
    enum Year {
        static let width = 25.0
        static let radius = 8.0
        static let rim = 5.0
        static let foot = 5.0
    }
}
