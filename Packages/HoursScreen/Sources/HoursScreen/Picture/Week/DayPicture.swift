/// Draws one day of the week above the strip: whole in the line, and with its events on the way
/// into its row and there.
struct DayPicture {
    let day: DayMix
    let space: WeekSpace
    let scale: TimeScale
    /// The height of its middle.
    let level: Double
    /// How far it has gone from the line to its times of day, from 0 to 1.
    let side: Double
    /// The heights of its row and of a block there.
    let row: Double
    let block: Double
    /// The block that it is in the line, or an empty place when it has no hours.
    let whole: ClosedRange<Double>
    /// Where its events stand now, or the whole day as long as it is in the line.
    let blocks: [ClosedRange<Double>]

    /// The marks that lie behind the blocks of all days, some of which they pass on their way.
    var ground: [Mark] { commutes + dots + notes }
    /// The blocks and their texts.
    var front: [Mark] { events + letters + titles }

    /// Creates the picture of a day whose hours have a space in the line of the week.
    init(
        _ day: DayMix,
        in line: ClosedRange<Double>,
        _ position: WeekOpening.Position,
        row: Double,
        block: Double,
        _ scale: TimeScale,
        _ space: WeekSpace,
    ) {
        self.day = day
        self.space = space
        self.scale = scale
        side = position.sideways
        level = position.level + space.way
        self.row = row
        self.block = block
        let width = max(line.length - Design.DayLine.gap, Design.DayLine.least * day.presence)
        whole = (line.middle - width.half)...(line.middle + width.half)
        guard position.sideways > 0 else {
            blocks = day.events.isEmpty ? [] : [whole]
            return
        }
        // In the line the events stand side by side without their breaks.
        let hour = width / day.events.reduce(0) { $0 + $1.hours }
        var start = whole.lowerBound
        blocks = day.events.map { event in
            let place = start...(start + event.hours * hour)
            start = place.upperBound
            return place.mixed(with: scale.places(of: event.times), position.sideways)
        }
    }
}

extension DayPicture {
    /// The line above its row.
    var hairline: Mark {
        let top = level - row.half
        let line = Mark.Line(
            start: Spot(left: space.columns.left, top: top),
            end: Spot(left: space.columns.right, top: top),
            width: Design.Line.hair,
        )
        return Mark(form: .line(line), tone: .line, opacity: side * day.rowSeen)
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
            return Mark(form: .line(line), tone: .site, opacity: commute.part * seen)
        }
    }

    /// The dot of a day off, which goes from behind the hours to a place beside the events.
    private var dots: [Mark] {
        day.dots.map { dot in
            let middle = Spot(
                left: dot.value.line.mixed(with: dot.value.row, side),
                top: level,
            )
            return Mark(
                form: .dot(Mark.Dot(middle: middle, radius: Design.DayLine.dot, outline: nil)),
                tone: .soft,
                opacity: dot.part * 1.0.mixed(with: dot.value.inRow * day.rowSeen, side),
            )
        }
    }

    /// Why it is off or that it holds nothing, on a ground on which no line of the hours is seen.
    private var notes: [Mark] {
        guard side > 0 else { return [] }
        // The name comes with its dot.
        let way = day.dots.first.map { ($0.value.line - $0.value.row) * (1 - side) } ?? 0
        let size = Design.Text.note.size * space.text
        let height = size * Design.Text.line
        return day.notes.flatMap { note in
            let text = note.value.text
            let box = Box(
                left: note.value.left + way,
                top: level - height.half,
                width: text.width,
                height: height,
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
                Design.Text.note.grown(by: space.text),
                room: box.grown(by: air, atEnds: 0),
                .center,
            )
            return [
                Mark(form: .block(ground), tone: .open, opacity: note.part * side),
                Mark(form: .label(label), tone: .soft, opacity: note.part * side),
            ]
        }
    }
}
