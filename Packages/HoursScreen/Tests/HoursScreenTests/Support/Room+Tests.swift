import HoursCore

@testable import HoursScreen

extension Room {
    /// The space of a window before its first layout.
    static let unknown = Self(size: Size(width: 0, height: 0), hasTitleBar: true)

    /// Creates the space of a window with a width and a height of 720, as a new one has.
    static func window(_ width: Double) -> Self { window(Size(width: width, height: 720)) }

    /// Creates the space of a window with a toolbar of 52, by default on a display of two pixels in
    /// a point.
    static func window(_ size: Size, density: Double = 2) -> Self {
        Self(
            size: Size(width: size.width, height: size.height - 52),
            density: density,
            hasTitleBar: true,
        )
    }

    /// Creates the space of a window whose pixels are so fine that nothing jumps from one to the
    /// next one.
    static func fine(_ width: Double) -> Self {
        Self(size: Size(width: width, height: 668), density: 60, hasTitleBar: true)
    }

    /// Returns the ways of the days in the column, each with a part of a row from 0 to 1.
    func opening(_ days: [Double]) -> WeekOpening { opening(days, Pose()) }

    /// Returns the scale of the strip at rest with something open, by default on Wednesday,
    /// 14 October 2026.
    ///
    /// A finger lets the glass grow by a part, which is 1 as soon as it has grown.
    func scale(
        _ open: Place.Open?,
        on day: Day = Day(14, 10, 2_026),
        grasp: Double = 0,
    ) -> StripScale {
        let pose = Pose.resting(open, on: day, in: arrangement).with(.grasp, grasp)
        return StripScale(
            pose,
            telling: day,
            in: stripSpace(pose),
            on: pixels,
        )
    }
}
