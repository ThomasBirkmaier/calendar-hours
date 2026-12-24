import HoursCore

/// Draws the scale that hangs from the line of the columns: a fine line where each week, each day
/// and each month begins.
struct TickPicture {
    let scale: StripScale

    /// Returns the marks for some weeks.
    func marks(of weeks: ClosedRange<Int>) -> [Mark] {
        weeks.flatMap { [week($0)] + days($0) + month($0) }
    }

    /// Returns the mark of the present week while another one is read and a month is on show, whose
    /// hours stand where the dates would.
    ///
    /// It has the colour of now, so it is there or not and never pale. It takes over at once from
    /// the cursor that leaves the week, and from the red date of the week.
    func now(_ present: Int) -> Mark {
        line(
            at: scale.middle(of: present),
            Design.Tick.week,
            width: Design.Line.now,
            tone: .now,
        )
        .faded(to: scale.pose.nearestWeek != present && scale.pose.unit == .month ? 1 : 0)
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
    /// Beside the month that is read, its frame takes the place of these lines.
    private func month(_ week: Int) -> [Mark] {
        let month = Weeks.thursday(of: week).month
        guard Weeks.first(of: month) == week else { return [] }
        let away = Double(Months.number(of: month)) - scale.pose.month
        // The line after a month is that of the next one.
        let beside = 1 - min(abs(away), abs(away - 1))
        let framed = max(beside, 0) * (1 - scale.pose.oneWeek)
        return [
            line(at: start(of: week), Design.Tick.month)
                .faded(to: 1 - scale.year.part(of: Design.Tick.monthGoes))
                .faded(to: 1 - framed.part(of: Design.Tick.monthFramed))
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
