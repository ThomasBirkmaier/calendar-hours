public import HoursCore

extension Room {
    private typealias Figure = Design.OpenFigure
    private typealias Wide = Design.WideFrame

    /// Where the frame stands around a figure of a week, of a month or of a year.
    private struct Place {
        /// How far the figure is open, from 0 to 1.
        let open: Double
        /// How far that is the one of the days on site and not that of the hours, from 0 to 1.
        let days: Double
        /// How much of it is seen, from 0 to 1.
        let seen: Double
        let top: Double
        let foot: Double
        let columns: Columns

        /// The sides of the frame.
        var left: Double { left(days) }
        var right: Double { right(days) }

        /// Returns the box of the frame around the hours or around the days on site.
        func box(ofDays isOfDays: Bool) -> Box {
            let part = isOfDays ? 1.0 : 0
            let start = left(part)
            return Box(left: start, top: top, width: right(part) - start, height: foot - top)
        }

        private func left(_ days: Double) -> Double {
            (columns.left - Columns.outside).mixed(with: columns.line, days)
        }

        private func right(_ days: Double) -> Double {
            columns.hoursEnd.mixed(with: columns.right + Columns.outside, days)
        }
    }

    /// Where the figure of the month stands among the places of the frame.
    private static let placeOfMonth = 2

    /// Returns the hairlines around the figures above the strip that are open, or nothing while
    /// none is.
    ///
    /// They lie on the lines between the rows and take their place, so they are drawn after them.
    /// One goes from figure to figure as long as these stand still, also from one leaf to the
    /// other. The open week has another one, which comes and goes at its place, because a way from
    /// there would lead through its days. When somebody stops using days on site, their frame
    /// leaves with them, and the hours of the same month or year have one of their own.
    public func frames(_ pose: Pose) -> [Mark] {
        let heights = heights(pose)
        return ([week(pose, heights)] + others(pose, places(pose, heights)))
            .map { $0.faded(to: pose.besideSettings) }
            .filter(\.isSeen)
    }

    /// Returns the box around the hours or the days on site of a week, of a month or of a year of a
    /// page or a sheet.
    ///
    /// It is that of their frame, but for the line of the time with the commute, which only opened
    /// hours have. So the boxes of a row touch at its upright line, and without days on site the
    /// hours have all of it.
    public func box(of unit: Period.Unit, isOnSite: Bool, _ pose: Pose) -> Box {
        let places = places(pose, heights(pose))
        return switch unit {
        case .week: places[0].box(ofDays: isOnSite)
        case .month: places[Self.placeOfMonth].box(ofDays: isOnSite)
        case .year: places[places.count - 1].box(ofDays: isOnSite)
        }
    }

    /// Returns how far the words above the days on site of the week move to the left, because in a
    /// page and in a sheet a chevron behind them says that these days are open.
    public func besideChevron(_ pose: Pose) -> Double {
        Wide.chevron * daysOnSite(pose).ofWeek * arrangementWay(pose).rows
    }

    /// Returns how much is seen of these words, from 0 to 1.
    ///
    /// The column of a window has no headline above the figure of the week, so there the large
    /// figure of the open days on site takes their place.
    public func rateTitle(_ pose: Pose) -> Double {
        hasTitleBar ? 1 - pose.shareAbove.part(of: Wide.titleGoes) : 1
    }

    /// Returns the frame of the open week, which comes with the finger that pulls it open.
    ///
    /// Where its days always stand, no hours of a week are open and it has none.
    private func week(_ pose: Pose, _ heights: Heights) -> Mark {
        let columns = columns(pose)
        let top = heights.headline - Figure.head * text
        let foot = heights.figure + Figure.foot * text + heightOfCommute(onSite: pose.onSite)
        let left = columns.left - Columns.outside
        let box = Box(
            left: left,
            top: top,
            width: columns.hoursEnd - left,
            height: foot - top,
        )
        let stands = arrangementWay(pose).rows
        return frame(around: box, seen: pose.opening.part(of: Figure.comes) * (1 - stands))
    }

    /// Returns how far the days on site of the week are open, and which part of the way a row has
    /// gone from its hours to its days on site.
    ///
    /// In the column all days on site stand below each other. So from the hours of a month to
    /// those of the week the frame first gets narrow and then rises. From leaf to leaf it goes
    /// straight.
    private func daysOnSite(_ pose: Pose) -> (ofWeek: Double, ofRow: Double) {
        let share = pose.share.clamped(to: 0...1)
        let row = pose.monthOpen.clamped(to: 0...1) + pose.yearOpen.clamped(to: 0...1)
        guard row > 0 else { return (share, 0) }
        let wide = arrangementWay(pose).rows
        return (
            max(share - row, 0).mixed(with: pose.weekShare, wide),
            (share / max(share, row)).mixed(with: min((share - pose.weekShare) / row, 1), wide),
        )
    }

