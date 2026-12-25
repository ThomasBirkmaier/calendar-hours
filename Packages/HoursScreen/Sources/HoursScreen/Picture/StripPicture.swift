public import HoursCore

/// Draws the strip of weeks for one moment.
public struct StripPicture: Sendable {
    /// The hours that the longest of all weeks needs, or a few more when all are short.
    let mostHours: Double
    let columns: [Int: WeekColumn]
    /// The hours of the calendars without a role.
    let calendars: CalendarWeeks
    let today: Day
    let texts: StripTexts

    /// Whether no week has been read or something withholds all of them.
    public var isEmpty: Bool { columns.isEmpty && calendars.isEmpty }
    /// The number of the present week.
    var present: Int { Weeks.number(of: today) }

    /// Creates the picture of all weeks that have been read.
    ///
    /// - Parameters:
    ///   - facts: What is known.
    ///   - formats: How the device writes numbers and dates.
    public init(_ facts: Facts, _ formats: Formats) {
        let weeks = Set((facts.snapshot.content?.days ?? []).flatMap(Weeks.touching))
        let found = weeks.compactMap { week in
            WeekColumn(Weeks.week(week), facts).map { (week, $0) }
        }
        self.init(
            Dictionary(uniqueKeysWithValues: found),
            CalendarWeeks(weeks, facts),
            facts,
            formats,
        )
    }

    /// Creates the picture of some weeks by their numbers.
    init(
        _ columns: [Int: WeekColumn],
        _ calendars: CalendarWeeks,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        self.columns = columns
        self.calendars = calendars
        today = facts.moment.today
        texts = StripTexts(facts, formats)
        mostHours = columns.values.flatMap { [$0.hours, $0.target ?? 0] }
            .reduce(Design.Strip.leastHours, max)
    }

    /// Returns everything that is drawn beside the glass at the moment of a scale, what lies behind
    /// first.
    ///
    /// The last mark is the sheet below the glass, which covers the strip.
    public func marks(on scale: StripScale) -> [Mark] {
        let picture = FramePicture(scale: scale)
        let grid = GridLabels(scale: scale, texts: texts, today: today)
        let marks =
            [hairline(at: scale.frame.top, on: scale)]
            + weeks(scale.visible, on: scale, isOnGlass: false)
            + [TickPicture(scale: scale).now(present)]
            + labels(of: scale.visible, on: scale, isOnGlass: false)
            + picture.fades + grid.letters + [picture.frame, RunnerShape(on: scale).sheet]
        return marks.filter(\.isSeen).map { $0.sharp(on: scale.pixels) }
    }

    /// Returns the glass at the moment of a scale with everything that is seen in it.
    ///
    /// Its rims do not bend the weeks for someone who wants less transparency or more contrast.
    public func runner(on scale: StripScale, isBent: Bool = true) -> Runner {
        let shape = RunnerShape(on: scale)
        let bend = isBent ? Bend(shape, on: scale) : nil
        let labelBox = isBent ? shape.labelBox : shape.box
        let weeks = scale.weeks(in: shape.box)
        let cursor = CursorPicture(
            target: TargetPicture(columns: columns, scale: scale),
            calendar: CalendarPicture(weeks: calendars, scale: scale),
            present: present,
        )
        let marks = self.weeks(weeks, on: scale, isOnGlass: true)
            .filter(\.isSeen)
            .compactMap { mark in
                guard let bend else { return mark.sharp(on: scale.pixels) }
                return bend.seen(mark, on: scale.pixels)
            }
        return Runner(
            box: scale.pixels.box(shape.box),
            rest: scale.pixels.box(shape.rest),
            radius: shape.radius,
            marks: marks + cursor.gaps.filter(\.isSeen),
            labels: labels(of: scale.weeks(in: labelBox), on: scale, isOnGlass: true),
            labelBox: labelBox,
            months: MonthLabels(scale: scale, texts: texts).labels(),
            cursor: cursor.marks.filter(\.isSeen).map { $0.sharp(on: scale.pixels) },
        )
    }
}
