/// Draws one day of the week above the strip: whole in the line, and with its events on the way
/// into its row and there.
struct DayPicture {
    /// The middle of the dot of a day off in the line and in the row.
    typealias Dot = (line: Double, row: Double)

    /// The heights of the row of the day and of a block there, and how much is seen of its lines
    /// and texts.
    struct Row {
        let height: Double
        let block: Double
        let seen: Double
    }

    let day: DayMix
    let space: WeekSpace
    let scale: TimeScale
    /// The height of its middle.
    let level: Double
    /// How far it has come clear of the other days in the line, from 0 to 1.
    let loose: Double
    /// How far it has gone from the line to its times of day, from 0 to 1.
    let side: Double
    let row: Row
    /// The block that it is in the line, or an empty place when it has no hours or none that are
    /// there at the start.
    let whole: ClosedRange<Double>
    /// Where its events stand now, or the whole day as long as it is in the line.
    ///
    /// A day that another reading has left without events is whole until its hours have gone.
    let blocks: [ClosedRange<Double>]
    let dots: [WeekChange.Seen<Dot>]

    /// The marks that lie behind the blocks of all days, some of which they pass on their way.
    var ground: [Mark] {
        (commutes + namesBeside + dotMarks + notes).map { $0.faded(to: space.source.seen) }
    }
    /// The blocks and their texts.
    var front: [Mark] {
        events + (letters + titles).map { $0.faded(to: space.source.seen) }
    }

    /// Creates the picture of a day with a number from Monday on.
    init(
        _ day: DayMix,
        _ number: Int,
        in line: DayLine,
        _ position: WeekOpening.Position,
        _ row: Row,
        _ scale: TimeScale,
        _ space: WeekSpace,
    ) {
        self.day = day
        self.space = space
        self.scale = scale
        side = position.sideways
        loose = position.loose
        level = position.level + space.way
        self.row = row
        dots = day.dots.map { dot in
            // Between two weeks one that goes may have less room than in its own.
            let end = space.columns.hours - Design.DayLine.dot
            let middle = min(line.place(behind: dot.value.behind), end)
            return WeekChange.Seen(value: (middle, dot.value.row), part: dot.part)
        }
        let place = line.days[number]
        let width = max(place.length - Design.DayLine.gap, Design.DayLine.least * day.presence)
        let filled = line.end(filled: space.filling)
        whole = ((place.middle - width.half)...(place.middle + width.half)).prefix(upTo: filled)
        guard position.sideways > 0, !day.events.isEmpty else {
            blocks = day.hours > 0 ? [whole] : []
            return
        }
        // In the line the events stand side by side without their breaks.
        let hour = width / day.events.reduce(0) { $0 + $1.hours }
        var start = whole.lowerBound
        blocks = day.events.map { event in
            let part = start...(start + event.hours * hour)
            start = part.upperBound
            return part.prefix(upTo: filled)
                .mixed(with: scale.places(of: event.times), position.sideways)
        }
    }
}

extension DayPicture {
    /// The line above its row.
    var hairline: Mark {
        let top = level - row.height.half
        let line = Mark.Line(
            start: Spot(left: space.columns.left, top: top),
            end: Spot(left: space.columns.right, top: top),
            width: Design.Line.hair,
        )
        return Mark(form: .line(line), tone: .line, opacity: side * row.seen)
    }

    /// The ways to work and back.
    private var commutes: [Mark] {
        let seen = side.part(of: Design.Spread.commuteComes)
        guard seen > 0 else { return [] }
        return day.commutes.map { commute in
            let place = scale.places(of: commute.value)
            let line = Mark.Line(
                start: Spot(left: place.lowerBound, top: level),
                end: Spot(left: place.upperBound, top: level),
                width: Design.Line.now,
            )
            return Mark(
                form: .line(line),
                tone: .site,
                opacity: commute.part * seen * space.commutes,
            )
        }
    }

    /// The dot of a day off, which goes from behind the hours to a place beside the events.
    private var dotMarks: [Mark] {
        dots.map { dot in
            let middle = Spot(
                left: dot.value.line.mixed(with: dot.value.row, side),
                top: level,
            )
            return Mark(
                form: .dot(Mark.Dot(middle: middle, radius: Design.DayLine.dot, outline: nil)),
                tone: .soft,
                opacity: dot.part * 1.0.mixed(with: row.seen, side),
            )
        }
    }

    /// Why it is off or that it holds nothing, on a ground on which no line of the hours is seen.
    private var notes: [Mark] {
        guard side > 0 else { return [] }
        let way = dots.first.map { ($0.value.line - $0.value.row) * (1 - side) } ?? 0
        let style = Design.Text.note.grown(by: space.text)
        return day.notes.flatMap { note in
            let text = note.value.text
            let goal = note.value.left
            // The name comes with its dot. When the dot comes from beyond the end of the times, the
            // name waits there until the dot has passed it.
            let left = min(goal + way, max(goal, scale.places.upperBound - text.width))
            let passed = Design.DayTime.nameHead - (goal + way - left)
            let seen =
                note.part * side
                * passed.part(of: Design.DayLine.dot...Design.DayTime.nameHead)
            let box = Box(
                left: left,
                top: level - style.line.half,
                width: text.width,
                height: style.line,
            )
            let air = Design.DayTime.nameAir
            let ground = Mark.Block(
                box: box.grown(by: air, atEnds: 0),
                corners: Corners(upper: 0, lower: 0),
                outline: nil,
            )
            // The painter may find the text a little wider than it was measured.
            let label = Label(
                texts: [text.text],
                style,
                room: box.grown(by: air, atEnds: 0),
                .center,
            )
            return [
                Mark(form: .block(ground), tone: .open, opacity: seen),
                Mark(form: .label(label), tone: .soft, opacity: seen),
            ]
        }
    }

    /// Returns where the lines to an event end that is read: at its block, or before the line of a
    /// way to work.
    func top(of event: ReadEvent) -> Double {
        level - (event.isCommute ? Design.Reading.commuteAir : space.block(to: row.block).half)
    }
}
