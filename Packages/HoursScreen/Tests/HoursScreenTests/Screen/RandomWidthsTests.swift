import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// A window whose edge moves between steps and pinches in any order.
struct RandomWidthsTests {
    private static let training = CalendarID("Training")
    private static let opens: [Place.Open] = [
        .hours(.week), .hours(.month), .hours(.year), .attendance(.week), .attendance(.year),
        .remaining, .others(.week), .others(.month), .other(training, .week),
        .settings(nil), .settings(.goal),
    ]
    /// What may never jump, whatever is asked for.
    private static let parts: [Pose.Part] = [
        .page, .sheet, .opening, .share, .zoom, .list, .calendar, .onSite, .settings,
    ]

    /// The least by which a zoom of 1 narrows a week, in the power of its width.
    private static let leastSlope = log(1 / Design.Standing.weekInYear) / Pose.zooms.upperBound

    private static let journeys = Result { try Journeys() }

    private let journeys: Journeys

    init() throws { journeys = try Self.journeys.get() }

    @Test(arguments: 0..<40)
    func `nothing jumps, and in the end everything rests where the place wants it`(seed: Int) {
        var dice = Dice(seed + 1)
        var screen = Screen.on()
        screen.adapt(to: .window(1_120), at: start - 9)
        var moment = start
        for _ in 0..<60 {
            moment += Double.random(in: 0...0.4, using: &dice)
            let (before, width) = (screen.pose(at: moment), screen.scale(at: moment).width)
            let room = screen.room
            let spreads = act(on: &screen, at: moment, &dice)
            let after = screen.pose(at: moment)
            // Above the strip and in it everything stands where it stood. Only another year takes
            // the place of a whole one at once.
            let isOtherYear = before.year > 0.99 && before.firstWeek != after.firstWeek
            if room.size == screen.room.size, !spreads, !isOtherYear {
                let (seen, next) = (Standing(room, before), Standing(screen.room, after))
                #expect(seen.jump(to: next, most: 1) == nil)
            }
            for part in Self.parts where part != .zoom || !spreads {
                #expect(abs(after[part] - before[part]) < 6e-4)
            }
            // The zoom goes as far as the weeks get wider or narrower, and no further.
            let way = abs(log(screen.scale(at: moment).width / width))
            #expect(abs(after.zoom - before.zoom) < way / Self.leastSlope + 6e-4)
            let isWide = screen.room.arrangement.isWide
            #expect(screen.place.open(in: screen.room.arrangement) != nil || !isWide)
            #expect(isWide || screen.place.event == nil)
            #expect(
                screen.place.open?.isSettings != true && (!isWide || screen.place.shownDay == nil)
            )
        }
        screen.pinch(.lost, at: moment)
        #expect(screen.rests(soonAfter: moment, within: 4))
    }

    /// Returns whether two fingers have led the strip.
    private func act(on screen: inout Screen, at moment: Date, _ dice: inout Dice) -> Bool {
        let day = screen.today.advanced(by: .random(in: -400...400, using: &dice))
        let event = DayEvent(day: day, position: .random(in: 0...2, using: &dice))
        let units = Period.Unit.allCases
        switch Int.random(in: 0..<14, using: &dice) {
        case 0...3:
            screen.adapt(to: .window(.random(in: 400...1_600, using: &dice)), at: moment)
        case 4:
            let month = screen.today.month.advanced(by: .random(in: -12...12, using: &dice))
            let target = Journeys.target(30, from: month)
            screen.show(target, in: journeys.scenario.settings, journeys.facts, at: moment)
        case 5: screen.pinch(.begins, at: moment)
        case 6: screen.pinch([.ends, .lost].randomElement(using: &dice) ?? .lost, at: moment)
        case 7, 8:
            screen.pinch(.moves(.random(in: 0.5...2, using: &dice)), at: moment)
            return true
        default:
            let steps: [Step] = [
                .tap(Self.opens[.random(in: 0..<Self.opens.count, using: &dice)]),
                .frame(units[.random(in: 0..<units.count, using: &dice)]),
                .event(event), .nextEvent(last: event), .day(day), .hours(day), .move(1), .today,
                .back, .rules,
            ]
            screen.take(steps.randomElement(using: &dice) ?? .back, at: moment)
        }
        return false
    }
}
