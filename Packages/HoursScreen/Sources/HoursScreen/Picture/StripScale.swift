import Foundation
import HoursCore

/// Where weeks and days lie on the strip at one moment.
public struct StripScale: Hashable, Sendable {
    /// Where the strip lies, and how wide its weeks are at rest.
    let space: StripSpace
    /// The width of a week, which turns the way of a hand into one through time.
    public let width: Double
    /// The place of the cursor.
    public let cursor: Double
    /// The state of the picture that the scale belongs to.
    let pose: Pose
    /// The day that says of which week, which month and which year the figures tell.
    let day: Day
    /// The pixels of the screen.
    let pixels: Pixels
    /// How far the days of each week have melted into one bar, from 0 to 1.
    ///
    /// They do so in a year. In a wide window they stay as long as they have room at its end.
    let melting: Double
    /// How far the weeks beside the one at the cursor move away from it, because the glass of a
    /// wide window covers no other week, not even in a year.
    let aside: Double
    /// The week at the cursor, as a place on the strip.
    ///
    /// It is the one that is read, but in a year the cursor stays at the edge when a hand pulls
    /// this week out of sight.
    private let origin: Double
    /// The width of a week for each zoom, as a power, so that a pinch feels the same everywhere.
    private let widths: Steps
    /// The same at rest, whether the strip passes the month now or not.
    private let restWidths: Steps
    /// The widths that two fingers can give a week.
    private let reach: ClosedRange<Double>

    /// Where the strip lies.
    var frame: Box { space.frame }

    /// How far a whole year has the strip for itself, from 0 to 1.
    var year: Double { pose.year }

    /// How far the hours have turned into days, from 0 to 1, without the swing beyond the ends.
    var share: Double { pose.share.clamped(to: 0...1) }

    /// The line on which the columns stand.
    var base: Double { frame.bottom }
    /// The width of the column of a week, with some space beside it.
    ///
    /// A year in a wide window keeps its days, and among so many columns one pixel more or less
    /// would be seen.
    var columnWidth: Double {
        let column = width - grown(Design.Column.sides, over: Design.Column.sidesGrow)
        return column.mixed(with: pixels.width(column), space.wide)
    }
    /// How round its corners are.
    var columnRadius: Double {
        grown(Design.Column.radius, over: Design.Column.radiusGrows)
    }
    /// The width of the bar of a week in a year, in whole pixels, because one more or less is seen
    /// among so many.
    var barWidth: Double { pixels.width(width - Design.Column.barSides) }
    /// The height of a row in the grid of days.
    var row: Double { (frame.height - space.canvas.gridHead) / Double(Design.Open.workingDays) }
    /// The width that a year has in a narrow frame while it shows hours, whatever is open now.
    ///
    /// Beside its days the letters of the weekdays need some of it.
    var yearOfHours: Double {
        frame.width - space.besideYear.left - space.besideYear.right
    }
    /// The weeks of which at least a part can be seen.
    var visible: ClosedRange<Int> { weeks(in: frame) }

    /// Creates the scale.
    ///
    /// The weeks of a whole year lie between the margins of the strip.
    init(_ pose: Pose, telling day: Day, in space: StripSpace, on pixels: Pixels) {
        self.pose = pose
        self.day = day
        self.space = space
        self.pixels = pixels
        let sides = space.besideYear.mixed(with: space.besideDays, pose.share)
        let least = ((space.frame.width - sides.left - sides.right) / pose.weeksOfYear.length)
            .clamped(to: space.weekInYear)
        // In a wide window no way of the fingers leads to something wider than a week, so they pull
        // at nothing.
        reach = least...space.week * Design.Strip.widest.mixed(with: 1, space.wide)
        restWidths = Self.widths(in: space, to: least, evenly: 0)
        widths = Self.widths(in: space, to: least, evenly: pose.evenness)
        width = Foundation.exp(widths.value(at: pose.zoom))
        // In weeks and months the strip runs under a cursor at rest; in a year the cursor runs. On
        // the way it goes straight to its place there, and when the week lies in another year, to
        // the end of this one. So it never leaves the screen.
        let middle = space.frame.middle + (sides.left - sides.right).half
        let week = max(min(pose.week, pose.lastWeek), pose.firstWeek)
        let place = middle + (week - (pose.firstWeek + pose.lastWeek).half) * least
        cursor = space.cursor.mixed(with: place, pose.year)
        origin = pose.week.mixed(with: week, pose.year)
        let keepsDays = least.part(of: Design.WideYear.keepsDays) * space.wide
        melting = pose.year * (1 - keepsDays)
        let shrinks = width.part(of: Design.WideYear.asideShrinks)
        aside = Design.WideYear.aside.value(at: 1 - shrinks) * space.wide * pose.year
    }

