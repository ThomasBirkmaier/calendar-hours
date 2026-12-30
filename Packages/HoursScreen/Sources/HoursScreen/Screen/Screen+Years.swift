import Foundation
import HoursCore

extension Screen {
    /// Returns where a finger has hold of the glass.
    ///
    /// Over a year the glass is narrower than a finger, so what lies right beside it counts too.
    func glass(at moment: Date) -> Box {
        let glass = RunnerShape(on: scale(at: moment)).rest
        guard pose(at: moment).unit == .year else { return glass }
        return glass.grown(by: max(Design.Touch.glass - glass.width, 0).half, atEnds: 0)
    }

    /// Returns where a hand that has just touched the strip begins to pull the years, or nil when
    /// it has the glass or nobody sees a year alone.
    func yearPull(at moment: Date) -> YearPull? {
        let isYear = pose(at: moment).unit == .year && unit(at: moment) == .year
        guard isYear, touch?.hand != .onGlass else { return nil }
        return YearPull(day: place.day, place: motion.pose(at: moment).yearPlace)
    }

    /// Returns the day that the figures tell of, for the one in the week under the cursor.
    ///
    /// From one year to the next the strip says which one it is, because the glass goes its own way
    /// to the week that is read there.
    func day(inYearOf pose: Pose, _ day: Day) -> Day {
        guard place.unit == .year, pose.year > Design.Strip.wholeYear else { return day }
        let year = pose.yearPlace.nearest
        guard !year.days.contains(day) else { return day }
        // The week in which two years meet belongs to the one of its Thursday.
        let thursday = Weeks.thursday(of: pose.nearestWeek)
        guard !year.days.contains(thursday) else { return thursday }
        return year.days.contains(place.day) ? place.day : Weeks.entry(to: year, today: today)
    }

    /// Takes the strip along that a hand pulls from one year to another.
    ///
    /// The glass goes with the week on which it lies. Once another year is nearer, the person reads
    /// that one, and the glass goes to the week that a step into this year would lead to.
    mutating func go(on pull: YearPull, by weeks: Double, at moment: Date) {
        let now = motion.pose(at: moment).yearPlace.advanced(by: weeks)
        motion.hold(now)
        if now.isWhole, weeks == 0 {
            // The hand may have stopped the glass on its way to another week of this year.
            readWeek(at: moment)
        } else if now.nearest != place.period(.year) {
            read(pull.day(in: now.nearest, today: today))
        }
        settle(at: moment)
    }

    /// Returns what a finger holds that sets out across, on a row above the strip that tells of a
    /// period of a length.
    func grip(on unit: Period.Unit, at moment: Date) -> Grip {
        let pose = motion.pose(at: moment)
        guard place.unit == .year, unit == .year else {
            let rest = pose.week - rest.week
            return Grip(part: .time(unit), from: self.rest.week, rest: rest, length: room.week)
        }
        let goal = rest.yearPlace
        let length = goal.distance(to: goal.next) * scale(at: moment).width
        let left = pose.yearPlace.years - goal.years
        return Grip(part: .years, from: goal.years, rest: left, length: length)
    }

    /// Lets go of a year with the speed of the finger, in weeks per second, and sends the strip
    /// where it belongs.
    mutating func handYears(over speed: Double, at moment: Date) {
        if !reducesMotion {
            let goal = rest
            let left = abs(motion.pose(at: moment).yearPlace.distance(to: goal.yearPlace))
            // Faster than that, the strip would run beyond the year and come back.
            let most = left * Design.Touch.fastestYear
            motion.turn(to: goal, speed: speed.clamped(to: -most...most), at: moment)
        }
        settle(at: moment)
    }

    /// Returns the length of the period on which a finger comes down above the strip.
    ///
    /// Each row goes on by its own length, whatever the strip frames. Below them, and where the
    /// events of a day cover them, it is the one that is framed.
    func unit(at finger: Spot?, _ moment: Date) -> Period.Unit {
        guard let finger, place.shownDay == nil else { return place.unit }
        let heights = room.heights(pose(at: moment))
        return switch finger.top {
        case ..<heights.month.top: .week
        case ..<heights.month.bottom: .month
        case ..<heights.year.bottom: .year
        default: place.unit
        }
    }
}

extension Pose {
    /// Where the strip stands among the years.
    var yearPlace: YearPlace { YearPlace(weeksOfYear) }
}

extension Motion {
    /// Holds the strip at a place among the years.
    mutating func hold(_ place: YearPlace) {
        let weeks = place.weeks
        hold(.firstWeek, at: weeks.first)
        hold(.lastWeek, at: weeks.last)
    }
}