    /// Returns the places of the frame around the days on site of the week, around its hours and
    /// around a figure of the month and of the year.
    private func places(_ pose: Pose, _ heights: Heights) -> [Place] {
        let wide = arrangementWay(pose).rows
        let (ofWeek, ofRow) = daysOnSite(pose)
        let head = (Figure.head * text).mixed(with: Wide.head, wide)
        // It stays clear of the times of day, which begin close below the bar in a low window.
        let foot = min(heights.line + Wide.foot, footOfTimes(pose) - Wide.times)
        // The month goes to the sheet at once, because nothing of it is seen then.
        let row = heightsBeforeSheet(pose).month.top
        return [
            Place(
                open: ofWeek,
                days: 1,
                seen: 1,
                top: heights.headline - head,
                foot: row.mixed(with: foot, wide),
                columns: columns(pose),
            ),
            Place(
                open: pose.weekFramed.clamped(to: 0...1),
                days: 0,
                seen: besideLine(pose),
                top: heights.headline - head,
                foot: row.mixed(with: foot, wide),
                columns: columns(pose),
            ),
            Place(
                open: pose.monthOpen.clamped(to: 0...1),
                days: ofRow,
                seen: heights.month.seen,
                top: heights.month.top,
                foot: heights.month.bottom,
                columns: columns(pose, of: .month),
            ),
            Place(
                open: pose.yearOpen.clamped(to: 0...1),
                days: ofRow,
                seen: 1,
                top: heights.year.top,
                foot: heights.year.bottom,
                columns: columns(pose, of: .year),
            ),
        ]
    }

    /// Returns how much is seen of a frame of the week that reaches down to its line, from 0 to 1,
    /// because it waits until the days are back there.
    private func besideLine(_ pose: Pose) -> Double {
        let falls = pose.opening * (1 - arrangementWay(pose).rows)
        return 1 - falls.part(of: Figure.daysReturn)
    }

    /// Returns the frame of the hours of a month or a year, of those of a week whose calendars are
    /// open and of all days on site, or nothing when none of them is open.
    ///
    /// Where a cause withholds the days on site, their place is empty and has none.
    private func others(_ pose: Pose, _ places: [Place]) -> [Mark] {
        let all = places.reduce(0) { $0 + $1.open }
        let shown = places.reduce(0) { $0 + $1.open * $1.seen }
        guard shown > 0 else { return [] }
        // A number on the way of the frame from one figure to another one, of which one that is not
        // seen has no say.
        func mixed(_ value: (Place) -> Double) -> Double {
            places.reduce(0) { $0 + $1.open * $1.seen * value($1) } / shown
        }
        let (top, foot, seen) = (mixed(\.top), mixed(\.foot), shown / all)
        let share = pose.share.clamped(to: 0...1)
        let rate = share * besideLine(pose)
        let hours = all - daysOnSite(pose).ofWeek
        let frame = { (left: Double, right: Double, part: Double) in
            let box = Box(left: left, top: top, width: right - left, height: foot - top)
            return self.frame(around: box, seen: part * seen)
        }
        guard pose.onSite == 1 else {
            // One that went from the one to the other would run through the texts between them.
            // When a rate opens or closes within half a second of this change, one that is still
            // on such a way gives way to both at once, or both to one.
            let edge = mixed(\.columns.shareEnd) + Columns.outside
            let start = mixed(\.columns.left) - Columns.outside
            return [
                frame(mixed(\.columns.line), edge, rate * pose.daysKnown),
                frame(start, mixed(\.columns.hoursEnd), hours * (1 - share)),
            ]
        }
        let known = 1.0.mixed(with: pose.daysKnown, mixed(\.days))
        return [frame(mixed(\.left), mixed(\.right), min(rate + hours, 1) * known)]
    }

    /// Returns the line whose middle lies on the edges of a box, as every other line there does,
    /// with both of its sides between two pixels.
    private func frame(around box: Box, seen: Double) -> Mark {
        let width = pixels.width(Design.Line.hair)
        let left = pixels.middle(near: box.left, width: width) - width.half
        let top = pixels.middle(near: box.top, width: width) - width.half
        let block = Mark.Block(
            box: Box(
                left: left,
                top: top,
                width: pixels.middle(near: box.right, width: width) + width.half - left,
                height: pixels.middle(near: box.bottom, width: width) + width.half - top,
            ),
            corners: Corners(upper: Figure.radius, lower: Figure.radius),
            outline: width,
        )
        return Mark(form: .block(block), tone: .edge, opacity: seen)
    }
}
