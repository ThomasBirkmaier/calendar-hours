public import Foundation
import HoursCore

extension Screen {
    /// Returns where the weeks lie on the strip at a moment.
    public func scale(at moment: Date) -> StripScale {
        let pose = pose(at: moment)
        let day = day(at: moment, seen: pose)
        return StripScale(pose, telling: day, in: room.strip(pose), on: room.pixels)
    }

    /// Follows the scroll view of the strip.
    ///
    /// Only the change of the offset counts, and only after a touch. So the offset itself has no
    /// meaning: it can be set back to the middle at rest, and one that the system reports by
    /// mistake while nobody scrolls moves nothing.
    public mutating func scroll(_ scroll: Scroll, at moment: Date) {
        let finger = scroll.finger
        switch scroll {
        case .touched(let start, _):
            // A touch that stops the strip, takes it over or comes beside another finger is no tap.
            let canBeTap = held.isEmpty && !runs(at: moment)
            // Only one finger at a time moves the strip, the last one.
            if grip?.axis == .across { grip = nil }
            let glass = RunnerShape(on: scale(at: moment)).rest
            touch = StripTouch(at: start, finger: finger, glass: glass)
            touch?.hasZoomed = pinchedWidth != nil
            noTaps = nil
            if !canBeTap { spoilTap() }
            handOver(at: moment)
            stop(at: moment)
        case .moved(let next):
            guard let last = touch, next != last.offset else { return }
            touch?.offset = next
            touch?.hasScrolled = true
            spoilTap()
            go(by: next - last.offset, at: moment)
        case .lifted:
            touch?.lift()
            settle(at: moment)
        case .rested:
            // The finger that has stopped the strip leaves about now. A mouse may click soon after,
            // and it does not report that it touches the strip. The wait also has a beginning, so
            // that a clock which is set back ends it.
            let leaving = moment - Design.Touch.leaving..<moment + Design.Touch.leaving
            noTaps = noTaps?.clamped(to: leaving)
            guard touch != nil else { return }
            touch = nil
            settle(at: moment)
        }
    }

    /// Takes the strip along by a number of points, but not while two fingers zoom it.
    ///
    /// The weeks get narrower under them, so their middle would lead far away. The system tells the
    /// end of the zoom only once both have left, so one that stays moves nothing either.
    private mutating func go(by points: Double, at moment: Date) {
        guard pinchedWidth == nil, touch?.isMomentumOfPinch != true else { return }
        let way = direction(at: moment) * points / scale(at: moment).width
        let week = motion.pose(at: moment).week
        bring(to: withinYear(week + way, from: week, at: moment), at: moment)
        readWeek(at: moment)
        // The frame goes to another month as soon as the cursor stands in it.
        settle(at: moment)
    }

    /// Returns the offset at which the strip rests on a week, near the one that the momentum of the
    /// system leads to.
    public func landing(near proposed: Double, at moment: Date) -> Double {
        guard let touch else { return proposed }
        let offset = touch.offset
        let week = motion.pose(at: moment).week
        let width = scale(at: moment).width
        // In a year nothing runs on, because the cursor follows the finger, and neither does what
        // two fingers have zoomed.
        let isStill = unit(at: moment) == .year || touch.hasZoomed
        let goal = isStill ? week : week + (proposed - offset) / width
        return offset + direction(at: moment) * (goal.rounded() - week) * width
    }

    /// Returns the week that a tap at a point of the strip means, or nil when the strip runs, the
    /// touch has only stopped it, or the point lies beside the year that stands alone.
    ///
    /// It is asked for a click and for a finger that leaves without having scrolled. A finger that
    /// has scrolled is forgotten with the next step.
    func tappedWeek(at point: Double, _ moment: Date) -> Int? {
        // A touch has stopped the strip before it is asked about, but a click has not.
        guard noTaps?.contains(moment) != true, !runs(at: moment) else { return nil }
        let scale = scale(at: moment)
        let week = scale.week(at: point)
        return scale.visibility(of: week) == 0 ? nil : week
    }

    /// Follows two fingers that zoom the strip.
    ///
    /// When they are lifted, the strip frames the period that is nearest.
    public mutating func pinch(_ pinch: Pinch, at moment: Date) {
        switch pinch {
        case .begins:
            // They take over what one finger holds above the strip.
            grip = nil
            touch?.hasZoomed = true
            spoilTap()
            pinchedWidth = scale(at: moment).width
            let seen = pose(at: moment)
            for part in Pose.Part.pinched { motion.hold(part, at: seen[part]) }
            endJourney(at: moment)
            stop(at: moment)
        case .moves(let factor):
            // Two fingers are never at the same place, so a factor of 0 is a mistake.
            guard let pinchedWidth, factor > 0 else { return }
            // The strip may have come into another year. From the quarter on the year is seen.
            settle(at: moment)
            motion.hold(.zoom, at: scale(at: moment).zoom(forWidth: pinchedWidth * factor))
        case .ends, .lost:
            guard pinchedWidth != nil else { return }
            pinchedWidth = nil
            if pinch == .ends { place.frame(pose(at: moment).unit) }
            settle(at: moment)
        }
    }

    /// Lets the touch that is on the strip leave as no tap, because more has happened meanwhile.
    ///
    /// A tap would undo it and go to a week that nobody aimed at. Without a touch on the strip
    /// nothing would report its end, and a click would never count again.
    mutating func spoilTap() {
        if touch != nil { noTaps = Date.distantPast..<Date.distantFuture }
    }

    /// Takes the strip out of the hand, because a step or another finger moves it on.
    ///
    /// A finger that has only rested there may still leave as a tap. One that has scrolled does
    /// not, so no click waits for the momentum, which runs on unseen for seconds.
    mutating func letGoOfStrip() {
        if touch?.hasScrolled == true { noTaps = nil } else { spoilTap() }
        touch = nil
    }

    /// Returns whether the weeks run past or spread so fast that nobody can aim at one of them.
    ///
    /// In a year only the cursor runs, and the weeks stand still unless another year comes.
    private func runs(at moment: Date) -> Bool {
        let part = unit(at: moment) == .year ? Pose.Part.firstWeek : .week
        return abs(motion.speed(of: part, at: moment)) > Design.Touch.restingStrip
            || abs(motion.speed(of: .zoom, at: moment)) > Design.Touch.restingZoom
    }

    /// Holds the strip where it is seen, so that the person reads the week that is there.
    private mutating func stop(at moment: Date) {
        takeHold(at: moment)
        readWeek(at: moment)
        settle(at: moment)
    }

    /// Returns 1 while the strip follows the finger, or -1 while a year is seen, in which the
    /// cursor follows it.
    private func direction(at moment: Date) -> Double {
        pose(at: moment).unit == .year ? -1 : 1
    }

    /// Returns a place on the strip that a finger leads to, held within the year when the strip
    /// frames one.
    ///
    /// A strip that was stopped beyond the year goes back only as far as the finger leads it.
    private func withinYear(_ week: Double, from last: Double, at moment: Date) -> Double {
        guard staysInYear(at: moment) else { return week }
        let year = Pose(at: place)
        return week.clamped(to: min(year.firstWeek, last)...max(year.lastWeek, last))
    }
}
