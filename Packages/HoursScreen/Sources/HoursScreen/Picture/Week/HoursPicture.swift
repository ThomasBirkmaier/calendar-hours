import HoursCore

/// Draws the scale of the hours above the opened week with the name of the calendar beside it, and
/// its lines behind the days.
struct HoursPicture {
    /// The event that is read, and where the lines to it end: at its upper edge.
    typealias Read = (event: ReadEvent, top: Double)

    let frame: RowFrame
    /// The name of the calendar whose events the days show, or nil for the work.
    let calendar: MeasuredText?
    let scale: TimeScale
    let space: WeekSpace
    /// The upper edge of the first day and the lower one of the last.
    let days: ClosedRange<Double>
    /// The event that is read, or nil.
    let read: Read?

    /// The foot of the times.
    var foot: Double { days.lowerBound - Design.DayScale.foot * space.text }
    /// How much of the scale is seen, from 0 to 1.
    private var seen: Double {
        space.opening.part(of: Design.WeekChange.scaleComes) * frame.seen * space.hours
    }

    /// A short line at each hour.
    private var ticks: [Mark] {
        stride(from: 0, to: DayClock.midnight, by: 1)
            .map { hour in
                line(at: hour, to: days.lowerBound + Design.DayScale.tick, .edge)
            }
    }

    /// The name of the calendar at the left of the times.
    private var name: Mark? {
        calendar.map { name in
            let style = Design.StandingDay.calendar
            let label = label(name, style, at: space.columns.left, .leading)
            return Mark(
                form: .label(label),
                tone: .ink,
                opacity: seen * space.source.seen * roomForCalendar,
            )
        }
    }

    /// Returns the marks, or none without an event.
    func marks() -> [Mark] {
        guard seen > 0 else { return [] }
        let come = space.opening.part(of: Design.WeekChange.timesCome)
        return ticks
            + frame.times.map { hour in
                line(at: hour.value.hour, to: days.upperBound, .line)
                    .faded(to: hour.part * Design.DayScale.line)
            }
            + frame.times.map { hour in
                label(hour.value).faded(to: hour.part * come * room(for: hour.value.hour))
            }
            + [name].compactMap(\.self) + reading
    }

    /// Returns how much is seen of an hour, which comes in and goes out at the ends of the scale.
    private func nearness(of hour: Double) -> Double {
        let way = min(
            hour - scale.hours.lowerBound,
            scale.hours.upperBound - hour,
        )
        return (way * scale.hour).part(of: Design.DayScale.edge)
    }

    private func line(at hour: Double, to end: Double, _ tone: Tone) -> Mark {
        let place = scale.place(of: hour)
        let line = Mark.Line(
            start: Spot(left: place, top: days.lowerBound),
            end: Spot(left: place, top: end),
            width: Design.Line.hair,
        )
        return Mark(form: .line(line), tone: tone, opacity: seen * nearness(of: hour))
    }

    private func label(_ time: WrittenHour) -> Mark {
        let label = label(time.text, Design.Text.time, at: scale.place(of: time.hour), .center)
        return Mark(form: .label(label), tone: .soft, opacity: seen * nearness(of: time.hour))
    }

    /// Returns a text on the foot of the times, which begins at a place or has its middle there.
    func label(
        _ text: MeasuredText,
        _ style: TextStyle,
        at place: Double,
        _ side: Label.Side,
    ) -> Label {
        let grown = style.grown(by: space.text)
        // None has a part of the room of the next one, and each a little more than it needs.
        let width = text.width + Design.DayScale.air
        return Label(
            texts: [text.text],
            grown,
            room: Box(
                left: side == .center ? place - width.half : place,
                top: foot - grown.foot - grown.line.half,
                width: width,
                height: grown.line,
            ),
            side,
        )
    }
}
