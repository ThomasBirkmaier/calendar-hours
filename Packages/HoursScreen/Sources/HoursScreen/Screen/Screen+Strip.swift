public import Foundation
import HoursCore

extension Screen {
    /// Returns where the weeks lie on the strip at a moment.
    public func scale(at moment: Date) -> StripScale {
        scale(of: pose(at: moment), at: moment)
    }

    /// Returns where they lie in a pose at a moment.
    func scale(of pose: Pose, at moment: Date) -> StripScale {
        let day = day(at: moment, seen: pose)
        return StripScale(pose, telling: day, in: room.stripSpace(pose), on: room.pixels)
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
            if grip?.goesThroughTime == true { grip = nil }
            touch = StripTouch(at: start, finger: finger, glass: glass(at: moment))
            touch?.hasZoomed = pinchedWidth != nil
            noTaps = nil
            if !canBeTap { spoilTap() }
            handOver(at: moment)
            let pull = yearPull(at: moment)
            touch?.start = pull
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
        case .thrown(let speed): glide(with: speed, at: moment)
        case .rested: comeToRest(at: moment)
        }
    }

    /// Ends the touch that is on the strip, because nothing moves it any more.
    private mutating func comeToRest(at moment: Date) {
        // The finger that has stopped the strip leaves about now, and this may be reported later.
        // The wait also has a beginning, so that a clock which is set back ends it.
        let leaving = moment - Design.Touch.leaving..<moment + Design.Touch.leaving
        noTaps = noTaps?.clamped(to: leaving)
        guard touch != nil else { return }
        touch = nil
        settle(at: moment)
    }

    /// Takes the strip along by a number of points, but not while two fingers zoom it.
    ///
    /// The weeks get narrower under them, so their middle would lead far away. The system tells the
    /// end of the zoom only once both have left, so one that stays moves nothing either.
    private mutating func go(by points: Double, at moment: Date) {
        guard pinchedWidth == nil, let touch, !touch.isMomentumOfPinch else { return }
        let width = scale(at: moment).width
        if let pull = touch.pull {
            go(on: pull, by: points / width, at: moment)
            return
        }
        let way = direction(at: moment) * points / width
        let week = motion.pose(at: moment).week
        bring(to: withinYear(week + way, from: week, at: moment), at: moment)
        readWeek(at: moment)
        // The frame goes to another month as soon as the cursor stands in it.
        settle(at: moment)
    }

    /// Returns the offset at which the strip rests on a week or on a whole year, near the one that
    /// the momentum of the system leads to.
    public func landing(near proposed: Double, at moment: Date) -> Double {
        guard let touch else { return proposed }
        let offset = touch.offset
        let width = scale(at: moment).width
        if let pull = touch.pull {
            let now = motion.pose(at: moment).yearPlace
            let goal = pull.landing(from: now, after: (proposed - offset) / width, width: width)
            return offset + now.distance(to: goal) * width
        }
        let week = motion.pose(at: moment).week
        // The glass over a year does not run on, because it follows the finger, and neither does
        // what two fingers have zoomed.
        let isStill = unit(at: moment) == .year || touch.hasZoomed
        let goal = isStill ? week : week + (proposed - offset) / width
        return offset + direction(at: moment) * (goal.rounded() - week) * width
    }

    /// Returns the week that a tap at a point of the strip means, or nil when the strip runs, the
    /// touch has only stopped it, or the point lies beside the year that stands alone.
    ///
    /// It is asked when a finger or the button of a mouse leaves without having scrolled. The touch
    /// that comes first in both cases says whether it can be a tap. One that has scrolled is
    /// forgotten with the next step.
    func tappedWeek(at point: Double, _ moment: Date) -> Int? {
        noTaps?.contains(moment) == true ? nil : restingWeek(at: point, moment)
    }

    /// Returns the week that lies at a point of the strip, or nil when the strip runs or the point
    /// lies beside the year that stands alone.
    func restingWeek(at point: Double, _ moment: Date) -> Int? {
        guard !runs(at: moment) else { return nil }
        let scale = scale(at: moment)
        let week = scale.week(at: point)
        return scale.visibility(of: week) == 0 ? nil : week
    }

    /// Lets the touch that is on the strip leave as no tap, because more has happened meanwhile.
    ///
    /// A tap would undo it and go to a week that nobody aimed at. Without a touch on the strip
    /// nothing would report its end, and no tap would ever count again.
    mutating func spoilTap() {
        if touch != nil { noTaps = Date.distantPast..<Date.distantFuture }
    }

    /// Takes the strip out of the hand, because a step or another finger moves it on.
    ///
    /// A finger that has only rested there may still leave as a tap. One that has scrolled does
    /// not, so no tap waits for the momentum, which runs on unseen for seconds.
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
    mutating func stop(at moment: Date) {
        takeHold(at: moment)
        if let pull = touch?.pull {
            go(on: pull, by: 0, at: moment)
        } else {
            readWeek(at: moment)
            settle(at: moment)
        }
    }

    /// Returns 1 while the strip follows the finger, or -1 while a year is seen, in which the
    /// glass follows it.
    func direction(at moment: Date) -> Double {
        pose(at: moment).unit == .year ? -1 : 1
    }

    /// Returns a place on the strip that a finger leads to, held within the year when the strip
    /// frames one.
    ///
    /// A strip that was stopped beyond the year goes back only as far as the finger leads it.
    private func withinYear(_ week: Double, from last: Double, at moment: Date) -> Double {
        guard staysInYear(at: moment) else { return week }
        let (first, end) = (rest.firstWeek, rest.lastWeek)
        return week.clamped(to: min(first, last)...max(end, last))
    }
}
