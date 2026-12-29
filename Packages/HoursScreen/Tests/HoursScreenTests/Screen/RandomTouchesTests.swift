import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// Touches, steps and pinches in any order, as a restless hand and the system send them.
struct RandomTouchesTests {
    /// The most that a touch may move the picture at once.
    ///
    /// Nobody sees the last trace of a movement, which is left out.
    private struct Leap {
        static let trace = 6e-4
        /// The trace of a zoom in points, half a year away from the middle.
        static let tracePoints = 0.2
        var week = Self.trace
        var zoom = Self.trace
        var opening = Self.trace
        /// The way of a finger above the strip that pulls the years along, in points.
        var years = 0.0

        /// Returns the most that anything on the strip may move, in points, unless it zooms.
        func points(_ scale: StripScale) -> Double {
            zoom > Self.trace ? .infinity : max(week * scale.width, years) + Self.tracePoints
        }
    }

    /// What the fingers have reported last.
    private struct Hand {
        var offset = 0.0
        var way = 0.0
        var spread = 1.0
    }

    private static let opens: [Place.Open] = [
        .hours(.week), .hours(.month), .hours(.year), .attendance(.week), .attendance(.month),
        .attendance(.year), .settings(nil), .settings(.targets), .others(.week), .remaining,
        .settings(.goal), .settings(.others), .other(CalendarID("Training"), .week),
        .other(CalendarID("Study"), .month), .work(.month), .work(.year),
    ]

    /// What is known with and without a commute calendar.
    private static let news = [true, false]
        .map { isSelected in
            var scenario = Scenario()
            scenario.assign(isSelected ? .commute : nil, to: Scenario.commute)
            return scenario.unread
        }

    private static let journeys = Result { try Journeys() }

    private let journeys: Journeys

    init() throws {
        journeys = try Self.journeys.get()
    }

