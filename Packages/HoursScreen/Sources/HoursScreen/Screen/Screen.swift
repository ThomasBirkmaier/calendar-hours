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
    public var today: Day {
        didSet { anchor() }
    }
    /// The space, which changes with the window and with the size of the text.
    public var room: Room
    /// Whether the person wants less motion, so that everything is where it belongs at once.
    public var reducesMotion = false

    /// Whether the calendars have been known since the start, so that it is decided whether the
    /// settings open on their own.
    var knowsWhetherFirstStart = false
    var motion: Motion
    /// How large the calendars without a role are in the newest picture.
    private var calendars = CalendarSizes.empty
    /// The touch that moves the strip or can still do so.
    var touch: StripTouch?
    /// When a touch or a click on the strip is no tap, or nil when each of them can be one.
    var noTaps: Range<Date>?
    /// What a finger above the strip holds.
    var grip: Grip?
    /// The width that a week had when two fingers took hold of it.
    var pinchedWidth: Double?

    /// The numbers that fingers hold.
    var held: [Pose.Part] {
        let parts = [
            touch == nil ? nil : .week, grip?.part, pinchedWidth == nil ? nil : .zoom,
        ]
        return parts.compactMap(\.self)
    }

    /// Whether the strip goes to a month or can stay there, as two fingers can whatever is open.
    private var showsMonth: Bool { place.unit == .month || pinchedWidth != nil }

    /// Where the picture comes to rest.
    private var goal: Pose {
        var pose = Pose(at: place)
        pose.hours = motion.goal(of: .hours)
        // A calendar that leaves the strip keeps its heights, and a list that closes its lines.
        pose.calendarHours =
            place.open?.calendar.map(calendars.hours) ?? motion.goal(of: .calendarHours)
        pose.lines =
            pose.list > 0 ? calendars.lines(in: place.day.month.year) : motion.goal(of: .lines)
        pose.grasp = touch?.isDown == true ? 1 : 0
        pose.passing = showsMonth ? 0 : motion.goal(of: .passing)
        return pose
    }

    /// Creates the screen at rest in the week of today.
    ///
    /// - Parameters:
    ///   - facts: What is known, also before the first reading.
    ///   - room: The space.
    public init(_ facts: Facts, room: Room) {
        today = facts.moment.today
        place = Place(today: today, countsDaysOnSite: facts.countsDaysOnSite)
        self.room = room
        motion = Motion(at: Pose(at: place))
    }

    /// Returns what is seen at a moment.
    public func pose(at moment: Date) -> Pose { motion.pose(at: moment) }

    /// Returns when everything comes to rest, or the distant past when it rests at a moment.
    ///
    /// What a finger holds counts as resting. The moment tells a movement of now from one that a
    /// clock which was set back has left in the future.
    public func restsFrom(at moment: Date) -> Date { motion.restsFrom(at: moment) }

    /// Returns the day in the week under the cursor that says which week, month and year the
    /// figures tell of.
    ///
    /// It is today or a Thursday and says nothing about a day that the person has chosen.
    /// While the strip runs, this is not yet the day that it runs to.
    public func day(at moment: Date) -> Day {
        day(in: pose(at: moment).nearestWeek, at: moment)
    }

    /// Returns the week, the month or the year that the figures tell of at a moment.
    public func period(_ unit: Period.Unit, at moment: Date) -> Period {
        Period(unit, containing: day(at: moment))
    }

    /// Does what the person asks for and takes everything out of the hands that hold it.
    public mutating func take(_ step: Step, at moment: Date) {
        letGoOfAll()
        if step == .rules, !place.showsRules {
            place.showsRules = true
        } else {
            go(step, at: moment)
            place.showsRules = false
        }
        settle(at: moment)
    }

    /// Goes where a step leads from what lies below the rules, or from the rules back to it.
    private mutating func go(_ step: Step, at moment: Date) {
        switch step {
        case .tap(let target): place.tap(target)
        case .visit(let week): read(day(in: week, at: moment))
        case .day(let day):
            let isShown = place.shownDay == day
            read(self.day(in: Weeks.number(of: day), at: moment))
            place.shownDay = isShown ? nil : day
        case .hours(let day): place.openHours(of: day)
        case .move(let count): place.move(by: count, today: today)
        case .today: place.goToToday(today)
        case .back, .rules: place.goBack()
        }
    }

    /// Lets the longest of all weeks of a picture fill the height of the strip.
    ///
    /// A reading knows only the years around the period on show, so another one can bring a longer
    /// week or miss the longest one. All columns then go to their new heights evenly.
    public mutating func fit(_ picture: StripPicture, at moment: Date) {
        motion.go(.hours, to: picture.mostHours, at: moment, atOnce: reducesMotion)
        calendars = picture.calendars.sizes
        for part in [Pose.Part.calendarHours, .lines] {
            motion.go(part, to: goal[part], at: moment, atOnce: reducesMotion)
        }
    }

    /// Takes over what is known.
    ///
    /// The app calls it with all new facts, in the same change in which it shows them. Once the
    /// last commute title has gone, the hours take the room of the rates, and what was open about
    /// days on site closes. So does a calendar that has got a role. The strip keeps framing the
    /// same week, month or year, and a finger keeps what it holds.
    public mutating func follow(_ facts: Facts, at moment: Date) {
        var next = place
        next.follow(facts)
        guard next != place else { return }
        place = next
        settle(at: moment)
    }

    /// Comes back to the front on a day.
    ///
    /// On another day than that of the last use, everything starts anew in the current week. On
    /// the same day, the person goes on at the same place. No finger holds anything any more,
    /// because the system may not have reported that it has left.
    public mutating func comeBack(on today: Day, at moment: Date) {
        letGoOfAll()
        noTaps = nil
        if today != self.today {
            self.today = today
            place = Place(today: today, countsDaysOnSite: place.countsDaysOnSite)
            motion = Motion(at: goal)
            knowsWhetherFirstStart = false
        }
        settle(at: moment)
    }

    /// Takes everything out of the hands that hold it.
    private mutating func letGoOfAll() {
        letGoOfStrip()
        (grip, pinchedWidth) = (nil, nil)
    }
}

