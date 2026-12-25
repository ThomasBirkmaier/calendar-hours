extension Room {
    private typealias List = Design.List

    /// The height for all lines together above the lowest strip.
    private var listSpace: Double {
        let top = narrowed(from: rest.month.top).others + List.head * text
        return base - List.strip - List.foot - top
    }

    /// Returns where the calendars of the list stand, as many as have a place, in the order in
    /// which one reads them.
    ///
    /// When there are more of them, the last place leads to the next ones.
    public func calendarCells(_ pose: Pose) -> [Box] {
        let columns = columns(pose)
        let width = (columns.right - columns.left + List.gap) / Double(List.columns)
        let top = heights(pose).others + List.head * text
        let height = lineHeight(pose)
        // On the way to another year, a line that has begun has its calendars.
        let count = Int(lines(pose).rounded(.up)) * List.columns
        return (0..<count)
            .map { index in
                let (line, column) = index.quotientAndRemainder(dividingBy: List.columns)
                return Box(
                    left: columns.left + Double(column) * width,
                    top: top + Double(line) * height,
                    width: width - List.gap,
                    height: height,
                )
            }
    }

    /// Returns everything as it stands with the list open.
    ///
    /// It depends on how many calendars have events in the year, so nothing moves while the strip
    /// runs through it.
    func list(_ pose: Pose) -> Heights {
        var heights = narrowed(from: rest.month.top)
        heights.calendars = heights.others + Design.OtherCalendars.head * text
        heights.strip = heights.others + List.head * text + lines(pose) * lineHeight(pose)
        heights.strip += List.foot
        heights.othersEnd = heights.strip
        return heights
    }

    /// Returns how many lines have room among those that the calendars need.
    ///
    /// They are no whole number while the strip goes to a year with more or fewer calendars.
    private func lines(_ pose: Pose) -> Double {
        let most = (listSpace / (List.line.lowerBound * text)).rounded(.down)
        return pose.lines.clamped(to: 1...max(most, 1))
    }

    private func lineHeight(_ pose: Pose) -> Double {
        (listSpace / text / lines(pose)).clamped(to: List.line) * text
    }
}
