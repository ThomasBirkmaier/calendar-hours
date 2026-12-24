public import HoursCore

/// Draws the strip of weeks for one moment.
public struct StripPicture: Sendable {
    /// The hours that the longest of all weeks needs, or a few more when all are short.
    let mostHours: Double
    let columns: [Int: WeekColumn]
    let today: Day
    let texts: StripTexts

    /// The number of the present week.
    var present: Int { Weeks.number(of: today) }

    /// Creates the picture.
    ///
    /// - Parameters:
    ///   - columns: The weeks by their numbers. A week that is missing has not been read yet.
    ///   - today: The day of today.
    ///   - formats: How the device writes the dates below the strip.
    public init(_ columns: [Int: WeekColumn], today: Day, formats: Formats) {
        self.columns = columns
        self.today = today
        texts = StripTexts(formats)
        mostHours = columns.values.flatMap { [$0.hours, $0.target ?? 0] }
            .reduce(Design.Strip.leastHours, max)
    }

    /// Returns everything that is drawn beside the glass at the moment of a scale, what lies behind
    /// first.
    ///
    /// The last mark is the sheet below the glass, which covers the strip.
    public func marks(on scale: StripScale) -> [Mark] {
        let picture = FramePicture(scale: scale)
        let marks =
            [hairline(at: scale.frame.top, on: scale)]
            + weeks(scale.visible, on: scale, isOnGlass: false)
            + [TickPicture(scale: scale).now(present)]
            + labels(of: scale.visible, on: scale, isOnGlass: false)
            + picture.fades + [
                picture.frame, RunnerShape(on: scale).sheet,
            ]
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
            months: MonthLabels(scale: scale).labels(),
            cursor: cursor.marks.filter(\.isSeen).map { $0.sharp(on: scale.pixels) },
        )
    }
}
