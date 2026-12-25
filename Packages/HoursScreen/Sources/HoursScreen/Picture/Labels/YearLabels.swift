import HoursCore

/// Writes the twelve months below a whole year.
///
/// Each one has a twelfth of the year, because the columns of a month with four weeks are too
/// narrow for some names. In a wide window they have room, and there each month stands in the
/// middle between its lines.
///
/// The names of all months have the same form, and their figures the same size. The width of the
/// year at rest decides, so nothing changes on the way.
struct YearLabels {
    private typealias Label = Design.Label
    private typealias Wide = Design.WideLabel

    private let scale: StripScale
    private let texts: StripTexts
    private let months: [Period]
    /// Where the year begins, and a twelfth of it.
    private let start: Double
    private let twelfth: Double
    /// Whether the months have their full names, or only one letter, as in the narrowest windows.
    private let isWhole: Bool
    private let isLetter: Bool
    /// Whether the figures are smaller, so that three digits fit into a twelfth.
    private let isSmall: Bool

    private var wide: Double { scale.space.wide }

    /// Creates the months of the year of which the figures tell, at the moment of a scale.
    init(_ scale: StripScale, _ texts: StripTexts) {
        self.scale = scale
        self.texts = texts
        months = Period(.year, containing: scale.day).parts
        let count = Double(months.count)
        start = scale.place(of: scale.pose.firstWeek) - scale.width.half
        twelfth = (scale.place(of: scale.pose.lastWeek) + scale.width.half - start) / count
        let atRest = scale.width(at: Pose.zooms.upperBound)
        isSmall = twelfth * atRest / scale.width - Label.between < Label.figure
        // Beside its days a year is narrower, but names that fit without them still do.
        isLetter = scale.yearOfHours / count - Label.between < Label.shortMonth
        let weeks = scale.pose.lastWeek - scale.pose.firstWeek + 1
        let isFull = scale.yearOfHours / weeks * Wide.weeksOfMonth > Wide.fullNames
        isWhole = scale.space.wide > 1.0.half && isFull
    }

    /// Returns all of them.
    func labels(opacity: Double) -> [MonthLabel] {
        // The figures of the work go before those of days or of a calendar come.
        let turning = scale.share.turning * scale.pose.calendar.turning
        return months.enumerated()
            .map { index, period in
                let month = period.days.lowerBound.month
                let (left, right) = sides(of: period, index)
                let name = scale.room(
                    on: Label.secondInYear,
                    Label.plain,
                    from: left + Label.between.half,
                    width: right - left - Label.between,
                )
                let seen = opacity * inside(name)
                return MonthLabel(
                    id: Months.number(of: month),
                    name: scale.mark(of: month, names(of: month), name, .center, isSmall: false)
                        .faded(to: seen),
                    figure: figure(of: period, from: left, to: right)?.faded(to: seen * turning),
                )
            }
    }

    /// Returns where a month begins and ends.
    ///
    /// All weeks that touch the year belong to it, also where they count to a month beside it.
    private func sides(of month: Period, _ index: Int) -> (left: Double, right: Double) {
        let (left, right) = (start + Double(index) * twelfth, start + Double(index + 1) * twelfth)
        let isLast = index == months.count - 1
        return (
            left.mixed(with: index == 0 ? left : scale.line(of: month), wide),
            right.mixed(with: isLast ? right : scale.line(of: month.advanced(by: 1)), wide),
        )
    }

    /// Returns the name of a month from its longest to its shortest form.
    private func names(of month: Month) -> [String] {
        if isWhole { return [month.name, month.shortName] }
        return [isLetter ? String(month.name.prefix(1)) : month.shortName]
    }

    /// Returns the hours of a month, or its attendance rate once the days on site are open.
    private func figure(of month: Period, from left: Double, to right: Double) -> Mark? {
        let year = Period(.year, containing: scale.day)
        let text =
            scale.pose.showsDays
            ? texts.rate(of: month)
            : texts.hours(of: scale.pose.shownCalendar, in: month, of: year)
        // A small figure needs the whole width, and its digits still leave a space.
        let style = isSmall ? Label.small : Label.plain
        let room = scale.room(on: Label.first, style, from: left, width: right - left)
        return text.map { text in
            scale.mark(
                of: month.days.lowerBound.month,
                [text],
                room,
                .center,
                isSmall: isSmall,
            )
        }
    }

    /// Returns how much is seen of a month in a wide window, whose edge would cut its name on the
    /// way to a year.
    private func inside(_ name: Box) -> Double {
        let half = isWhole ? Wide.month : Wide.shortMonth
        let way = min(name.middle - scale.frame.left, scale.frame.right - name.middle)
        return 1.0.mixed(with: (way - half).part(of: Wide.edgeFades), wide)
    }
}
