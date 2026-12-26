extension DayPicture {
    /// The dot of a day off, which goes from behind the hours to a place beside the events.
    var dotOfDayOff: [Mark] {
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
    var notes: [Mark] {
        guard side > 0 else { return [] }
        let style = Design.Text.note.grown(by: space.text)
        return day.notes.flatMap { note in
            let text = note.value.text
            let goal = note.value.left
            let way = way(ofNoteAt: goal)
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

    /// Returns how far the dot of a note is still away from its place in the row, which of two dots
    /// is the one right before the note.
    private func way(ofNoteAt left: Double) -> Double {
        dots.min { abs($0.value.row - left) < abs($1.value.row - left) }
            .map { ($0.value.line - $0.value.row) * (1 - side) } ?? 0
    }
}
