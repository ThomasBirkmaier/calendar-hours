import HoursCore

@testable import HoursScreen

extension Pose {
    /// The same without what says of what the figures tell, which can change at once.
    var withoutFigures: Self {
        var pose = with(.lead, 0)
        pose.tellsOfLastFacts = false
        return pose
    }

    /// Creates the pose at rest at a place in the column.
    init(at place: Place) { self.init(at: place, in: .column) }

    /// Creates the pose at rest at a place while the longest week has some hours.
    init(at place: Place, hours: Double) {
        self.init(at: place)
        self.hours = hours
    }

    /// Returns the pose at rest with something open, by default on Wednesday, 14 October 2026, in
    /// the column.
    static func resting(
        _ open: Place.Open? = nil,
        on day: Day = Day(14, 10, 2_026),
        in arrangement: Arrangement = .column,
    ) -> Self {
        var place = Place(today: day)
        if let open { place.tap(open, today: day) }
        return Self(at: place, in: arrangement)
    }

    /// Returns the pose with one of its numbers changed.
    func with(_ part: Part, _ value: Double) -> Self {
        var pose = self
        pose[part] = value
        return pose
    }
}

extension StripScale {
    /// Creates the scale on a strip 220 high, whose columns stand at 570.
    ///
    /// The figures tell of a day, by default of the Thursday in the week under the cursor.
    init(_ pose: Pose, telling day: Day? = nil, width: Double = 440) {
        self.init(
            pose,
            telling: day ?? Weeks.thursday(of: pose.nearestWeek),
            in: Box(left: 0, top: 350, width: width, height: 220),
            on: .sharpest,
        )
    }

    /// Creates the scale on a strip of a phone.
    init(_ pose: Pose, telling day: Day, in frame: Box, on pixels: Pixels) {
        let growth = frame.width.part(of: Design.Screen.widths)
        self.init(
            pose,
            telling: day,
            in: StripSpace(
                across: frame,
                grown: growth,
                above: Design.Column.gridHead.phone,
            ),
            on: pixels,
        )
    }
}

extension Nearness {
    /// Creates the nearness on the strip of a phone.
    init(_ pose: Pose, isOnGlass: Bool) {
        self.init(on: StripScale(pose), isOnGlass: isOnGlass, pointed: [:])
    }
}

extension Pixels {
    /// The pixels of a screen with three of them in a point.
    static let sharpest = Self(density: 3)
}
