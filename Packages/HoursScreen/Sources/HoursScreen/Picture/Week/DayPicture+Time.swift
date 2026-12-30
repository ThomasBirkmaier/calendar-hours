extension DayPicture {
    /// The place of each text in the row from left to right, and how far it reaches up and down,
    /// which is less for one that is only partly seen.
    private var texts: [(place: ClosedRange<Double>, half: Double)] {
        // The label of a title has the room of its block, that of another text only its own.
        let widths = day.events.flatMap(\.names)
            .filter { $0.value.place == .inside }
            .map(\.value.text.width)
        let named = zip(titles, widths).map { ($0, Optional($1)) }
        let others = (namesBeside + notes).map { ($0, Double?.none) }
        return (named + others)
            .compactMap { mark, width in
                guard case .label(let label) = mark.form else { return nil }
                let half = (width ?? label.room.width).half
                let middle = label.room.middle
                let seen = mark.opacity * space.source.seen
                return ((middle - half)...(middle + half), label.room.height.half * seen)
            }
    }

    /// Returns the line at a time of the day, from the upper to the lower edge of the row.
    ///
    /// It gets longer and shorter instead of fading, because now has only one colour. It leaves
    /// out the height of a text that it would cross.
    ///
    /// - Parameters:
    ///   - hour: The time, in hours since midnight.
    ///   - part: How much of the line is there, from 0 to 1.
    /// - Returns: The space around the line and the line, or nothing as long as the day is not in
    ///   its row.
    func line(at hour: Double, _ part: Double) -> [Mark] {
        let half = row.height.half * part * side.part(of: Design.Spread.commuteComes)
        guard half > 0 else { return [] }
        let place = scale.place(of: hour)
        let free = min(space(forTextsAt: place), half)
        let pieces = free > 0 ? [-half...(-free), free...half] : [-half...half]
        let air = Design.NowInRow.air
        let looks = [(Design.Line.now + air + air, Tone.open), (Design.Line.now, .now)]
        return looks.flatMap { width, tone in
            pieces.map { piece in
                let line = Mark.Line(
                    start: Spot(left: place, top: level + piece.lowerBound),
                    end: Spot(left: place, top: level + piece.upperBound),
                    width: width,
                )
                return Mark(form: .line(line), tone: tone, opacity: 1)
            }
        }
    }

    /// Returns how far from the middle of the row the line at a place begins, so that each text
    /// there can be read.
    private func space(forTextsAt place: Double) -> Double {
        texts.reduce(0) { most, text in
            let away = max(text.place.lowerBound - place, place - text.place.upperBound)
            let near = 1 - away.part(of: Design.NowInRow.textSides)
            return max(most, text.half * near)
        }
    }
}
