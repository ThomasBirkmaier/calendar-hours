import HoursCore

/// Writes the twelve months below a whole year.
///
/// Each one has a twelfth of the year, because the columns of a month with four weeks are too
/// narrow for some names. In a wide window they have room, and there each month stands in the
/// middle between its lines.
///
/// The names of all months have the same form, and their figures the same size. The width of the
/// year at rest decides, so nothing changes on the way. While a hand pulls the strip to another
/// year, both years have their months, and each month goes as it leaves the strip.
struct YearLabels {
    private typealias Label = Design.Label
    private typealias Wide = Design.WideLabel

    private static let count = 12

    private let scale: StripScale
    private let texts: StripTexts
    /// The years that can be seen, which is one at rest.
    private let years: [Period]
    /// A twelfth of a year.
    private let twelfth: Double
    /// How far December and January draw back from each other in a week that belongs to both years.
    private let parting: Double
    /// Whether the months have their full names, or only one letter, as in the narrowest windows.
    private let isWhole: Bool
    private let isLetter: Bool
    /// Whether the figures are smaller, so that three digits fit into a twelfth.
    private let isSmall: Bool

    private var wide: Double { scale.space.wide }

    /// Creates the months of the year on the strip at the moment of a scale.
    init(_ scale: StripScale, _ texts: StripTexts) {
        self.scale = scale
        self.texts = texts
        let place = scale.pose.yearPlace
        years = place.isWhole ? [Period(.year, containing: scale.day)] : place.neighbours
        // It begins from nothing with the pull, so no name jumps.
        let way = abs(place.distance(to: YearPlace(years: place.years.rounded())))
        let ends = place.neighbours.map(Weeks.touching)
        let isShared = years.count > 1 && ends[0].upperBound == ends[1].lowerBound
        parting = isShared ? scale.width.half * min(way / Label.parting, 1) : 0
        let months = Double(Self.count)
        let weeks = scale.pose.weeksOfYear.length
        twelfth = weeks * scale.width / months
        let atRest = scale.width(at: Pose.zooms.upperBound)
        isSmall = twelfth * atRest / scale.width - Label.between < Label.figure
        // Beside its days a year is narrower, but names that fit without them still do.
        isLetter = scale.yearOfHours / months - Label.between < Label.shortMonth
        let isFull = scale.yearOfHours / weeks * Wide.weeksOfMonth > Wide.fullNames
        isWhole = scale.space.wide > 1.0.half && isFull
    }

    /// Returns all of them.
    func labels(opacity: Double) -> [MonthLabel] {
        years.flatMap { year in year.parts.indices.map { label(year, $0, opacity: opacity) } }
            .filter { $0.name.opacity > 0 }
    }

    /// Returns one month of a year by its place in it.
    private func label(_ year: Period, _ index: Int, opacity: Double) -> MonthLabel {
        // The figures of the work go before those of days or of a calendar come.
        let turning = scale.share.turning * scale.pose.calendar.turning
        let period = year.parts[index]
        let month = period.days.lowerBound.month
        let (left, right) = sides(of: period, index, in: year)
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
            figure: figure(of: period, in: year, from: left, to: right)?
                .faded(to: seen * turning),
        )
    }

    /// Returns where a month of a year begins and ends.
    ///
    /// All weeks that touch the year belong to it, also where they count to a month beside it.
    private func sides(of month: Period, _ index: Int, in year: Period)
        -> (left: Double, right: Double)
    {
        // At rest the year begins with the strip, also one that has only just come there.
        let first =
            years.count == 1
            ? scale.pose.firstWeek : Double(Weeks.touching(year).lowerBound)
        let start = scale.place(of: first) - scale.width.half
        let isLast = index == Self.count - 1
        let left = start + Double(index) * twelfth + (index == 0 && year != years[0] ? parting : 0)
        let right =
            start + Double(index + 1) * twelfth - (isLast && year == years[0] ? parting : 0)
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
    private func figure(
        of month: Period,
        in year: Period,
        from left: Double,
        to right: Double,
    ) -> Mark? {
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

    /// Returns how much is seen of a month whose name the edge would cut: in a wide window on the
    /// way to a year, and everywhere on the way from one year to another.
    private func inside(_ name: Box) -> Double {
        let half = isWhole ? Wide.month : Wide.shortMonth
        let way = min(name.middle - scale.frame.left, scale.frame.right - name.middle)
        let atEdge = 1.0.mixed(with: (way - half).part(of: Wide.edgeFades), wide)
        guard years.count > 1 else { return atEdge }
        let weeks = scale.pose.weeksOfYear
        let first = scale.place(of: weeks.first) - scale.width.half
        let last = scale.place(of: weeks.last) + scale.width.half
        // A month has gone once half of it lies beside the year.
        return (min(name.middle - first, last - name.middle) / twelfth.half).clamped(to: 0...1)
    }
}
