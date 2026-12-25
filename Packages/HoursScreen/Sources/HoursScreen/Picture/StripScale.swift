import Foundation
import HoursCore

/// Where weeks and days lie on the strip at one moment.
public struct StripScale: Hashable, Sendable {
    /// Where the strip lies.
    let frame: Box
    /// The width of a week.
    let width: Double
    /// The place of the cursor.
    public let cursor: Double
    /// The state of the picture that the scale belongs to.
    let pose: Pose
    /// The day that says of which week, which month and which year the figures tell.
    let day: Day
    /// The pixels of the screen.
    let pixels: Pixels
    /// The width of a week for each zoom, as a power, so that a pinch feels the same everywhere.
    private let widths: Steps
    /// The same at rest, whether the strip passes the month now or not.
    private let restWidths: Steps
    /// The widths that two fingers can give a week.
    private let reach: ClosedRange<Double>

    /// How far a whole year has the strip for itself, from 0 to 1.
    var year: Double { pose.year }

    /// How far the hours have turned into days, from 0 to 1, without the swing beyond the ends.
    var share: Double { pose.share.clamped(to: 0...1) }

    /// The line on which the columns stand.
    var base: Double { frame.bottom }
    /// The width of the column of a week, with some space beside it.
    var columnWidth: Double {
        width - grown(Design.Column.sides, over: Design.Column.sidesGrow)
    }
    /// How round its corners are.
    var columnRadius: Double {
        grown(Design.Column.radius, over: Design.Column.radiusGrows)
    }
    /// The width of the bar of a week in a year, in whole pixels, because one more or less is seen
    /// among so many.
    var barWidth: Double { pixels.width(width - Design.Column.barSides) }
    /// The height of a row in the grid of days.
    var row: Double { (frame.height - Design.Column.gridHead) / Double(Design.Open.workingDays) }
    /// The width that a year has in a narrow frame while it shows hours, whatever is open now.
    ///
    /// Beside its days the letters of the weekdays need some of it.
    var yearOfHours: Double {
        let (left, right) = Self.besideYear(on: frame.width, 0)
        return frame.width - left - right
    }
    /// The weeks of which at least a part can be seen.
    var visible: ClosedRange<Int> { weeks(in: frame) }

    /// Creates the scale.
    ///
    /// The weeks of a whole year lie between the margins of the strip.
    init(_ pose: Pose, telling day: Day, in frame: Box, on pixels: Pixels) {
        typealias Strip = Design.Strip
        self.pose = pose
        self.day = day
        self.frame = frame
        self.pixels = pixels
        let growth = Strip.growth(frame.width)
        let (left, right) = Self.besideYear(on: frame.width, pose.share)
        let weeks = pose.lastWeek - pose.firstWeek + 1
        let least = ((frame.width - left - right) / weeks).clamped(to: Strip.weekInYear)
        let most = Strip.week(on: frame.width)
        reach = least...most * Strip.widest
        let quarter = Strip.weekInQuarter.value(at: growth)
        restWidths = Self.widths(from: most, to: least, over: quarter, evenly: 0)
        widths = Self.widths(from: most, to: least, over: quarter, evenly: pose.evenness)
        width = Foundation.exp(widths.value(at: pose.zoom))
        // In weeks and months the strip runs under a cursor at rest; in a year the cursor runs. On
        // the way it goes straight to its place there, and when the week lies in another year, to
        // the end of this one. So it never leaves the screen.
        let middle = frame.middle + (left - right).half
        let week = max(min(pose.week, pose.lastWeek), pose.firstWeek)
        let place = middle + (week - (pose.firstWeek + pose.lastWeek).half) * least
        cursor = frame.middle.mixed(with: place, pose.year)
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
    func place(of week: Double) -> Double { cursor + (week - pose.week) * width }

    /// Returns the week whose column lies at a point.
    func week(at point: Double) -> Int {
        Int((pose.week + (point - cursor) / width).rounded())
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
    func zoom(forWidth width: Double) -> Double {
        widths.place(of: Foundation.log(width.clamped(to: reach)))
    }
}

extension StripScale {
    /// Returns the space on the left and on the right of a year, in a frame of a width and with a
    /// part of the days open.
    private static func besideYear(
        on width: Double,
        _ share: Double,
    ) -> (left: Double, right: Double) {
        typealias Strip = Design.Strip
        let growth = Strip.growth(width)
        let left = Strip.yearLeft.value(at: growth)
            .mixed(with: Strip.daysLeft.value(at: growth), share)
        let right = Strip.yearRight.value(at: growth)
            .mixed(with: Strip.daysRight.value(at: growth), share)
        return (left, right)
    }

    /// Returns the width of a week for each zoom, as a power.
    ///
    /// - Parameters:
    ///   - week: The width with a few weeks on show.
    ///   - year: The width in a year.
    ///   - quarter: The width in a quarter, where a month is framed.
    ///   - evenness: How far the way between a few weeks and a year goes evenly, whatever width a
    ///     week has in a quarter, from 0 to 1.
    /// - Returns: The line through the powers of these widths.
    private static func widths(
        from week: Double,
        to year: Double,
        over quarter: Double,
        evenly evenness: Double,
    ) -> Steps {
        let (start, end) = (Foundation.log(week), Foundation.log(year))
        let evenly = start.mixed(with: end, Pose.quarter.part(of: Pose.zooms))
        let middle = Foundation.log(quarter).mixed(with: evenly, evenness)
        return Steps([
            Steps.Point(place: Pose.zooms.lowerBound, value: start),
            Steps.Point(place: Pose.quarter, value: middle),
            Steps.Point(place: Pose.zooms.upperBound, value: end),
        ])
    }
}