    @Test(arguments: 0..<50)
    func `nothing jumps, and in the end everything rests where the place wants it`(seed: Int) {
        var dice = Dice(seed + 1)
        var screen = Screen.on()
        var moment = start
        var hand = Hand()
        for _ in 0..<80 {
            moment += Double.random(in: 0...0.25, using: &dice)
            let (old, before) = (screen, screen.pose(at: moment))
            let leap = act(&screen, &hand, at: moment, &dice)
            let after = screen.pose(at: moment)
            if !replacesYear(old, by: screen, at: moment) {
                #expect(abs(after.week - before.week) <= leap.week)
                #expect(abs(after.month - before.month) <= Leap.trace)
                #expect(
                    points(from: old, to: screen, at: moment) <= leap.points(old.scale(at: moment))
                )
            }
            #expect(abs(after.zoom - before.zoom) <= leap.zoom)
            // A push can lead a little beyond the ends of the opening, which nobody sees.
            let openings = [before, after].map { $0.opening.part(of: 0...1) }
            #expect(abs(openings[1] - openings[0]) <= leap.opening)
            #expect(abs(after.share - before.share) <= Leap.trace)
            #expect(abs(after.grasp - before.grasp) <= Leap.trace)
            #expect(abs(after.settings - before.settings) <= Leap.trace)
            #expect(abs(after.list - before.list) <= Leap.trace)
            #expect(before.list == 0 || abs(after.lines - before.lines) <= Leap.trace)
            #expect(abs(after.calendar - before.calendar) <= Leap.trace)
            let parts = after.calendars.parts.merging(before.calendars.parts) { abs($0 - $1) }
            #expect(before.calendar == 0 || parts.values.allSatisfy { $0 <= Leap.trace })
            #expect(abs(after.onSite - before.onSite) <= Leap.trace)
            #expect(screen.place.countsDaysOnSite || !isAboutRates(screen.place.open))
            if [nil, .stay(nil)].contains(screen.journey) {
                #expect(screen.tellsOfWhatIsSeen(at: moment))
            }
        }
        screen.drag(.lost, at: moment)
        screen.pinch(.lost, at: moment)
        screen.scroll(.rested, at: moment)
        // A strip that shows a changed setting takes longer.
        #expect(screen.rests(soonAfter: moment, within: 4))
        // No touch before it keeps a tap from counting for good.
        let tap = moment + 5
        let cursor = screen.scale(at: tap).cursor
        #expect(screen.tappedWeek(at: cursor, tap) == Weeks.number(of: screen.place.day))
    }

    /// Returns whether something is open that nobody without a commute calendar can open.
    private func isAboutRates(_ open: Place.Open?) -> Bool {
        switch open {
        case .attendance, .remaining: true
        default: false
        }
    }

    /// Returns whether a step has put a year far away in the place of a whole one that rests there.
    ///
    /// A changed setting never does so.
    private func replacesYear(_ old: Screen, by new: Screen, at moment: Date) -> Bool {
        guard !new.isAway(at: moment) else { return false }
        let years = [old, new].map { $0.pose(at: moment).yearPlace.years }
        return old.pose(at: moment).year > 0.99 && abs(years[0] - years[1]) > 1.5
            && [old, new].allSatisfy { $0.place.unit == .year }
    }

    /// Returns how far the cursor and the week under it have moved on the strip.
    private func points(from old: Screen, to new: Screen, at moment: Date) -> Double {
        let week = Weeks.number(of: old.day(at: moment))
        let (before, after) = (old.scale(at: moment), new.scale(at: moment))
        return max(
            abs(after.cursor - before.cursor),
            abs(after.middle(of: week) - before.middle(of: week)),
        )
    }

    private func act(
        _ screen: inout Screen,
        _ hand: inout Hand,
        at moment: Date,
        _ dice: inout Dice,
    ) -> Leap {
        switch Int.random(in: 0..<17, using: &dice) {
        case 0:
            // Over the whole strip, so sometimes on the glass.
            let finger = Spot(left: .random(in: 0...440, using: &dice), top: 600)
            screen.scroll(.touched(hand.offset, finger: finger), at: moment)
        case 1...4:
            let way = Double.random(in: -120...120, using: &dice)
            let width = screen.scale(at: moment).width
            hand.offset += way
            screen.scroll(.moved(hand.offset), at: moment)
            return Leap(week: fastest * abs(way) / width + Leap.trace)
        case 5: screen.scroll(Bool.random(using: &dice) ? .lifted : .rested, at: moment)
        case 6 where screen.touch == nil:
            hand.offset = 0
            screen.scroll(.moved(0), at: moment)
        case 7...10: return drag(&screen, &hand, at: moment, &dice)
        case 11...13: return pinch(&screen, &hand, at: moment, &dice)
        case 14, 15: change(&screen, at: moment, &dice)
        default: step(&screen, at: moment, &dice)
        }
        return Leap()
    }

    private func drag(
        _ screen: inout Screen,
        _ hand: inout Hand,
        at moment: Date,
        _ dice: inout Dice,
    ) -> Leap {
        switch Int.random(in: 0..<4, using: &dice) {
        case 0:
            hand.way = 0
            screen.drag(.begins(Bool.random(using: &dice) ? .down : .across), at: moment)
        case 1: screen.drag(.ends(speed: .random(in: -2_000...2_000, using: &dice)), at: moment)
        default:
            let step = Double.random(in: -60...60, using: &dice)
            hand.way += step
            // The finger also leads on what is left of the movement that it has taken over.
            let more = 1 + abs(screen.grip?.rest ?? 0)
            screen.drag(.moves(hand.way), at: moment)
            return Leap(
                week: fastest * more * abs(step) / 56 + Leap.trace,
                // The way of a week that was pulled without days on site is a little shorter.
                opening: abs(step) / screen.room.way(onSite: 0) + Leap.trace,
                // On the way into a year of 53 weeks the strip goes on by one week more.
                years: more * abs(step) * 53 / 52,
            )
        }
        return Leap()
    }

    private func pinch(
        _ screen: inout Screen,
        _ hand: inout Hand,
        at moment: Date,
        _ dice: inout Dice,
    ) -> Leap {
        guard Int.random(in: 0..<3, using: &dice) > 0 else {
            hand.spread = 1
            let ends = [Pinch.begins, .begins, .ends, .lost]
            screen.pinch(ends.randomElement(using: &dice) ?? .lost, at: moment)
            return Leap()
        }
        let factor = Double.random(in: 0.7...1.4, using: &dice)
        hand.spread *= factor
        screen.pinch(.moves(hand.spread), at: moment)
        // The steps from zoom to zoom are at least as long as that from a week to a quarter.
        let zoom = abs(log(factor)) / log(56.0 / 38)
        // Wider weeks hold the cursor more.
        return Leap(week: 0.07 * zoom + Leap.trace, zoom: zoom + Leap.trace)
    }

    /// Changes a setting, or gives or takes the last commute calendar.
    private func change(_ screen: inout Screen, at moment: Date, _ dice: inout Dice) {
        guard Bool.random(using: &dice) else {
            Self.news.randomElement(using: &dice).map { screen.follow($0, at: moment) }
            return
        }
        let month = screen.today.month.advanced(by: Int.random(in: -12...12, using: &dice))
        let target = Journeys.target(Int.random(in: 20...35, using: &dice), from: month)
        screen.show(target, in: journeys.scenario.settings, journeys.facts, at: moment)
    }

    private func step(_ screen: inout Screen, at moment: Date, _ dice: inout Dice) {
        let open = Self.opens.randomElement(using: &dice) ?? .remaining
        let day = screen.today.advanced(by: Int.random(in: -900...900, using: &dice))
        let steps: [Step] = [
            .tap(open), .day(day), .move(Int.random(in: -3...3, using: &dice)), .today, .back,
            .rules, .title(EventTitle("Run")),
            .visit(week: Weeks.number(of: day)),
        ]
        screen.take(steps.randomElement(using: &dice) ?? .back, at: moment)
    }
}
