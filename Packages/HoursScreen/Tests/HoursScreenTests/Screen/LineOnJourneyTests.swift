import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The line of the week while the strip is on a way that no hand has begun.
struct LineOnJourneyTests {
    private static let today = Day(14, 10, 2_026)
    /// Its pixels are so fine that nothing jumps from one to the next one.
    private static let room = Room(size: Size(width: 440, height: 860), density: 60)

    private var picture: StripPicture
    private var screen: Screen

    /// Creates three long days in the present week and shorter ones in the three before it.
    init() {
        var scenario = Scenario()
        for (weeks, hours) in [(0, 8), (-1, 3), (-2, 5), (-3, 2)] {
            for day in [0, 1, 2 - weeks % 3] {
                let monday = Weeks.week(Weeks.number(of: Self.today) + weeks).days.lowerBound
                scenario.add("Focus", on: monday.advanced(by: day), at(8)..<at(8 + hours))
            }
        }
        picture = scenario.picture
        screen = Screen(scenario.facts, room: Self.room)
    }

    private func drawing(_ pose: Pose) -> WeekDrawing {
        WeekPicture(above: picture)
            .drawing(pose, in: Self.room, nil, width: Ruler.width(of:_:))
    }

    /// Returns the hours of the days in the line, measured by the days of the present week.
    private func hours(at moment: Date) -> [Double] {
        let widths = { (pose: Pose) in drawing(pose).blocks.map { $0.width + 2.5 } }
        let hour = widths(.resting(on: Self.today)).reduce(0, +) / 24
        return widths(screen.pose(at: moment)).map { $0 / hour }
    }

    @Test
    mutating func `once the settings close, the line is that of the present week`() {
        screen.fit(picture, at: start - 20)
        screen.take(.visit(week: Weeks.number(of: Self.today) - 3), at: start - 15)
        #expect(hours(at: start - 10).first.map { abs($0 - 2) < 0.05 } == true)
        screen.take(.tap(.settings(nil)), at: start - 9)
        screen.take(.back, at: start)
        let week = Pose(at: screen.place).week
        let seen = stride(from: start, to: start + 2, by: frame).filter { !hours(at: $0).isEmpty }
        #expect(seen.first.map { week - screen.pose(at: $0).week > 0.2 } == true)
        #expect(seen.count > 180 && seen.allSatisfy { abs(hours(at: $0)[0] - 8) < 0.05 })
    }

    @Test(arguments: [0.05, 0.15, 0.3])
    mutating func `a hand that ends the glide leads the line evenly to the week under the cursor`(
        after: Double
    ) {
        screen.fit(picture, at: start)
        let gliding = screen
        screen.scroll(.touched(0), at: start + after)
        let held = screen
        let jump = Seen.jump(from: after - 0.02, to: 1) { time in
            drawing((time < after ? gliding : held).pose(at: start + time).with(.filling, 1))
        }
        #expect(jump == nil)
        let rest = held.pose(at: start + 1)
        #expect(rest.lead == 0 && held.motion.goal(of: .lead) == 0)
    }

    @Test
    mutating func `the note is that of the line above it, also once a hand has the strip`() {
        var scenario = Scenario()
        let monday = Weeks.week(Weeks.number(of: Self.today)).days.lowerBound
        scenario.addAllDay("Hiking", on: monday...monday.advanced(by: 4))
        screen.fit(picture, at: start - 20)
        screen.take(.visit(week: Weeks.number(of: Self.today) - 30), at: start - 15)
        screen.take(.tap(.settings(nil)), at: start - 9)
        screen.take(.back, at: start)
        screen.scroll(.touched(0), at: start + 0.35)
        let notes = stride(from: 0.35, to: 1.5, by: 3 * frame)
            .map { time -> WeekPage.Note? in
                let note = scenario.home(on: screen, at: start + time).figures?.week.note
                let line = Int(screen.pose(at: start + time).toldWeek.rounded())
                let state = OpenState(of: screen, at: start + time, scenario.facts)
                let own = WeekPage.Note(Weeks.week(line), state, scenario.facts, .british)
                #expect(note == own)
                return note
            }
        // The line still tells of the present week then, and at last of the one under the cursor.
        #expect(notes.last == .empty("Nothing recorded") && notes.first != notes.last)
    }

    @Test
    func `on a journey the line tells of the week of which the figures tell`() {
        var pose = Pose(at: screen.place)
        let whole = drawing(pose)
        (pose.week, pose.lead) = (pose.week - 2.3, 2.3)
        #expect(drawing(pose).blocks.count == whole.blocks.count)
        #expect(drawing(pose).marks.contains { $0.tone == .now })
    }
}