    /// Returns how high some hours are in a column.
    func height(of hours: Double) -> Double {
        let most = max(frame.height - Design.Strip.head, 0)
        return hours * most / (pose.hours + Design.Strip.spareHours)
    }

    /// Returns a length that grows with a week while its width goes through a range.
    func grown(_ lengths: ClosedRange<Double>, over widths: ClosedRange<Double>) -> Double {
        lengths.value(at: width.part(of: widths))
    }

    /// Returns the middle of a week.
    func middle(of number: Int) -> Double { place(of: Double(number)) }

    /// Returns where a place in time lies, at which a whole number is the middle of a week.
    func place(of week: Double) -> Double {
        let way = week - origin
        return cursor + way * width + aside(way)
    }

    /// Returns the week whose middle lies nearest to a point.
    func week(at point: Double) -> Int {
        let week = Int((origin + (point - cursor) / width).rounded())
        guard aside > 0 else { return week }
        // Where the weeks have moved for the glass, it can be the one beside this.
        let way = point - middle(of: week)
        let next = week + (way < 0 ? -1 : 1)
        return abs(point - middle(of: next)) < abs(way) ? next : week
    }

    /// Returns how far a week a number of weeks after the one at the cursor has moved for the
    /// glass.
    private func aside(_ way: Double) -> Double {
        let weeks = Design.WideYear.weeksAside
        let part = ((weeks + 1 - abs(way)) / weeks).clamped(to: 0...1)
        return aside * way.clamped(to: -1...1) * part
    }

    /// Returns the weeks of which at least a part lies in a box.
    func weeks(in box: Box) -> ClosedRange<Int> { week(at: box.left)...week(at: box.right) }

    /// Returns how much of a week is seen, from 0 to 1, because a whole year stands alone.
    func visibility(of number: Int) -> Double {
        1 - year * (1 - pose.weeksOfYear.share(of: Double(number)))
    }

    /// Returns the width that a week has at rest at a zoom.
    func width(at zoom: Double) -> Double { Foundation.exp(restWidths.value(at: zoom)) }

    /// Returns the zoom at which a week has a width, or the nearest one that two fingers can reach.
    ///
    /// On a part of the way where all weeks are as wide as these, it is the one that is seen.
    func zoom(forWidth width: Double) -> Double {
        let power = Foundation.log(width.clamped(to: reach))
        guard abs(power - widths.value(at: pose.zoom)) > Steps.noise else { return pose.zoom }
        return widths.place(of: power)
    }
}

extension StripScale {
    /// Returns the width of a week for each zoom, as a power.
    ///
    /// In a wide window a week has one width in a month and alone. Where the strip passes a month
    /// there, no part of the way is level.
    ///
    /// - Parameters:
    ///   - space: The widths at rest.
    ///   - year: The width in this year.
    ///   - evenness: How far the way between a few weeks and a year goes evenly, whatever width a
    ///     week has in a quarter, from 0 to 1.
    /// - Returns: The line through the powers of these widths.
    private static func widths(
        in space: StripSpace,
        to year: Double,
        evenly evenness: Double,
    ) -> Steps {
        let (start, end) = (Foundation.log(space.week), Foundation.log(year))
        let turn = Pose.quarter * (1 - evenness * space.wide)
        let evenly = start.mixed(with: end, turn.part(of: Pose.zooms))
        let middle = Foundation.log(space.weekInQuarter)
            .mixed(with: evenly, evenness * (1 - space.wide))
        return Steps([
            Steps.Point(place: Pose.zooms.lowerBound, value: start),
            Steps.Point(place: turn, value: middle),
            Steps.Point(place: Pose.zooms.upperBound, value: end),
        ])
    }
}
