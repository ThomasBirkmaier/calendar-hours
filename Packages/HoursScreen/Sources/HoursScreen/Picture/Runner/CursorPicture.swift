/// Draws the cursor: a head at the upper edge of the strip and a hairline from there down to a ring
/// on the target of the week.
struct CursorPicture {
    let target: TargetPicture
    /// The number of the present week.
    let present: Int

    private var scale: StripScale { target.scale }
    /// Red means now and nothing else, so it comes and goes at once.
    private var tone: Tone { scale.pose.nearestWeek == present ? .now : .ink }
    private var top: Double { scale.frame.top }

    /// Where the ring stands and how much the week has a target, from 0 to 1.
    ///
    /// Between two weeks the ring goes from the target of one to that of the other.
    private var goal: (level: Double, part: Double) {
        let week = scale.pose.week.rounded(.down)
        let part = (scale.pose.week - week).part(of: Design.Cursor.steps).eased
        let (last, next) = (target.level(of: Int(week)), target.level(of: Int(week) + 1))
        let level = last ?? next ?? scale.base
        let has = (last == nil ? 0 : 1.0).mixed(with: next == nil ? 0 : 1, part)
        return (level.mixed(with: next ?? level, part), has)
    }
    /// How much of the ring is seen, from 0 to 1.
    private var ring: Double { goal.part * target.opacity }

    /// Where the hairline ends, which is the middle of the ring when there is one.
    private var end: Double {
        let (level, part) = goal
        return (top + Design.Cursor.end)
            .mixed(with: level, part)
            .mixed(with: top + Design.Cursor.endOfDays, scale.share)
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
            Spot(left: scale.cursor - width.half, top: top),
            Spot(left: scale.cursor + width.half, top: top),
            Spot(left: scale.cursor, top: top + height),
        ]
        return Mark.Outline(points: corners, isClosed: true, width: nil)
    }

    private func line(from top: Double, to end: Double, width: Double, _ tone: Tone) -> Mark {
        let line = Mark.Line(
            start: Spot(left: scale.cursor, top: top),
            end: Spot(left: scale.cursor, top: end),
            width: width,
        )
        return Mark(form: .line(line), tone: tone, opacity: 1)
    }

    private func dot(radius: Double, outline: Double?, _ tone: Tone) -> Mark {
        let middle = Spot(left: scale.cursor, top: goal.level)
        let dot = Mark.Dot(middle: middle, radius: radius, outline: outline)
        return Mark(form: .dot(dot), tone: tone, opacity: ring)
    }
}
