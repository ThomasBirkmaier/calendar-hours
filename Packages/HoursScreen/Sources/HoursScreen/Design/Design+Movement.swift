extension Design {
    /// What a finger has to do so that something happens.
    enum Touch {
        /// Slower than this, in weeks per second, the strip seems to rest, so a touch can be a tap.
        static let restingStrip = 0.6
    }

    /// How long the numbers of the picture take to their goals, in seconds, and how far some of
    /// them swing.
    enum Movement {
        static let week = 0.48
        /// A way of more weeks than this takes longer, so that the eye can follow it.
        static let farWeek = 6.0
        static let weekFromAfar = 0.78
        static let zoom = 0.48
        static let zoomBounce = 0.05
        static let opening = 0.61
        static let share = 0.48
        static let shareBounce = 0.1
        static let settings = 0.51
    }
}

extension Spring {
    /// Returns the spring for one of the numbers of a pose on a way of some length.
    static func moving(_ part: Pose.Part, over way: Double) -> Self {
        typealias Movement = Design.Movement
        return switch part {
        case .week where way > Movement.farWeek: Self(duration: Movement.weekFromAfar, bounce: 0)
        case .week: Self(duration: Movement.week, bounce: 0)
        case .zoom: Self(duration: Movement.zoom, bounce: Movement.zoomBounce)
        case .opening: Self(duration: Movement.opening, bounce: 0)
        case .share: Self(duration: Movement.share, bounce: Movement.shareBounce)
        case .settings: Self(duration: Movement.settings, bounce: 0)
        }
    }
}
