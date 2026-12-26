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
    public func placeOfCommute(in unit: Period.Unit, _ pose: Pose) -> CommutePlace {
        let heights = heights(pose)
        let below = Design.Open.withCommute * text
        let foot =
            switch unit {
            case .week: heights.figure + Design.Open.commuteFoot * text
            case .month: heights.month.top + heights.month.note + below
            case .year: heights.year.top + heights.year.note + below
            }
        let open = pose.openHours(of: unit).part(of: Design.Open.commuteComes)
        return CommutePlace(foot: foot, opacity: open * pose.besideSettings * pose.onSite)
    }
}

extension Heights {
    /// Returns the heights with a line more at the foot of the row whose hours are open.
    ///
    /// All that stands in this row keeps its distance from the upper edge.
    func extended(by line: Double, _ pose: Pose) -> Self {
        let month = line * pose.openHours(of: .month)
        let year = line * pose.openHours(of: .year)
        var heights = self
        heights.month.height += month
        heights.year.top += month
        heights.year.height += year
        for edge in [\Self.others, \.othersEnd, \.calendars, \.strip] {
            heights[keyPath: edge] += month + year
        }
        return heights
    }
}
