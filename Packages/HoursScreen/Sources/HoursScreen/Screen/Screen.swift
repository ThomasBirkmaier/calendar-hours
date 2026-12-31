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
    public internal(set) var room: Room
    /// Whether the person wants less motion, so that everything is where it belongs at once.
    public var reducesMotion = false

    /// How many pages of the list of all other calendars have been turned since the start.
    ///
    /// It never goes back, so a view can tell a page that was turned from a list that opens anew.
    public private(set) var turnedPages = 0
    /// How many of them had been turned when the list was opened last.
    private var pagesBefore = 0

    /// Whether the calendars have been known since the start, so that it is decided whether the
    /// settings open on their own.
    var knowsWhetherFirstStart = false
    /// The hours that fill the height of the strip, or nil before the first picture.
    var hours: Double?
    /// Whether a cause withholds the days on site.
    var withholdsDays = false
    /// Whether days on site have gone out of use while the grid of days was open.
    private var hadOpenGrid = false
    var motion: Motion
    /// The way of the strip on which the figures do not follow the cursor, or nil.
    ///
    /// It is not taken away when it is over, because by then it says the same as nil.
    var journey: Journey?
    /// How large the other calendars are in the newest picture.
    var calendars = CalendarSizes.empty
    /// The touch that moves the strip or can still do so.
    var touch: StripTouch?
    /// When a touch of the strip is no tap, or nil when each of them can be one.
    var noTaps: Range<Date>?
    /// What a finger above the strip holds.
    var grip: Grip?
    /// The width that a week had when two fingers took hold of it.
    var pinchedWidth: Double?

    /// How many pages of the list of all other calendars have been turned since it was opened.
    public var listPage: Int { turnedPages - pagesBefore }

    /// The numbers that fingers hold.
    var held: [Pose.Part] {
        let strip = touch.map { $0.pull == nil ? [Pose.Part.week] : Pose.Part.year } ?? []
        return strip + (grip?.parts ?? []) + (pinchedWidth == nil ? [] : Pose.Part.pinched)
    }

    /// The pose of the place alone.
    var rest: Pose { Pose(at: place, in: room.arrangement) }

    /// Where the picture comes to rest, with the sizes of what the newest reading has.
    var goal: Pose {
        var pose = rest
        pose.hours = hours ?? pose.hours
        pose.daysKnown = withholdsDays ? 0 : 1
        // A calendar that leaves the strip keeps its heights, and a list that closes its lines.
        pose.calendarHours =
            place.calendarOnStrip.map(calendars.hours) ?? motion.goal(of: .calendarHours)
        pose.lines =
            pose.list > 0 ? calendars.lines(beside: place.day) : motion.goal(of: .lines)
        pose.grasp = touch?.hand == .onGlass ? 1 : 0
        pose.passing = showsMonth ? 0 : motion.goal(of: .passing)
        pose.evenness = pose.passing
        if journey == .stay(nil) { pose.zoom = Pose.zooms.lowerBound }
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
        motion = Motion(at: Pose(at: place, in: room.arrangement))
    }

    /// Returns what is seen at a moment.
    ///
    /// Each week holds the cursor for a short moment, so the strip is seen a little beside the
    /// place to which it has been brought.
    public func pose(at moment: Date) -> Pose {
        var pose = motion.pose(at: moment)
        let speed = abs(motion.speed(of: .week, at: moment)) + pose.pace
        pose.week = dial(in: pose, speed: speed).seen(from: pose.week)
        pose.tellsOfLastFacts = tellsOfLastFacts(at: moment)
        pose.leavesOpenGrid = hadOpenGrid && pose.share > 0
        if let day = dayOfJourney(at: moment) {
            pose.lead = Double(Weeks.number(of: day)) - pose.week
        }
        return pose
    }

    /// Returns when everything comes to rest, or the distant past when it rests at a moment.
    ///
    /// What a finger holds counts as resting. The moment tells a movement of now from one that a
    /// clock which was set back has left in the future.
    public func restsFrom(at moment: Date) -> Date { motion.restsFrom(at: moment) }

    /// Returns the day in the week under the cursor that says which week, month and year the
    /// figures tell of.
    ///
    /// It is today or a Thursday, or in an open year its first or last day, and says nothing about
    /// a day that the person has chosen. While the strip runs, this is not yet the day that it runs
    /// to. Only on a way that no hand has begun the figures already tell of its goal.
    public func day(at moment: Date) -> Day { day(at: moment, seen: pose(at: moment)) }

    /// Returns the same day for what is seen at the moment.
    func day(at moment: Date, seen pose: Pose) -> Day {
        dayOfJourney(at: moment) ?? day(inYearOf: pose, day(in: pose.nearestWeek, at: moment))
    }

    /// Returns the week, the month or the year that the figures tell of at a moment.
    public func period(_ unit: Period.Unit, at moment: Date) -> Period {
        Period(unit, containing: day(at: moment))
    }

    /// Does what the person asks for and takes everything out of the hands that hold it.
    public mutating func take(_ step: Step, at moment: Date) {
        closePassedTitle(at: moment)
        letGoOfAll()
        if step.goesThroughTime { endJourney(at: moment) }
        let last = place
        if step == .rules, !place.showsRules {
            place.showsRules = true
        } else {
            go(step, at: moment)
            place.showsRules = false
        }
        // A list that closes keeps its page as long as something is seen of it.
        if place.hasList, !last.hasList { turnListBack() }
        if last.isInSettings, !place.isInSettings, !step.goesThroughTime {
            // The place is where every change can be read, so nobody has to wait for it.
            endJourney(at: moment)
            journey = .home
        }
        settle(at: moment)
    }

    /// Shows the next page of the list of all other calendars.
    ///
    /// The list keeps its page while the titles of one of them or the settings take its place.
    public mutating func turnList() { turnedPages += 1 }

    /// Shows the first page of the list again.
    mutating func turnListBack() { pagesBefore = turnedPages }

    /// Goes where a step leads from what lies below the rules, or from the rules back to it.
    private mutating func go(_ step: Step, at moment: Date) {
        switch step {
        case .tap(let target): tap(target)
        case .hours(let day): place.openHours(of: day, in: room.arrangement)
        case .title(let title): place.toggle(title, in: period(place.unit, at: moment))
        case .frame(let unit): frame(unit)
        case .move(let count): place.move(by: count, of: place.unit, today: today)
        case .today: place.goToToday(today)
        case .back, .rules, .close: leave(by: step)
        case .visit, .day, .event, .nextEvent: read(step, at: moment)
        }
    }

    /// Closes the last thing that has been opened, or all of them.
    private mutating func leave(by step: Step) {
        if step == .close {
            place.close(home: home)
        } else {
            place.goBack(home: home, in: room.arrangement)
        }
    }

    /// Closes what is open and not known any more.
    ///
    /// The app calls it with all new facts, in the same change in which it shows them. Once the
    /// last commute calendar has lost its role, the hours take the room of the rates, and what was
    /// open about days on site closes. So do the titles of a calendar that is no other one any more
    /// and those of the work once one of its calendars is missing, also below the settings, the
    /// question for the other calendars without any, and the events of a day without a row. The
    /// strip keeps framing the same week, month or year, and a finger keeps what it holds.
    public mutating func follow(_ facts: Facts, at moment: Date) {
        let last = (place, withholdsDays)
        place.follow(facts)
        withholdsDays = facts.cause != nil
        guard (place, withholdsDays) != last else { return }
        if last.0.countsDaysOnSite != place.countsDaysOnSite {
            // The new picture comes later, when the grid is already about to close.
            let isOpen = pose(at: moment).share >= Design.Column.gridIsOpen
            hadOpenGrid = isOpen && !place.countsDaysOnSite
        }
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
            place.restart(on: today)
            journey = nil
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
    /// Lets the person read the week that a hand has brought under the cursor.
    ///
    /// Among the weeks to which a changed setting has led the strip, the place stays that at home.
    mutating func readWeek(at moment: Date) {
        if !isAway(at: moment) { read(day(at: moment)) }
    }

    /// Returns whether a finger cannot lead the glass out of the year.
    ///
    /// Two fingers decide themselves how much time is seen, whatever is open.
    func staysInYear(at moment: Date) -> Bool {
        pinchedWidth == nil ? unit(at: moment) == .year : pose(at: moment).year > 0
    }

    /// Returns the length of the period that the strip frames at a moment.
    ///
    /// Unlike that of the place, it knows the weeks to which a changed setting has led the strip.
    public func unit(at moment: Date) -> Period.Unit {
        isAway(at: moment) && journey?.leavesYear == true ? .week : place.unit
    }

    /// Lets a week that no month and no year frames tell of the month and the year of today or of
    /// its Thursday.
    ///
    /// Two fingers may be on their way to a year, which then already stays.
    mutating func anchor() {
        guard place.unit == .week, pinchedWidth == nil else { return }
        place.day = Weeks.anchor(in: Weeks.number(of: place.day), today: today)
    }

    /// Makes a day the one that says what the person reads.
    ///
    /// The events of a day do not stay on show in another week.
    mutating func read(_ day: Day) {
        guard day != place.day else { return }
        place.day = day
        place.hideDay()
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
