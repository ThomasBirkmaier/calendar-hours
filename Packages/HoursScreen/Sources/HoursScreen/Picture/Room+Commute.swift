public import HoursCore

extension Room {
    /// Returns the height of the line in which opened hours tell the time with the commute, while
    /// days on site have a part of their room, from 0 to 1.
    ///
    /// The hours have this line as long as days on site are used, also in a period without a
    /// commute. So nothing moves while the strip runs. The strip gives the height, and no day of
    /// the week gets lower.
    public func heightOfCommute(onSite: Double) -> Double {
        Design.Open.withCommute * text * onSite
    }

    /// Returns where the time with the commute stands below the hours of a week, a month or a year
    /// at one moment.
    ///
    /// That of a week goes with its days, so in a page and in a sheet it is always there. That of a
    /// month or a year waits like all their small texts while its row is on the way to another
    /// arrangement or has no room for it, so the edge of the row never crosses its digits.
    public func placeOfCommute(in unit: Period.Unit, _ pose: Pose) -> CommutePlace {
        let heights = heights(pose)
        let isOpen = pose.openHours(of: unit).part(of: Design.Open.commuteComes) * pose.onSite
        guard unit != .week else {
            let foot = heights.figure + Design.Open.commuteFoot * text
            let seen = isOpen * settingsWay(pose).besideLine
            return CommutePlace(foot: foot, seen: seen, above: 1, lacking: 0)
        }
        let row = unit == .month ? heights.month : heights.year
        let below = (Design.Row.note - Design.Row.line + Design.Open.withCommute) * text
        let way = arrangementWay(pose)
        let isLow = unit == .year && way.hasPlacesOfSheet
        // A wide window has room to let it go a little slower.
        let words = 1 - pose.settings.part(of: Design.Curtain.wordsGo)
        let foot = row.top + row.bar + below.mixed(with: Design.Open.commuteFoot, row.stacked)
        return CommutePlace(
            foot: foot,
            seen: isOpen * (way.hasPlacesOfPage ? words : pose.besideSettings) * way.commute,
            above: ((row.bottom - foot) / text).part(of: Design.Open.commuteAir),
            lacking: isLow ? 1 - restOfSheet.lineOfYear : 0,
        )
    }

    /// Returns the height of the strip without what it gives for this line.
    ///
    /// The weeks of a page have their width from it, so they keep it when hours open.
    func heightOfStrip(_ pose: Pose) -> Double {
        var closed = pose
        (closed.monthOpen, closed.yearOpen) = (0, 0)
        return strip(closed).height
    }
}

extension WideRoom {
    /// How far the two days that the year has in a sheet are high enough for its texts to go up,
    /// and for this line below its bars, from 0 to 1.
    var raiseOfYear: Double { heights.year.height.part(of: Design.Sheet.raiseOfYear) }
    var lineOfYear: Double { heights.year.height.part(of: Design.Sheet.lineOfYear) }
}

extension Heights {
    /// Returns the heights of the column with a line more at the foot of the row whose hours are
    /// open.
    ///
    /// All that stands in this row keeps its distance from the upper edge.
    func extended(by line: Double, _ pose: Pose) -> Self {
        let month = line * pose.openHours(of: .month)
        let year = line * pose.openHours(of: .year)
        var heights = self
        heights.month.extend(by: month)
        heights.year.top += month
        heights.year.extend(by: year)
        for edge in [\Self.others, \.othersEnd, \.calendars, \.strip] {
            heights[keyPath: edge] += month + year
        }
        return heights
    }

    /// Returns the heights of a page with this line at the foot of both rows, which stand side by
    /// side on the strip, while the hours of one of them are open.
    func extended(inPageBy line: Double, _ pose: Pose) -> Self {
        let more = line * min(pose.openHours(of: .month) + pose.openHours(of: .year), 1)
        var heights = self
        heights.month.extend(by: more)
        heights.year.extend(by: more)
        heights.strip += more
        return heights
    }

    /// Returns the heights of a sheet with room for this line below the bars.
    ///
    /// The strip gives nothing here: the year makes room in its two rows at all times, and below
    /// the month only the frame reaches further down.
    ///
    /// - Parameters:
    ///   - part: How far the texts of the year go up for it, from 0 to 1.
    ///   - pose: What is seen.
    /// - Returns: The heights, of which only those of month and year have changed.
    func extended(inSheetBy part: Double, _ pose: Pose) -> Self {
        var heights = self
        heights.month.extend(
            by: Design.WideFrame.commute * pose.openHours(of: .month) * pose.onSite
        )
        heights.year = year.raised(by: Design.Open.commuteFoot.half * part * pose.onSite)
        return heights
    }
}