extension Screen {
    /// Sends everything that no finger holds to where the place wants it.
    mutating func settle(at moment: Date) {
        anchor()
        let before = pose(at: moment)
        // Whether the strip passes a month is decided before anything of the month is seen.
        if before.hasNoMonth {
            let isOnWay = before.zoom != Pose(at: place).zoom
            motion.hold(.passing, at: isOnWay && !showsMonth ? 1 : 0)
        }
        let goal = goal
        var atOnce = reducesMotion ? Pose.Part.allCases : hiddenSizes(at: moment)
        let year = motion.goal(of: .firstWeek)
        if goal.firstWeek != year {
            var seen = before
            // A year that rests alone on the strip is replaced by another one, which does not run
            // past.
            if place.unit == .year, seen.year > Design.Strip.wholeYear, seen.firstWeek == year {
                atOnce += Pose.Part.time
            }
            // As long as nobody sees a year, the way begins in that of the week under the cursor.
            if seen.year == 0 {
                seen.show(period(.year, at: moment))
                for part in Pose.Part.year { motion.hold(part, at: seen[part]) }
            }
        }
        if let calendar = place.open?.calendar {
            motion.show(calendar, at: moment, atOnce: reducesMotion)
        }
        for part in Pose.Part.allCases where !held.contains(part) {
            motion.go(part, to: goal[part], at: moment, atOnce: atOnce.contains(part))
        }
    }

    /// Returns the sizes of what nobody sees yet, so that it comes in its own size.
    private func hiddenSizes(at moment: Date) -> [Pose.Part] {
        let sizes = [Pose.Part.calendar: Pose.Part.calendarHours, .list: .lines]
        let seen = pose(at: moment)
        return sizes.filter { motion.goal(of: $0.key) == 0 && seen[$0.key] == 0 }.map(\.value)
    }

    /// Returns whether a finger cannot lead the strip out of the year.
    ///
    /// Two fingers decide themselves how much time is seen, whatever is open.
    func staysInYear(at moment: Date) -> Bool {
        pinchedWidth == nil ? place.unit == .year : pose(at: moment).year > 0
    }

    /// Lets a week that no month and no year frames tell of the month and the year of today or of
    /// its Thursday.
    ///
    /// Two fingers may be on their way to a year, which then already stays.
    private mutating func anchor() {
        guard place.unit == .week, pinchedWidth == nil else { return }
        place.day = Weeks.anchor(in: Weeks.number(of: place.day), today: today)
    }

    /// Makes a day the one that says what the person reads.
    ///
    /// The events of a day do not stay on show in another week.
    mutating func read(_ day: Day) {
        guard day != place.day else { return }
        place.day = day
        place.shownDay = nil
    }

    /// Returns the day that stands for a week.
    ///
    /// The week that the person reads keeps its day, which can lie in an open month or year that
    /// begins in this week.
    func day(in week: Int, at moment: Date) -> Day {
        guard week != Weeks.number(of: place.day) else { return place.day }
        let anchor = Weeks.anchor(in: week, today: today)
        let year = place.period(.year)
        guard staysInYear(at: moment), Weeks.touching(year).contains(week) else { return anchor }
        // The first and the last week of a year reach into its neighbours, but the year stays.
        return min(max(anchor, year.days.lowerBound), year.days.upperBound)
    }
}
