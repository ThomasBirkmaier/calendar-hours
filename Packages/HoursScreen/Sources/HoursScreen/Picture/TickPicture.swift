import HoursCore

/// Draws the scale that hangs from the line of the columns: a fine line where each week, each day
/// and each month begins.
struct TickPicture {
    private let scale: StripScale
    /// The weeks of the month that is read, on whose sides its frame stands.
    private let framed: Stretch

    /// Creates the picture at the moment of a scale.
    init(scale: StripScale) {
        self.scale = scale
        framed = Framed(scale.pose).month
    }

    /// Returns the marks for some weeks.
    func marks(of weeks: ClosedRange<Int>) -> [Mark] {
        weeks.flatMap { [week($0)] + days($0) + month($0) }
    }

    /// Returns the mark of the present week while another one is read and hours stand where the
    /// dates would, but not in a year.
    ///
    /// It has the colour of now, so it is there or not and never pale. It takes over at once from
    /// the cursor that leaves the week, and from the red date of the week.
    func now(_ present: Int) -> Mark {
        let isAway = scale.pose.nearestWeek != present && scale.visible.contains(present)
        let hasDate = WeekFeet(on: scale).hasDate(present)
        let isMarked = isAway && !hasDate && scale.pose.unit != .year
        return line(
            at: scale.middle(of: present),
            Design.Tick.week,
            width: Design.Line.now,
            tone: .now,
        )
        .faded(to: isMarked ? 1 : 0)
    }

    /// Returns the line at the left edge of a week.
    private func week(_ number: Int) -> Mark {
        line(at: start(of: number), Design.Tick.week)
            .faded(to: scale.width.part(of: Design.Tick.weekComes) * scale.visibility(of: number))
    }

    /// Returns the lines at the left edge of all days of a week but the first, or none when the
    /// week is too narrow for them.
    private func days(_ week: Int) -> [Mark] {
        let part = scale.width.part(of: Design.Tick.dayComes)
        guard part > 0 else { return [] }
        let count = Weekday.allCases.count
        return (1..<count)
            .map { day in
                let place = start(of: week) + scale.width * Double(day) / Double(count)
                return line(at: place, Design.Tick.day)
                    .faded(to: part * scale.visibility(of: week))
            }
    }

    /// Returns the longer line at the left edge of a week with which a month begins, or none for
    /// another week.
    ///
    /// Where a side of the frame around the month that is read stands, it takes the place of the
    /// line. The frame has all weeks that touch the month. So the line of this month or of the next
    /// one can stand inside of it.
    private func month(_ week: Int) -> [Mark] {
        let thursday = Weeks.thursday(of: week)
        guard Weeks.first(in: Period(.month, containing: thursday)) == week else { return [] }
        let place = Double(week)
        let away = min(abs(place - framed.first), abs(place - framed.last - 1))
        // In a wide window the long lines part the months of a year, whose frame has none of them.
        let stays = thursday.month.numberInYear == 1 ? 0 : scale.space.wide
        let pose = scale.pose
        let taken = max(1 - away, 0) * pose.framesMonth.mixed(with: pose.oneMonth, stays)
        return [
            line(at: start(of: week), Design.Tick.month)
                .faded(to: 1 - scale.year.part(of: Design.Tick.monthGoes) * (1 - stays))
                .faded(to: 1 - taken.part(of: Design.Tick.monthFramed))
                .faded(to: scale.visibility(of: week))
        ]
    }

    /// Returns the left edge of a week.
    private func start(of week: Int) -> Double { scale.middle(of: week) - scale.width.half }

    /// Returns a line of a length that hangs from the line of the columns.
    private func line(
        at place: Double,
        _ length: Double,
        width: Double = Design.Line.hair,
        tone: Tone = .edge,
    ) -> Mark {
        let line = Mark.Line(
            start: Spot(left: place, top: scale.base),
            end: Spot(left: place, top: scale.base + length),
            width: width,
        )
        return Mark(form: .line(line), tone: tone, opacity: 1)
    }
}
