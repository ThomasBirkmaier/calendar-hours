public import Foundation
public import HoursCore

/// The whole state of the screen: where the person is and what is on its way there.
///
/// It changes only through steps and touches. What is seen at a moment is `pose(at:)`, and which
/// day the figures tell of is `day(at:)`.
public struct Screen: Hashable, Sendable {
    /// Where the person is, or where the picture goes to.
    public internal(set) var place: Place
    /// The day of today, which changes at midnight.
    public var today: Day
    /// The space, which changes with the window and with the size of the text.
    public var room: Room
    /// Whether the person wants less motion, so that everything is where it belongs at once.
    public var reducesMotion = false

    var motion: Motion
    /// The offset that the scroll view of the strip reported last, while it moves the strip.
    var offset: Double?
    /// From when on a touch on the strip can be a tap, because one that stops it is none.
    var tapsFrom = Date.distantPast
    /// What a finger above the strip holds.
    var grip: Grip?
    /// The width that a week had when two fingers took hold of it.
    var pinchedWidth: Double?

    /// When everything has come to rest, unless a finger holds something.
    public var restsFrom: Date { motion.restsFrom }

    /// The weeks that the strip shows while it frames a year.
    var weeksOfYear: ClosedRange<Int> { Weeks.touching(place.period(.year)) }

    /// The numbers that fingers hold.
    private var held: [Pose.Part] {
        let parts: [Pose.Part?] = [
            offset == nil ? nil : .week,
            grip.map { $0.axis == .across ? .week : .opening },
            pinchedWidth == nil ? nil : .zoom,
        ]
        return parts.compactMap(\.self)
    }

    /// Creates the screen at rest in the week of today.
    public init(today: Day, room: Room) {
        place = Place(today: today)
        self.today = today
        self.room = room
        motion = Motion(at: Pose(at: place))
    }

    /// Returns what is seen at a moment.
    public func pose(at moment: Date) -> Pose { motion.pose(at: moment) }

    /// Returns the day in the week under the cursor that says which week, month and year the
    /// figures tell of.
    ///
    /// While the strip runs, this is not yet the day that it runs to.
    public func day(at moment: Date) -> Day { day(in: pose(at: moment).nearestWeek) }

    /// Returns the week, the month or the year that the figures tell of at a moment.
    public func period(_ unit: Period.Unit, at moment: Date) -> Period {
        Period(unit, containing: day(at: moment))
    }

    /// Does what the person asks for and takes everything out of the hands that hold it.
    public mutating func take(_ step: Step, at moment: Date) {
        switch step {
        case .tap(let target): place.tap(target)
        case .visit(let week): read(day(in: week))
        case .day(let day):
            let isShown = place.showsDay && place.day == day
            read(day)
            place.showsDay = !isShown
        case .move(let count): place.move(by: count, today: today)
        case .today: read(today)
        case .back: place.goBack()
        }
        letGoOfAll()
        settle(at: moment)
    }

    /// Comes back to the front on a day.
    ///
    /// On another day than that of the last use, everything starts anew in the current week. On
    /// the same day, the person goes on at the same place. No finger holds anything any more,
    /// because the system may not have reported that it has left.
    public mutating func comeBack(on today: Day, at moment: Date) {
        letGoOfAll()
        if today != self.today {
            self.today = today
            place = Place(today: today)
            motion = Motion(at: Pose(at: place))
        }
        settle(at: moment)
    }

    /// Takes everything out of the hands that hold it.
    private mutating func letGoOfAll() {
        (offset, grip, pinchedWidth) = (nil, nil, nil)
        tapsFrom = .distantPast
    }
}

extension Screen {
    /// Sends everything that no finger holds to where the place wants it.
    mutating func settle(at moment: Date) {
        let goal = Pose(at: place)
        let seen = pose(at: moment)
        // A year rests on the screen, so another one replaces it and does not run past.
        let isReplaced =
            [seen.unit, place.unit] == [.year, .year] && !weeksOfYear.contains(seen.nearestWeek)
        for part in Pose.Part.allCases where !held.contains(part) {
            let isAtOnce = reducesMotion || (part == .week && isReplaced)
            motion.go(part, to: goal[part], at: moment, atOnce: isAtOnce)
        }
    }

    /// Makes a day the one that the person reads.
    ///
    /// The events of another day do not stay on show.
    mutating func read(_ day: Day) {
        guard day != place.day else { return }
        place.day = day
        place.showsDay = false
    }

    /// Returns the day that stands for a week.
    ///
    /// A day that was chosen in this week stays.
    func day(in week: Int) -> Day {
        guard week != Weeks.number(of: place.day) else { return place.day }
        let anchor = Weeks.anchor(of: Weeks.week(week), today: today)
        guard place.unit == .year, weeksOfYear.contains(week) else { return anchor }
        // The first and the last week of a year reach into its neighbours, but the year stays.
        let days = place.period(.year).days
        return min(max(anchor, days.lowerBound), days.upperBound)
    }
}
