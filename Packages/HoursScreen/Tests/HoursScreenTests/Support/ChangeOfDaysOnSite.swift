import Foundation
import HoursCore

@testable import HoursScreen

/// A screen on which somebody clears the last commute title or selects the first one, from
/// the moment of the new picture until everything rests again.
struct ChangeOfDaysOnSite {
    /// How the screen looked before.
    let before: StripPicture
    private let after: StripPicture
    /// What the page says below the line of the week, before the change and after it.
    private let notes: [WeekPage.Note?]
    private let screen: Screen
    private let moment: Date
    private let seconds: Double

    /// Lets days on site go out of use or come into it.
    ///
    /// - Parameters:
    ///   - open: What is open.
    ///   - scenario: The calendars.
    ///   - ends: Whether they go out of use.
    ///   - density: The pixels of a point.
    ///   - losesCommutes: Whether the commutes go from the calendar in the same moment.
    ///   - opened: The part of the time to open it that has gone by.
    ///   - building: How long it takes until the new picture is there, in seconds.
    init(
        _ open: Place.Open?,
        in scenario: Scenario,
        ends: Bool = true,
        density: Double = 3,
        losesCommutes: Bool = false,
        opened: Double = 1,
        building: Double = 0,
    ) {
        var scenario = scenario
        scenario.select("Commute", in: .commute, isSelected: ends)
        let size = Size(width: 440, height: 860)
        var moving = Screen(scenario.facts, room: Room(size: size, density: density))
        before = scenario.picture
        let note = scenario.week().note
        moving.fit(before, at: start - 60)
        if let open { moving.take(.tap(open), at: start) }
        let change = start + opened * max(moving.restsFrom(at: start).timeIntervalSince(start), 0)
        moment = change + building
        scenario.select("Commute", in: .commute, isSelected: !ends)
        if losesCommutes { scenario.events.removeAll { $0.title == EventTitle("Commute") } }
        notes = [note, scenario.week().note]
        moving.follow(scenario.facts, at: change)
        after = scenario.picture.replacing(before, on: moving.scale(at: moment))
        moving.fit(after, at: moment)
        screen = moving
        seconds = moving.restsFrom(at: moment).timeIntervalSince(moment)
    }

    /// Returns the pose after a part of the time that the change takes.
    func pose(after part: Double) -> Pose { screen.pose(at: moment + part * seconds) }

    /// Returns the strip after a part of this time, in the picture before the change or in the one
    /// that comes out of it.
    func strip(after part: Double, isBefore: Bool = false) -> [Mark] {
        let scale = screen.scale(at: moment + part * seconds)
        let picture = isBefore ? before : after
        let runner = picture.runner(on: scale, isBent: false)
        return picture.marks(on: scale) + runner.marks + runner.labels
            + runner.months.flatMap { [$0.name, $0.figure].compactMap(\.self) } + runner.cursor
    }

    /// Returns the days of the present week in the glass after a part of this time.
    func days(after part: Double) -> [Mark] {
        let scale = screen.scale(at: moment + part * seconds)
        let week = after.present
        // The space that the days take from the line of their target is a block as well.
        return after.weeks(week...week, on: scale, isOnGlass: true, isBent: true)
            .filter { $0.block != nil && $0.tone != .open }
    }

    /// Returns the week above the strip after a part of this time.
    func week(after part: Double, isBefore: Bool = false) -> WeekDrawing {
        WeekPicture(above: isBefore ? before : after)
            .drawing(
                pose(after: part),
                in: screen.room,
                notes[isBefore ? 0 : 1],
                width: Ruler.width(of:_:),
            )
    }
}
