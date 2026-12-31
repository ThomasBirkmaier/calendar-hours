import Foundation
import HoursCore

extension Screen {
    /// Sends everything that no finger holds to where the place wants it.
    mutating func settle(at moment: Date) {
        closePassedTitle(at: moment)
        anchor()
        // Less motion can be asked for while the strip is on a way of its own.
        if reducesMotion, held.isEmpty { endJourney(at: moment) }
        if journey == .stay(nil), touch == nil { leaveStay(at: moment) }
        decidePassing(at: moment)
        let goal = goal
        // What answers a finger is seen to do so also with less motion, only without a swing.
        if reducesMotion, motion.goal(of: .grasp) != goal.grasp {
            motion.send(.grasp, to: goal.grasp, by: .calmGrasp, at: moment)
        }
        let atOnce =
            reducesMotion
            ? Pose.Part.allCases : hiddenSizes(at: moment) + setOutForYear(goal, at: moment)
        if let calendar = place.calendarOnStrip {
            motion.show(calendar, at: moment, atOnce: reducesMotion)
        }
        if !reducesMotion { openList(goal, at: moment) }
        for part in Pose.Part.allCases where !held.contains(part) {
            motion.go(part, to: goal[part], at: moment, atOnce: atOnce.contains(part))
        }
    }

    /// Lets the strip make room for the list, or take it back once the rows of the list have gone.
    ///
    /// The titles of a calendar need the same room, so between them and the list nothing waits.
    /// Both go with the same spring then, and the rows of month and year stay as they are.
    private mutating func openList(_ goal: Pose, at moment: Date) {
        guard goal.list != motion.goal(of: .list) else { return }
        let seen = pose(at: moment)
        // A list that closes right after the tap has no rows yet that have to go.
        let rows = seen.list.part(of: Design.List.rows)
        let wait = goal.list > 0 ? Design.List.opens : Design.List.closes * rows
        let hasEvents = max(goal.events, seen.events) > 0
        motion.plan(
            .list,
            to: goal.list,
            by: .moving(.list, over: 0),
            at: hasEvents ? moment : moment + wait,
            after: moment,
        )
    }

    /// Decides whether the strip passes a month, before anything of the month is seen.
    private mutating func decidePassing(at moment: Date) {
        let seen = pose(at: moment)
        guard seen.hasNoMonth else { return }
        let isOnWay = seen.zoom != rest.zoom || pinchedWidth != nil
        motion.hold(.passing, at: isOnWay && !showsMonth ? 1 : 0)
    }

    /// Lets the way to another year begin where nobody sees it.
    ///
    /// - Returns: The numbers that go there at once, because a year that rests alone on the strip
    ///   is replaced by one far away, which does not run past. The next one comes from the side.
    private mutating func setOutForYear(_ goal: Pose, at moment: Date) -> [Pose.Part] {
        let year = motion.goal(of: .firstWeek)
        guard goal.firstWeek != year else { return [] }
        var seen = pose(at: moment)
        // As long as nobody sees a year, the way begins in that of the week under the cursor.
        if seen.year == 0 {
            seen.show(period(.year, at: moment))
            for part in Pose.Part.year { motion.hold(part, at: seen[part]) }
        }
        guard place.unit == .year, seen.year > Design.Strip.wholeYear else { return [] }
        let isFar = abs(goal.yearPlace.years - seen.yearPlace.years).rounded() > 1
        if isFar, seen.firstWeek == year { return Pose.Part.time }
        // While a hand holds the strip, it goes nowhere on its own.
        if held.isEmpty, !reducesMotion { motion.turn(to: goal, speed: nil, at: moment) }
        return []
    }

    /// Returns the sizes of what nobody sees yet, so that it comes in its own size.
    private func hiddenSizes(at moment: Date) -> [Pose.Part] {
        let sizes = [Pose.Part.calendar: Pose.Part.calendarHours, .list: .lines]
        let seen = pose(at: moment)
        let hidden = sizes.filter { motion.goal(of: $0.key) == 0 && seen[$0.key] == 0 }
        return hidden.map(\.value) + (seen.isAtEndOfZooms ? [.evenness] : [])
    }
}
