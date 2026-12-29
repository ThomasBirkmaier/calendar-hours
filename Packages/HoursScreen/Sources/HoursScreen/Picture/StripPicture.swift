public import HoursCore

/// Draws the strip of weeks for one moment.
public struct StripPicture: Sendable {
    /// The hours that the longest of all weeks needs, or a few more when all are short.
    let mostHours: Double
    let columns: [Int: WeekColumn]
    /// The hours of the other calendars.
    let calendars: CalendarWeeks
    let today: Day
    /// What it writes from what is known now.
    let texts: StripTexts
    /// The same from what was known when it came out of another picture, or nil.
    private var lastTexts: StripTexts?
    /// The same from when days on site were in use last, as long as anything of them is seen.
    private var lastTextsOnSite: StripTexts?
    /// The hours that filled the height of the strip when it came out of another picture.
    private(set) var lastMostHours: Double
    /// The weeks that were otherwise before this picture, as they were.
    private(set) var past: [Int: ChangingWeeks<WeekColumn>.Past] = [:]
    /// The same for the hours of the calendars.
    private var pastHours: [Int: ChangingWeeks<CalendarHours>.Past] = [:]
    /// What a pointer reads at the moment of the drawing.
    var pointer = PointerReading.Seen()
    /// The light in which it is seen.
    var light = Light.full

    /// Whether no reading counts, so that nothing is known of any week.
    ///
    /// A missing work calendar only takes the columns away.
    public var isEmpty: Bool { columns.isEmpty && texts.facts.reading.content == nil }
    /// Whether anything on the strip has another height than before this picture.
    var changes: Bool { !past.isEmpty || !pastHours.isEmpty }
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
        lastMostHours = mostHours
    }

    /// Lets the picture come out of another one that is on show.
    ///
    /// - Parameters:
    ///   - other: The picture on show.
    ///   - scale: The scale of this moment.
    /// - Returns: The same picture, in which each week goes evenly from what it is on the screen to
    ///   what it is now. One that has not been read before grows from its line, and one that is not
    ///   known any more sinks into it. `Screen.fit` says when they set out. A way on which a week
    ///   already is goes on meanwhile. An empty picture takes nothing over, because what was on
    ///   show does not count any more.
    public func replacing(_ other: Self, on scale: StripScale) -> Self {
        guard !isEmpty else { return self }
        var picture = self
        let before = other.columns(in: scale.pose).past(before: columns)
        picture.past = scale.pose.leavesOpenGrid ? before.mapValues(\.inOrder) : before
        picture.pastHours = other.hours(in: scale.pose).past(before: calendars.weeks)
        picture.lastMostHours = scale.pose.hours
        picture.lastTexts = other.texts(in: scale.pose)
        picture.lastTextsOnSite =
            scale.pose.onSite > 0 ? other.textsOnSite(in: scale.pose) : nil
        return picture
    }

    /// Returns what the strip writes in a pose.
    ///
    /// On the way to a week that a changed setting changes, a picture that waits to set out still
    /// writes what was on show, as the page does.
    func texts(in pose: Pose) -> StripTexts {
        let waits = pose.tellsOfLastFacts && pose.renewal == 0
        return waits ? lastTexts ?? texts : texts
    }

    /// Returns the same for what it writes of days on site.
    ///
    /// When these go out of use, the rates of the months stay what they were until nothing is seen
    /// of them.
    private func textsOnSite(in pose: Pose) -> StripTexts {
        let now = texts(in: pose)
        return now.facts.countsDaysOnSite ? now : lastTextsOnSite ?? now
    }

    /// Returns the texts of the months, which have rates above their names while days are open.
    private func textsOfMonths(in pose: Pose) -> StripTexts {
        pose.showsDays ? textsOnSite(in: pose) : texts(in: pose)
    }

    /// Returns the weeks as they are in a pose.
    func columns(in pose: Pose) -> ChangingWeeks<WeekColumn> {
        ChangingWeeks(columns, after: past, in: pose)
    }

    /// Returns the hours of the calendars as they are in a pose.
    func hours(in pose: Pose) -> ChangingWeeks<CalendarHours> {
        ChangingWeeks(calendars.weeks, after: pastHours, in: pose)
    }

    /// Returns everything that is drawn beside the glass at the moment of a scale, what lies behind
    /// first.
    ///
    /// The last mark is the sheet below the glass, which covers the strip.
    public func marks(on scale: StripScale) -> [Mark] {
        let picture = FramePicture(scale: scale)
        let shape = RunnerShape(on: scale)
        let marks =
            [hairline(at: scale.frame.top, on: scale), index(on: scale)]
            + weeks(scale.visible, on: scale, isOnGlass: false, isBent: false)
            + [TickPicture(scale: scale).now(present)]
            + labels(on: scale, isOnGlass: false) + picture.fades
            + WeekdayLabels(scale: scale).marks + [picture.frame, shape.sheet]
        return marks.filter(\.isSeen).map { $0.sharp(on: scale.pixels) }
    }

    /// Returns the glass at the moment of a scale with everything that is seen in it.
    ///
    /// Its rims do not bend the weeks for someone who wants less transparency or more contrast.
    public func runner(on scale: StripScale, isBent: Bool = true) -> Runner {
        let shape = RunnerShape(on: scale)
        let bend = isBent ? Bend(shape, on: scale) : nil
        let weeks = scale.weeks(in: shape.box)
        let cursor = CursorPicture(
            target: TargetPicture(columns: columns(in: scale.pose), scale: scale),
            calendar: CalendarPicture(weeks: hours(in: scale.pose), scale: scale),
            present: present,
        )
        let marks = self.weeks(weeks, on: scale, isOnGlass: true, isBent: isBent)
            .filter(\.isSeen)
            .compactMap { mark in
                guard let bend else { return mark.sharp(on: scale.pixels) }
                return bend.seen(mark, on: scale.pixels)
            }
        return Runner(
            box: scale.pixels.box(shape.box),
            rest: scale.pixels.box(shape.rest),
            radius: shape.radius,
            rim: shape.rim,
            growth: scale.pose.grasp.clamped(to: 0...1),
            marks: marks + cursor.gaps.filter(\.isSeen),
            labels: labels(on: scale, isOnGlass: true),
            months: MonthLabels(scale: scale, texts: textsOfMonths(in: scale.pose)).labels()
                .map { $0.lit(by: light, showsDays: scale.pose.showsDays) },
            cursor: cursor.marks.filter(\.isSeen).map { $0.sharp(on: scale.pixels) },
        )
    }
}
