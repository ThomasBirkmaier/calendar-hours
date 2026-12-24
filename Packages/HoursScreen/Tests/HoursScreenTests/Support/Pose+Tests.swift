import HoursCore

@testable import HoursScreen

extension Pose {
    /// Creates the pose at rest at a place while the longest week has some hours.
    init(at place: Place, hours: Double) {
        self.init(at: place)
        self.hours = hours
    }

    /// Returns the pose at rest with something open, by default on Wednesday, 14 October 2026.
    static func resting(_ open: Place.Open? = nil, on day: Day = Day(14, 10, 2_026)) -> Self {
        var place = Place(today: day)
        if let open { place.tap(open, today: day) }
        return Self(at: place)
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
    init(_ pose: Pose, width: Double = 440) {
        self.init(pose, in: Box(left: 0, top: 350, width: width, height: 220), on: .sharpest)
    }
}

extension Pixels {
    /// The pixels of a screen with three of them in a point.
    static let sharpest = Self(density: 3)
}
