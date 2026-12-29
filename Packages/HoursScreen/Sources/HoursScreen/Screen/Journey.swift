import Foundation
import HoursCore

/// A way of the strip that no hand has begun, so that the figures do not follow the cursor.
enum Journey: Hashable {
    /// To the place, of which the figures already tell.
    case home
    /// To the week that a changed setting changes, then home.
    case visit(Visit)
    /// The end of a visit that a hand has taken over. The strip stays where the hand leads it, also
    /// for a time after it has left, or for as long as nil says that it is still there. Meanwhile
    /// the figures follow the cursor.
    case stay(Range<Date>?)

    /// Whether the strip leaves the year above which the settings stand, for as long as it is away.
    var leavesYear: Bool { if case .visit(let visit) = self { !visit.staysInYear } else { true } }

    /// Returns whether the strip shows weeks because a changed setting has led it there, whatever
    /// the place frames.
    func isAway(at moment: Date) -> Bool {
        switch self {
        case .home: false
        case .visit(let visit): visit.time.contains(moment)
        case .stay(let time): time?.contains(moment) ?? true
        }
    }
}

extension Journey {
    /// What the figures tell of while the strip shows the week that a changed setting changes.
    struct Visit: Hashable {
        /// The day of which they told before.
        let last: Day
        /// The day that stands for the week which the setting changes.
        let day: Day
        /// When the strip is so near that the figures take the name of the week.
        let nears: Date
        /// When it arrives, and all figures and marks turn to what is known since the change.
        let arrives: Date
        /// The time until it sets out for the way home.
        let time: Range<Date>
        /// Whether the strip goes on showing the whole year, where only its cursor sets out.
        let staysInYear: Bool

        /// Returns the day that says which week the figures tell of.
        func day(at moment: Date) -> Day { moment < nears ? last : day }
    }
}
