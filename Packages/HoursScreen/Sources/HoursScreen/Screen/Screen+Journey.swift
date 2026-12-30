public import Foundation
public import HoursCore

extension Screen {
    private typealias Ways = Design.Journey

    /// Shows on the strip what a change of the settings changes, when that is a week.
    ///
    /// The strip goes to the first week that the change counts for, stays there for a moment and
    /// goes home to the present week. Every other change is seen in place, and so is each one while
    /// a hand holds the strip or the screen is a list. It also ends a journey: all that is known is
    /// seen at once, and the strip goes home.
    ///
    /// In a window it goes home to the week that the person reads.
    ///
    /// - Parameters:
    ///   - change: The change, for which the app calls it once.
    ///   - settings: What was on show before the change.
    ///   - facts: What was known before the change.
    ///   - moment: When the person has made the change.
    public mutating func show(
        _ change: SettingsChange,
        in settings: SettingsDocument,
        _ facts: Facts,
        at moment: Date,
    ) {
        guard place.isInSettings, held.isEmpty, !reducesMotion, room.fits else { return }
        if let day = change.firstDay(in: settings, facts, at: moment) {
            visit(Weeks.number(of: day), at: moment)
        } else if case .visit(let visit) = journey, visit.time.contains(moment) {
            _ = planHome(at: moment, after: moment)
            renew(at: moment, after: moment)
            journey = .home
        }
    }

    /// Sends the strip to a week, from where it is seen, and later home.
    ///
    /// Where the days of the week always stand, the weeks of a year are wide enough to be read. So
    /// the year stays, and only the cursor goes to a week of it.
    private mutating func visit(_ week: Int, at moment: Date) {
        let last = day(at: moment)
        place.goToToday(home)
        let isInYear = Weeks.touching(place.period(.year)).contains(week)
        let staysInYear = room.arrangement.isWide && isInYear
        let there = Spring(duration: Ways.visit, bounce: 0)
        motion.send(.week, to: Double(week), by: there, at: moment)
        let zoom = staysInYear ? rest.zoom : Pose.zooms.lowerBound
        motion.release(.zoom, to: zoom, speed: nil, at: moment)
        if !showsMonth {
            // It passes the month on both ways. One that is still seen does not go at once.
            let seen = pose(at: moment)
            motion.go(.passing, to: 1, at: moment, atOnce: seen.hasNoMonth)
            motion.go(.evenness, to: 1, at: moment, atOnce: seen.isAtEndOfZooms)
        }
        exchangeYear(at: moment)
        let arrives = max(
            motion.arrival(of: .week, within: Ways.arrivalWeeks, at: moment),
            motion.arrival(of: .zoom, within: Ways.arrivalZoom, at: moment),
        )
        journey = .visit(
            Journey.Visit(
                last: last,
                day: Weeks.anchor(in: week, today: today),
                nears: motion.arrival(of: .week, within: Ways.near, at: moment),
                arrives: arrives,
                time: planHome(at: arrives + Ways.look, after: moment),
                staysInYear: staysInYear,
            )
        )
        renew(at: arrives, after: moment)
    }

    /// Returns whether the figures still tell of the facts that were on show when the strip set out
    /// for the week that a changed setting changes.
    ///
    /// The app keeps these facts as long as this is true, also when a second change comes on the
    /// way: then nobody has seen the first one yet, and both turn in the frame in which the strip
    /// arrives. The marks of the strip wait on their own.
    public func tellsOfLastFacts(at moment: Date) -> Bool { arrival(after: moment) != nil }

    /// Returns when the strip arrives at the week that a setting changes, or nil when it is on no
    /// such way.
    func arrival(after moment: Date) -> Date? {
        guard case .visit(let visit) = journey, visit.time.contains(moment), moment < visit.arrives
        else { return nil }
        return visit.arrives
    }

    /// Returns the day that the figures tell of on a way that no hand has begun, or nil when they
    /// follow the cursor.
    func dayOfJourney(at moment: Date) -> Day? {
        switch journey {
        case .visit(let visit) where visit.time.contains(moment): visit.day(at: moment)
        case .stay where isAway(at: moment), nil: nil
        default: place.day
        }
    }

    /// Returns whether a changed setting has led the strip to some weeks, whatever is open.
    func isAway(at moment: Date) -> Bool { journey?.isAway(at: moment) == true }

    /// Gives the strip to a hand, which ends a journey at once.
    ///
    /// The strip stays among the weeks to which a changed setting has led it. In a year that is
    /// still there, the person reads the week under the cursor.
    mutating func handOver(at moment: Date) {
        let hasLeft = isAway(at: moment) && journey?.leavesYear == true
        endJourney(at: moment)
        guard hasLeft else { return }
        journey = .stay(nil)
        exchangeYear(at: moment)
    }

    /// Ends a journey, so that the figures follow the cursor and all that is known is seen at once.
    ///
    /// The line of the week does not jump to the cursor with them. It goes there evenly.
    mutating func endJourney(at moment: Date) {
        guard journey != nil else { return }
        let lead = pose(at: moment).lead
        motion.forgetPlans(of: Pose.Part.journey, at: moment)
        journey = nil
        motion.hold(.lead, at: lead)
        motion.go(.lead, to: 0, at: moment, atOnce: reducesMotion)
    }

    /// Leads the strip home some time after a hand that has ended a visit has left it.
    ///
    /// A strip that the hand has thrown already goes to a whole week, and the look begins there.
    mutating func leaveStay(at moment: Date) {
        let look = motion.arrival(of: .week, within: Ways.near, at: moment)
        let goal = motion.goal(of: .week)
        if goal != goal.rounded() {
            motion.release(.week, to: goal.rounded(), speed: nil, at: moment)
        }
        journey = .stay(planHome(at: look + Ways.look, after: moment))
    }

    /// Lets the columns and their scale go to what is known now, later than all else.
    mutating func renew(at start: Date, after now: Date) {
        for part in [Pose.Part.renewal, .hours] {
            let spring = Spring.moving(part, over: 0)
            motion.plan(part, to: goal[part], by: spring, at: start, after: now)
        }
    }

    /// Lets the year of the place take the strip as soon as nobody sees a year any more.
    ///
    /// Another one may be on show when the strip sets out for a week, and that one goes with it.
    private mutating func exchangeYear(at moment: Date) {
        let home = rest
        let unseen = motion.arrival(of: .zoom, within: Pose.quarter, at: moment)
        for part in Pose.Part.year {
            motion.plan(
                part,
                to: home[part],
                by: .moving(part, over: 0),
                at: unseen,
                after: moment,
            )
        }
        motion.go(.month, to: home.month, at: moment, atOnce: false)
    }

    /// Plans the way home from the weeks to which a changed setting has led the strip.
    ///
    /// - Returns: The time until then.
    private mutating func planHome(at start: Date, after now: Date) -> Range<Date> {
        let home = rest
        let way = Spring(duration: Ways.home, bounce: 0)
        motion.plan(.week, to: home.week, by: way, at: start, after: now)
        motion.plan(.zoom, to: home.zoom, by: .moving(.zoom, over: 0), at: start, after: now)
        // The time also has a beginning, so that a clock which is set back ends the visit.
        return now - Track.lateness..<start
    }
}
