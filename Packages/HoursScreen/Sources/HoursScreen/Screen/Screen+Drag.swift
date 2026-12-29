public import Foundation
import HoursCore

extension Screen {
    /// Follows a finger above the strip.
    ///
    /// Where the days of the week always stand, there is nothing to pull open, and the strip has
    /// its own hand.
    public mutating func drag(_ drag: Drag, at moment: Date) {
        switch drag {
        case .begins(let axis, _):
            // One of two fingers that zoom the strip may lie above it, so it holds nothing itself.
            guard pinchedWidth == nil, !room.arrangement.isWide else { return }
            // It takes over from another finger above the strip.
            grip = nil
            spoilTap()
            if axis == .across { endJourney(at: moment) }
            settle(at: moment)
            grasp(axis, from: drag.start, at: moment)
        case .moves(let way): follow(way)
        case .ends(let speed): release(speed, at: moment)
        case .lost:
            guard grip != nil else { return }
            grip = nil
            settle(at: moment)
        }
    }

    private mutating func grasp(_ axis: Drag.Axis, from finger: Spot?, at moment: Date) {
        let pose = pose(at: moment)
        switch axis {
        case .down:
            guard [nil, .hours(.week)].contains(place.open) else { return }
            let length = room.way(onSite: pose.onSite)
            grip = Grip(part: .opening, from: pose.opening, rest: 0, length: length)
        case .across:
            letGoOfStrip()
            let unit = unit(at: finger, moment)
            if !isNearGoal(of: unit, at: moment) { read(day(at: moment)) }
            takeHold(at: moment)
            grip = grip(on: unit, at: moment)
        }
        // Holds a movement that still runs, before the finger has gone any further.
        follow(0)
    }

    /// Returns whether a swipe starts where the strip is going, and not where it is seen.
    ///
    /// During a long way it does not. A short one may be left over from the swipes before, and each
    /// of them counts. From one whole year to another there is no long way.
    private func isNearGoal(of unit: Period.Unit, at moment: Date) -> Bool {
        guard unit != .year || place.unit != .year else { return true }
        let seen = period(unit, at: moment)
        let goal = place.period(unit)
        let near = -Design.Touch.near...Design.Touch.near
        return near.contains { seen.advanced(by: $0) == goal }
    }

    private mutating func follow(_ way: Double) {
        guard var grip else { return }
        grip.way = way
        self.grip = grip
        switch grip.part {
        case .opening:
            let opening = grip.from + way / grip.length
            motion.hold(.opening, at: opening.clamped(to: 0...1))
        case .time where place.unit != .year: motion.hold(.week, at: grip.place)
        // A year stands still while a finger goes over the weeks or the months.
        case .time: motion.hold(.week, at: grip.from + grip.rest)
        case .years: motion.hold(YearPlace(years: grip.place))
        }
    }

    private mutating func release(_ speed: Double, at moment: Date) {
        guard let grip else { return }
        self.grip = nil
        switch grip.part {
        case .opening:
            let isOpen = place.open != nil
            if opens(after: grip, speed, at: moment) != isOpen {
                // A week that closes takes the events of its day along.
                place.hideDay()
                place.tap(.hours(.week), today: today)
            }
            let push = speed / grip.length
            hand(.opening, over: push, atMost: Design.Touch.fastestPull, at: moment)
        case .time(let unit):
            go(on: grip, by: unit, speed)
            if place.unit == .year {
                // A year takes no speed either.
                settle(at: moment)
            } else {
                let push = -speed / grip.length
                hand(.week, over: push, atMost: Design.Touch.fastestSwipe, at: moment)
            }
        case .years:
            go(on: grip, by: .year, speed)
            handYears(over: -speed / scale(at: moment).width, at: moment)
        }
    }

    /// Goes on by one period after a finger that has gone far enough or leaves fast.
    private mutating func go(on grip: Grip, by unit: Period.Unit, _ speed: Double) {
        let isFar = abs(grip.way) / room.week > Design.Touch.swipe
        let goesOn = abs(speed) > Design.Touch.quickSwipe ? speed * grip.way > 0 : isFar
        if goesOn { place.move(by: grip.way < 0 ? 1 : -1, of: unit, today: today) }
    }

    /// Returns whether the week is open after a finger has pulled and left with a speed.
    private func opens(after pull: Grip, _ speed: Double, at moment: Date) -> Bool {
        guard abs(speed) <= Design.Touch.quickPull else { return speed > 0 }
        let part = pose(at: moment).opening
        // A slow finger turns the week round only when it has gone against the way of the week.
        return place.open == nil
            ? pull.way > 0 && part > Design.Touch.pull
            : pull.way >= 0 || part > 1 - Design.Touch.pull
    }

    /// Lets go of a number with the speed of the finger and sends it where it belongs.
    private mutating func hand(
        _ part: Pose.Part,
        over speed: Double,
        atMost most: Double,
        at moment: Date,
    ) {
        if !reducesMotion {
            let goal = rest[part]
            let push = speed.clamped(to: -most...most)
            if part == .week { motion.hold(part, at: place(goingAt: push, at: moment)) }
            motion.release(part, to: goal, speed: push, at: moment)
        }
        settle(at: moment)
    }
}
