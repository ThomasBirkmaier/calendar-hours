import HoursCore

/// Draws the scale of the hours above the opened week, and its lines behind the days.
struct HoursPicture {
    let week: WeekMix
    let space: WeekSpace
    /// The upper edge of the first day and the lower one of the last.
    let days: ClosedRange<Double>

    /// How much of the scale is seen, from 0 to 1.
    private var seen: Double {
        space.opening.part(of: Design.WeekChange.scaleComes) * week.events
    }

    /// A short line at each hour.
    private var ticks: [Mark] {
        stride(from: 0, to: DayClock.midnight, by: 1)
            .map { hour in
                line(at: hour, to: days.lowerBound + Design.DayScale.tick, .edge)
            }
    }

    /// Returns the marks, or none without an event.
    func marks() -> [Mark] {
        guard seen > 0 else { return [] }
        let come = space.opening.part(of: Design.WeekChange.timesCome)
        return ticks
            + week.times.map { hour in
                line(at: hour.value.hour, to: days.upperBound, .line)
                    .faded(to: hour.part * Design.DayScale.line)
            }
            + week.times.map { hour in label(hour.value).faded(to: hour.part * come) }
    }

    /// Returns how much is seen of an hour, which comes in and goes out at the ends of the scale.
    private func nearness(of hour: Double) -> Double {
        let way = min(
            hour - week.scale.hours.lowerBound,
            week.scale.hours.upperBound - hour,
        )
        return (way * week.scale.hour).part(of: Design.DayScale.edge)
    }

    private func line(at hour: Double, to end: Double, _ tone: Tone) -> Mark {
        let place = week.scale.place(of: hour)
        let line = Mark.Line(
            start: Spot(left: place, top: days.lowerBound),
            end: Spot(left: place, top: end),
            width: Design.Line.hair,
        )
        return Mark(form: .line(line), tone: tone, opacity: seen * nearness(of: hour))
    }

    private func label(_ time: WrittenHour) -> Mark {
        let style = Design.Text.time.grown(by: space.text)
        let foot = space.open.figure + Design.DayScale.foot * space.text
        let height = style.size * Design.Text.line
        // No time has a part of the room of the next one, and each a little more than it needs.
        let width = time.text.width + Design.DayScale.air
        let label = Label(
            texts: [time.text.text],
            style,
            room: Box(
                left: week.scale.place(of: time.hour) - width.half,
                top: foot - style.size * Design.Text.foot - height.half,
                width: width,
                height: height,
            ),
            .center,
        )
        return Mark(form: .label(label), tone: .soft, opacity: seen * nearness(of: time.hour))
    }
}
