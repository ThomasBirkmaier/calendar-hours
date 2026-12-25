extension Design {
    /// What a finger has to do so that something happens.
    enum Touch {
        /// Faster than this, in points per second, the direction of a finger counts and not its
        /// place.
        static let quickSwipe = 160.0
        static let quickPull = 350.0
        /// After this way, in weeks, a swipe goes on to the next period.
        static let swipe = 0.4
        /// After this part of the way, a pull opens or closes the week.
        static let pull = 0.33
        /// So many periods away from its goal, a strip that runs has only a short way left.
        static let near = 2
        /// How much further than one week a swipe can pull the strip, in weeks.
        static let give = 0.25
        /// The most speed that a swipe hands over, in weeks per second.
        static let fastestSwipe = 8.0
        /// The most speed that a pull hands over, in whole ways per second.
        static let fastestPull = 6.0
        /// Slower than this, in weeks per second, the strip seems to rest, so a touch can be a tap.
        static let restingStrip = 0.6
        /// The same for the zoom, in ways from a few weeks to a quarter per second.
        ///
        /// Then no week that is seen lies more than half its width away from its place at rest.
        static let restingZoom = 0.4
        /// How long after the strip has come to rest, in seconds, a tap can still be that of the
        /// finger that has stopped it.
        static let leaving = 0.3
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
        static let onSite = 0.48
        static let settings = 0.51
        static let hours = 0.5
        /// One calendar that comes in place of the work, and one that gives way to another.
        static let calendar = 0.42
        static let betweenCalendars = 0.57
        /// The list of all calendars, and its lines from year to year.
        static let list = 0.48
        /// The glass under a finger.
        static let grasp = 0.307
        static let graspBounce = 0.45
    }
}

extension Spring {
    /// The spring with which one calendar on the strip gives way to another.
    static let betweenCalendars = Self(duration: Design.Movement.betweenCalendars, bounce: 0)

    /// Returns the spring for one of the numbers of a pose while the strip goes over some weeks.
    static func moving(_ part: Pose.Part, over weeks: Double) -> Self {
        typealias Movement = Design.Movement
        return switch part {
        case .week, .firstWeek, .lastWeek, .month:
            // All of them go alike, so the week at the cursor stays inside the month and the year.
            Self(
                duration: weeks > Movement.farWeek ? Movement.weekFromAfar : Movement.week,
                bounce: 0,
            )
        case .zoom: Self(duration: Movement.zoom, bounce: Movement.zoomBounce)
        case .opening: Self(duration: Movement.opening, bounce: 0)
        case .share, .monthOpen, .yearOpen:
            // The frame around a figure goes evenly from one to another one only with one spring.
            Self(duration: Movement.share, bounce: Movement.shareBounce)
        case .onSite: Self(duration: Movement.onSite, bounce: 0)
        case .settings: Self(duration: Movement.settings, bounce: 0)
        case .hours, .passing, .calendar, .calendarHours, .list, .lines: hours(part)
        case .grasp: Self(duration: Movement.grasp, bounce: Movement.graspBounce)
        }
    }

    /// Returns the spring for one of the numbers of a pose that say which hours are seen and how
    /// much room they have: those of the work, of one calendar or of all in a list.
    private static func hours(_ part: Pose.Part) -> Self {
        typealias Movement = Design.Movement
        return switch part {
        case .hours, .passing: Self(duration: Movement.hours, bounce: 0)
        case .calendar: Self(duration: Movement.calendar, bounce: 0)
        // The height of the longest block goes with the blocks of two calendars.
        case .calendarHours: .betweenCalendars
        default: Self(duration: Movement.list, bounce: 0)
        }
    }
}
