import Foundation

/// The ways of all numbers of a pose.
struct Motion: Hashable {
    /// One track for each part of a pose, in the order of the parts.
    private var tracks: [Track]

    /// Creates the motion that rests in a pose.
    init(at pose: Pose) {
        tracks = Pose.Part.allCases.map { Track(at: pose[$0]) }
    }

    /// Returns the pose at a moment.
    func pose(at moment: Date) -> Pose {
        Pose.Part.allCases.reduce(into: Pose()) { $0[$1] = self[$1].state(at: moment).value }
    }

    /// Returns when everything comes to rest, or the distant past when it rests at a moment.
    func restsFrom(at moment: Date) -> Date {
        tracks.map { $0.restsFrom(at: moment) }.reduce(.distantPast, max)
    }

    /// Returns how much one of the numbers changes in a second.
    func speed(of part: Pose.Part, at moment: Date) -> Double {
        self[part].state(at: moment).speed
    }

    /// Returns where one of the numbers comes to rest, or where it is held.
    func goal(of part: Pose.Part) -> Double { self[part].goal }

    /// Sends a number to where it belongs, or puts it there at once.
    ///
    /// A number that is there or on its way there is left alone.
    mutating func go(_ part: Pose.Part, to goal: Double, at start: Date, atOnce isAtOnce: Bool) {
        guard self[part].goal != goal else { return }
        if isAtOnce {
            hold(part, at: goal)
        } else {
            release(part, to: goal, speed: nil, at: start)
        }
    }

    /// Lets one of the numbers go with the speed of the finger, or with its own.
    mutating func release(_ part: Pose.Part, to goal: Double, speed: Double?, at start: Date) {
        let way = abs(goal - self[part].state(at: start).value)
        self[part].go(to: goal, by: .moving(part, over: way), at: start, speed: speed)
    }

    /// Holds one of the numbers under the finger.
    mutating func hold(_ part: Pose.Part, at value: Double) {
        self[part].hold(at: value)
    }

    private subscript(part: Pose.Part) -> Track {
        get { tracks[part.rawValue] }
        set { tracks[part.rawValue] = newValue }
    }
}
