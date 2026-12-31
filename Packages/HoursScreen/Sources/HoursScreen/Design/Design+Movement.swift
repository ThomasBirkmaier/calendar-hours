extension Design {
    /// What a finger has to do so that something happens.
    enum Touch {
        /// Faster than this, in points per second, the direction of a finger counts and not its
        /// place.
        static let quickSwipe = 160.0
        static let quickPull = 350.0
        /// After this way, in weeks, a swipe goes on to the next period.
        static let swipe = 0.4
        /// After this way, in points, a strip that a hand has pulled aside goes on to the next
        /// year.
        static let year = 80.0
        /// A finger gets hold of the narrow glass over a year as if it were as wide as this.
        static let glass = 44.0
        /// After this part of the way, a pull opens or closes the week.
        static let pull = 0.33
        /// So many periods away from its goal, a strip that runs has only a short way left.
        static let near = 2
        /// How much further than one week a swipe can pull the strip, in weeks.
        static let give = 0.25
        /// The most speed that a swipe hands over, in weeks per second.
        static let fastestSwipe = 8.0
        /// The same to another year, in ways that are left per second.
        static let fastestYear = 8.0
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

    /// The short hold of the cursor at each week.
    enum Hold {
        /// How much slower the strip goes in the middle of a week, as a part of its speed.
        static let depth = 0.5
        /// As narrow as this, as a part of its width in a quarter, a week does not hold the cursor.
        static let narrowest = 0.8
        /// At this speed, in weeks per second, the hold is half as deep.
        static let speed = 14.0
        /// How long the strip remembers the speed of its momentum, in seconds.
        static let memory = 0.1
    }

    /// How the strip runs on after a hand that no scroll view follows.
    enum Glide {
        /// How long the push of the hand carries it on, in seconds of its speed.
        static let reach = 0.34
        /// The least and the most time after which a third of the way is left, in seconds.
        static let memory = 0.16...0.55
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
        /// What goes with a missing calendar and is no figure.
        static let known = 0.42
        static let settings = 0.51
        static let hours = 0.5
        /// One calendar that comes in place of the work, and one that gives way to another.
        static let calendar = 0.42
        static let betweenCalendars = 0.57
        /// The list of all calendars, its lines from year to year, and the titles of one of them.
        ///
        /// The list and the titles make room in the same way, so one takes the place of the other
        /// without a change of the rows above both.
        static let list = 0.48
        /// The glass under a finger.
        static let grasp = 0.307
        static let graspBounce = 0.45
    }
}

extension Design {
    /// The ways of the strip that no hand has begun.
    enum Journey {
        /// At the start the strip comes from so many weeks before the present one.
        static let startWeeks = 1.0
        static let start = 0.37
        /// How long the line of the week takes to fill at the start, and the speed at which it
        /// begins, in whole lines per second.
        static let filling = 0.42
        static let fillingSpeed = 7.1
        /// To a week that a changed setting changes.
        static let visit = 0.48
        /// So many weeks before it, the figures take its name.
        static let near = 1.5
        /// So near to the week, and to the width of a week in the zoom, the strip has arrived.
        static let arrivalWeeks = 0.12
        static let arrivalZoom = 0.15
        /// How long the strip stays there.
        static let look = 1.05
        static let home = 0.7
        /// How long the columns take to their new heights.
        static let renewal = 0.573
    }
}

extension Spring {
    /// The glass under a finger for a person who wants less motion.
    static let calmGrasp = Self(duration: Design.Movement.grasp, bounce: 0)
    /// The spring with which one calendar on the strip gives way to another.
    static let betweenCalendars = Self(duration: Design.Movement.betweenCalendars, bounce: 0)

    /// Returns the spring for one of the numbers of a pose while the strip goes over some weeks.
    static func moving(_ part: Pose.Part, over weeks: Double) -> Self {
        typealias Movement = Design.Movement
        return switch part {
        case .week, .lead, .firstWeek, .lastWeek, .month:
            // All of them go alike, so the week at the cursor stays inside the month and the year.
            Self(
                duration: weeks > Movement.farWeek ? Movement.weekFromAfar : Movement.week,
                bounce: 0,
            )
        case .zoom: Self(duration: Movement.zoom, bounce: Movement.zoomBounce)
        case .opening, .page, .sheet:
            // Another arrangement comes as the days of the week do.
            Self(duration: Movement.opening, bounce: 0)
        case .share, .weekFramed, .monthOpen, .yearOpen, .monthShare, .yearShare:
            // The frame around a figure goes evenly from one to another one only with one spring.
            Self(duration: Movement.share, bounce: Movement.shareBounce)
        case .settings: Self(duration: Movement.settings, bounce: 0)
        case .onSite, .daysKnown, .renewal, .lastRenewal, .filling: news(of: part)
        case .hours, .passing, .evenness, .calendar, .calendarHours, .list, .lines, .events:
            hours(part)
        case .grasp, .pace: hand(part)
        }
    }

    /// Returns the spring for one of the numbers of a pose that say what a hand does to the strip.
    private static func hand(_ part: Pose.Part) -> Self {
        typealias Movement = Design.Movement
        return part == .grasp
            ? Self(duration: Movement.grasp, bounce: Movement.graspBounce)
            : Self(memory: Design.Hold.memory)
    }

    /// Returns the spring for what changes with the figures and not with the place.
    private static func news(of part: Pose.Part) -> Self {
        let duration =
            switch part {
            case .onSite: Design.Movement.onSite
            case .daysKnown: Design.Movement.known
            case .filling: Design.Journey.filling
            default: Design.Journey.renewal
            }
        return Self(duration: duration, bounce: 0)
    }

    /// Returns the spring for one of the numbers of a pose that say which hours are seen and how
    /// much room they have: those of the work, of one calendar with its events or of all in a list.
    private static func hours(_ part: Pose.Part) -> Self {
        typealias Movement = Design.Movement
        return switch part {
        case .hours, .passing, .evenness: Self(duration: Movement.hours, bounce: 0)
        case .calendar: Self(duration: Movement.calendar, bounce: 0)
        // The height of the longest block goes with the blocks of two calendars.
        case .calendarHours: .betweenCalendars
        default: Self(duration: Movement.list, bounce: 0)
        }
    }
}
