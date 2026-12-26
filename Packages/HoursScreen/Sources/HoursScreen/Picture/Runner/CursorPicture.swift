/// Draws the cursor: a head at the upper edge of the strip and a hairline from there down to a ring
/// on the target of the week, or to the block of a calendar.
struct CursorPicture {
    let target: TargetPicture
    let calendar: CalendarPicture
    /// The number of the present week.
    let present: Int

    private var scale: StripScale { target.scale }
    /// Red means now and nothing else, so it comes and goes at once.
    private var tone: Tone { scale.pose.nearestWeek == present ? .now : .ink }
    private var top: Double { scale.frame.top }
    /// The middle of its hairline, its head and its ring.
    private var middle: Double {
        scale.pixels.middle(near: scale.cursor, width: Design.Line.plain)
    }

    /// The week from which the cursor goes to the next one, or the one that it stands on.
    private var last: Int { Int(scale.pose.week.rounded(.down)) }
    /// How far what the cursor points to has come to that of the next week, from 0 to 1.
    private var step: Double {
        (scale.pose.week - Double(last)).part(of: Design.Cursor.steps).eased
    }
    /// Where the ring stands and how much the week has a target, from 0 to 1.
    ///
    /// Between two weeks the ring goes from the target of one to that of the other.
    private var goal: (level: Double, part: Double) {
        let (first, second) = (target.level(of: last), target.level(of: last + 1))
        let start = first ?? second ?? scale.base
        let has = target.part(of: last).mixed(with: target.part(of: last + 1), step)
        let level = start.mixed(with: second ?? start, step)
        let lift = target.lift(of: last).mixed(with: target.lift(of: last + 1), step)
        return (target.middle(at: level) - lift, has)
    }
    /// How much of the ring is seen, from 0 to 1.
    private var ring: Double { goal.part * target.opacity * (1 - scale.pose.calendar) }

    /// Where the hairline ends, which is the middle of the ring when there is one.
    private var end: Double {
        let (level, part) = goal
        return (top + Design.Cursor.end)
            .mixed(with: level, part)
            .mixed(with: endOverCalendar, scale.pose.calendar)
            .mixed(with: top + Design.Cursor.endOfDays, scale.share)
    }
    /// Where the hairline ends above the block of a calendar.
    ///
    /// It goes from one height to the next while it stands between two blocks. As the calendar
    /// comes it goes straight there, while the block still grows.
    private var endOverCalendar: Double {
        let height = calendar.height(of: last).mixed(with: calendar.height(of: last + 1), step)
        return scale.base - height - Design.Calendar.clear
    }

    /// What stays open around the cursor in the drawing of the weeks in the glass, so that no line
    /// and no block runs into it.
    var gaps: [Mark] {
        [
            line(from: top, to: end, width: Design.Cursor.air, .open).faded(to: 1 - scale.share),
            dot(radius: Design.Cursor.ringAir, outline: nil, .open),
        ]
    }

    /// The marks of the cursor, what lies behind first.
    var marks: [Mark] {
        typealias Cursor = Design.Cursor
        let base = scale.base
        // In a year no date stands below the cursor. The end that shows the week there does not
        // reach into a ring that stands on the line of the columns.
        let clear = (base - goal.level).part(of: Cursor.clear)
        return [
            line(from: base, to: base + Cursor.tick, width: Design.Line.plain, tone)
                .faded(to: scale.year * (1 - ring * (1 - clear))),
            line(from: top, to: end - Cursor.ring * ring, width: Design.Line.plain, tone),
            dot(radius: Cursor.ring, outline: Design.Line.target, tone),
            Mark(form: .outline(head), tone: tone, opacity: 1),
        ]
    }

    /// The triangle that points down from the upper edge of the strip.
    private var head: Mark.Outline {
        let (width, height) = Design.Cursor.head
        let corners = [
            Spot(left: middle - width.half, top: top),
            Spot(left: middle + width.half, top: top),
            Spot(left: middle, top: top + height),
        ]
        return Mark.Outline(points: corners, width: nil)
    }

    private func line(from top: Double, to end: Double, width: Double, _ tone: Tone) -> Mark {
        let line = Mark.Line(
            start: Spot(left: middle, top: top),
            end: Spot(left: middle, top: end),
            width: width,
        )
        return Mark(form: .line(line), tone: tone, opacity: 1)
    }

    private func dot(radius: Double, outline: Double?, _ tone: Tone) -> Mark {
        let spot = Spot(left: middle, top: goal.level)
        let dot = Mark.Dot(middle: spot, radius: radius, outline: outline)
        return Mark(form: .dot(dot), tone: tone, opacity: ring)
    }
}
