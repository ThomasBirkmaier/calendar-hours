/// Draws the scale of the hours above the opened week, and its lines behind the days.
struct HoursPicture {
    let week: WeekMix
    let space: WeekSpace
    /// How each hour of the day is written.
    let clock: [String]
    /// The upper edge of the first day and the lower one of the last.
    let days: ClosedRange<Double>

    /// How much of the scale is seen, from 0 to 1.
    private var seen: Double {
        space.opening.part(of: Design.WeekChange.scaleComes) * week.events
    }

    /// A short line at each hour.
    private var ticks: [Mark] {
        clock.indices.map { hour in
            line(at: hour, to: days.lowerBound + Design.DayScale.tick, .edge)
        }
    }

    /// Returns the marks, or none without an event.
    func marks() -> [Mark] {
        guard seen > 0 else { return [] }
        let come = space.opening.part(of: Design.WeekChange.timesCome)
        return ticks
            + week.times.map { hour in
                line(at: hour.value, to: days.upperBound, .line)
                    .faded(to: hour.part * Design.DayScale.line)
            }
            + week.times.map { hour in label(hour.value).faded(to: hour.part * come) }
    }

    /// Returns how much is seen of an hour, which comes in and goes out at the ends of the scale.
    private func nearness(of hour: Int) -> Double {
        let way = min(
            Double(hour) - week.scale.hours.lowerBound,
            week.scale.hours.upperBound - Double(hour),
        )
        return (way * week.scale.hour).part(of: Design.DayScale.edge)
    }

    private func line(at hour: Int, to end: Double, _ tone: Tone) -> Mark {
        let place = week.scale.place(of: Double(hour))
        let line = Mark.Line(
            start: Spot(left: place, top: days.lowerBound),
            end: Spot(left: place, top: end),
            width: Design.Line.hair,
        )
        return Mark(form: .line(line), tone: tone, opacity: seen * nearness(of: hour))
    }

    private func label(_ hour: Int) -> Mark {
        let style = Design.Text.time.grown(by: space.text)
        let foot = space.open.figure + Design.DayScale.foot * space.text
        let height = style.size * Design.Text.line
        let room = Design.DayScale.room * space.text
        let label = Label(
            texts: [clock[hour]],
            style,
            room: Box(
                left: week.scale.place(of: Double(hour)) - room,
                top: foot - style.size * Design.Text.foot - height.half,
                width: room + room,
                height: height,
            ),
            .center,
        )
        return Mark(form: .label(label), tone: .soft, opacity: seen * nearness(of: hour))
    }
}
