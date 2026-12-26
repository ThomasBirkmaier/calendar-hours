public import Foundation
import HoursCore

extension Screen {
    /// Whether two fingers have the strip and lead it over three lengths of time, as in the column.
    ///
    /// In a wide window a month has weeks as wide as a week alone. So there fingers lead from the
    /// one that is framed to a year, or from a year back to a week, and nothing of another one
    /// flashes on the way.
    private var pinchesThroughMonth: Bool { pinchedWidth != nil && !room.arrangement.isWide }

    /// Whether the strip goes to a month or can stay there, as two fingers can whatever is open.
    var showsMonth: Bool { place.unit == .month || pinchesThroughMonth }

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
            motion.hold(.zoom, at: seen.zoom)
            motion.hold(.evenness, at: evenness(of: seen))
            endJourney(at: moment)
            stop(at: moment)
        case .moves(let factor):
            // Two fingers are never at the same place, so a factor of 0 is a mistake.
            guard let pinchedWidth, factor > 0 else { return }
            // The strip may have come into another year. From the quarter on the year is seen.
            settle(at: moment)
            // At its ends a pose does not say how evenly a week narrows from there.
            var seen = pose(at: moment)
            seen.evenness = motion.goal(of: .evenness)
            let zoom = scale(of: seen, at: moment).zoom(forWidth: pinchedWidth * factor)
            motion.hold(.zoom, at: zoom)
        case .ends, .lost:
            guard pinchedWidth != nil else { return }
            let unit = nearestUnit(at: moment)
            pinchedWidth = nil
            if pinch == .ends { place.frame(unit) }
            settle(at: moment)
        }
    }

    /// Returns how evenly a week narrows below two fingers that take hold of a pose, from 0 to 1.
    ///
    /// They keep it as it is, because a week has to keep its width. In a wide window it narrows as
    /// soon as they do, and not only after the way on which a month would open.
    private func evenness(of seen: Pose) -> Double {
        guard room.arrangement.isWide else { return seen.evenness }
        guard showsMonth || !seen.isAtEndOfZooms else { return 1 }
        return max(seen.evenness, 1 - seen.zoom.clamped(to: 0...Pose.quarter))
    }

    /// Returns the length of the period that is nearest to what two fingers show.
    private func nearestUnit(at moment: Date) -> Period.Unit {
        let pose = pose(at: moment)
        guard !pinchesThroughMonth, pose.unit != .year else { return pose.unit }
        if showsMonth { return .month }
        return pose.zoom < Pose.zooms.middle ? .week : .year
    }
}
