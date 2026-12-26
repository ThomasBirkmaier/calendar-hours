public import Foundation
import HoursCore

/// What a finger above the strip holds.
struct Grip: Hashable {
    let axis: Drag.Axis
    /// Where the number that follows the finger stood when the finger took hold of it.
    let from: Double
    /// The rest of a movement that the finger took over, in weeks.
    let rest: Double
    /// How far the finger goes until the number has changed by 1, in points.
    let length: Double
    /// How far the finger has gone, in points.
    var way = 0.0

    /// The number that follows the finger.
    var part: Pose.Part {
        switch axis {
        case .across: .week
        case .down: .opening
        }
    }
}

extension Screen {
    /// Follows a finger above the strip.
    ///
    /// Where the days of the week always stand, there is nothing to pull open, and the strip has
    /// its own hand.
    public mutating func drag(_ drag: Drag, at moment: Date) {
        switch drag {
        case .begins(let axis):
            // One of two fingers that zoom the strip may lie above it, so it holds nothing itself.
            guard pinchedWidth == nil, !room.arrangement.isWide else { return }
            // It takes over from another finger above the strip.
            grip = nil
            spoilTap()
            if axis == .across { endJourney(at: moment) }
            settle(at: moment)
            grasp(axis, at: moment)
        case .moves(let way): follow(way)
        case .ends(let speed): release(speed, at: moment)
        case .lost:
            guard grip != nil else { return }
            grip = nil
            settle(at: moment)
        }
    }

    private mutating func grasp(_ axis: Drag.Axis, at moment: Date) {
        let pose = pose(at: moment)
        switch axis {
        case .down:
            guard [nil, .hours(.week)].contains(place.open) else { return }
            let length = room.way(onSite: pose.onSite)
            grip = Grip(axis: axis, from: pose.opening, rest: 0, length: length)
        case .across:
            letGoOfStrip()
            // During a long way a swipe starts where the strip is, not where it was going. A short
            // one may be left over from the swipes before, and each of them counts.
            let seen = period(place.unit, at: moment)
            let goal = place.period(place.unit)
            let near = -Design.Touch.near...Design.Touch.near
            if !near.contains(where: { seen.advanced(by: $0) == goal }) {
                read(day(at: moment))
            }
            takeHold(at: moment)
            let from = rest.week
            let rest = motion.goal(of: .week) - from
            grip = Grip(axis: axis, from: from, rest: rest, length: room.week)
        }
        // Holds a movement that still runs, before the finger has gone any further.
        follow(0)
    }

    private mutating func follow(_ way: Double) {
        guard var grip else { return }
        grip.way = way
        self.grip = grip
        switch grip.axis {
        case .down:
            let opening = grip.from + way / grip.length
            motion.hold(.opening, at: opening.clamped(to: 0...1))
        case .across where place.unit != .year:
            let weeks = way / grip.length
            let more = max(abs(weeks) - 1, 0)
            let far = min(abs(weeks), 1) + Design.Touch.give * more / (1 + more)
            let rest = grip.rest * max(1 - abs(weeks), 0)
            motion.hold(.week, at: grip.from + (weeks < 0 ? far : -far) + rest)
        case .across:
            // A year does not follow the finger.
            motion.hold(.week, at: grip.from + grip.rest)
        }
    }

    private mutating func release(_ speed: Double, at moment: Date) {
        guard let grip else { return }
        self.grip = nil
        switch grip.axis {
        case .down:
            let isOpen = place.open != nil
            if opens(after: grip, speed, at: moment) != isOpen {
                // A week that closes takes the events of its day along.
                place.hideDay()
                place.tap(.hours(.week), today: today)
            }
            let push = speed / grip.length
            hand(grip.part, over: push, atMost: Design.Touch.fastestPull, at: moment)
        case .across:
            let isFar = abs(grip.way) / grip.length > Design.Touch.swipe
            let goesOn = abs(speed) > Design.Touch.quickSwipe ? speed * grip.way > 0 : isFar
            if goesOn { place.move(by: grip.way < 0 ? 1 : -1, today: today) }
            if place.unit == .year {
                // A year takes no speed either.
                settle(at: moment)
            } else {
                let push = -speed / grip.length
                hand(grip.part, over: push, atMost: Design.Touch.fastestSwipe, at: moment)
            }
        }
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
