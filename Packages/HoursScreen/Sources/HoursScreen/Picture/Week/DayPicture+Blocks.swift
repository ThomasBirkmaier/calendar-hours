extension DayPicture {
    /// The blocks of its events, or the one of the whole day.
    var events: [Mark] { blocks.indices.flatMap(marks(of:)) }

    /// The letter of the day in its block, which is gone before the block falls apart or goes.
    var letters: [Mark] {
        let more = day.events.reduce(0) { $0 + $1.presence } - 1
        let breaks = day.events.isEmpty ? 1 : more.clamped(to: 0...1)
        let goes = side.part(of: Design.Spread.letterGoes).mixed(with: loose, breaks)
        let seen = (1 - goes) * (1 - space.share.part(of: Design.WeekChange.lineGoesForDays))
        guard seen > 0, !blocks.isEmpty else { return [] }
        return day.letters.map { letter in
            text(letter, Design.Text.letter, in: span, Design.DayLine.letterSides)
                .faded(to: seen)
        }
    }

    /// From the first block to the last one, of which one that comes or goes has only a part of
    /// its say.
    private var span: ClosedRange<Double> {
        guard side > 0 else { return whole }
        let blocks = zip(blocks, day.events).map { (place: $0, part: presence(of: $1)) }
        let sum = blocks.reduce(0) { $0 + $1.part }
        let middle = blocks.reduce(0) { $0 + $1.place.middle * $1.part } / sum
        let left = blocks.reduce(0) { max($0, (middle - $1.place.lowerBound) * $1.part) }
        let right = blocks.reduce(0) { max($0, ($1.place.upperBound - middle) * $1.part) }
        return (middle - left)...(middle + right)
    }

    /// The names in the events.
    var titles: [Mark] {
        let seen = side.part(of: Design.Spread.titleComes)
        guard seen > 0 else { return [] }
        return zip(day.events, blocks)
            .flatMap { event, place in
                event.names.map { name in
                    text(name, Design.Text.title, in: place, Design.DayTime.titleSides)
                        .faded(to: seen * event.seen)
                }
            }
    }

    private func marks(of index: Int) -> [Mark] {
        let radius = Design.DayLine.radius
            .mixed(with: Design.DayLine.radiusOfDays, space.share)
            .mixed(with: Design.DayTime.radius, side)
        let height = space.block(to: block)
        let box = Box(
            left: blocks[index].lowerBound,
            top: level - height.half,
            width: blocks[index].length,
            height: height,
        )
        let picture = BlockPicture(
            box: space.room.pixels.box(box),
            left: end(of: index, to: blocks.indices.prefix(index).reversed(), isLeft: true),
            right: end(of: index, to: blocks.indices.suffix(from: index + 1), isLeft: false),
            radius: radius,
            outline: space.room.pixels
                .width(Design.Line.plain.mixed(with: Design.Line.fine, space.share)),
        )
        // Even the smallest block has the width of a pixel, so it does not go by its width alone.
        let isWide = whole.length.part(of: 0...Design.DayLine.least)
        let isThere = day.presence.part(of: Design.WeekChange.comes) * max(isWide, side)
        return picture.marks(filled: day.filled, seen: seen(of: index) * isThere)
    }

    /// Returns how much is seen of a block, whatever its width tells.
    private func seen(of index: Int) -> Double {
        // A day without an event has nothing in its row, so it goes as it leaves the line.
        guard !day.events.isEmpty else { return 1 - loose }
        let event = day.events[index]
        return side > 0 ? presence(of: event).mixed(with: event.seen, side) : 1
    }

    /// Returns how much an event counts, which only one of two weeks may have.
    ///
    /// In the line it has the width for its part, and that is all. In its row it soon has a width
    /// of its own, so it must be gone when its part is.
    private func presence(of event: DayMix.Event) -> Double {
        let absence = (1 - event.presence) * side / Design.Spread.eventComes
        return event.presence / (event.presence + absence)
    }

    /// Returns how a block ends towards the others on one side.
    ///
    /// One that is about to go or has just come has little to say: the outline stays closed as far
    /// as nothing is seen beside it. The nearest of the others is the first one.
    private func end(
        of index: Int,
        to others: some Sequence<Int>,
        isLeft: Bool,
    ) -> BlockPicture.End {
        var end = BlockPicture.End.free
        for other in others {
            let gap =
                isLeft
                ? blocks[index].lowerBound - blocks[other].upperBound
                : blocks[other].lowerBound - blocks[index].upperBound
            // All others are still further away.
            guard gap < Design.DayTime.rounds.upperBound else { break }
            let event = day.events[other]
            let touches = event.presence.part(of: Design.WeekChange.touches)
                .mixed(with: event.seen, side)
            let seen = presence(of: event).mixed(with: event.seen, side)
            end = BlockPicture.End(
                round: min(end.round, max(gap.part(of: Design.DayTime.rounds), 1 - touches)),
                wall: min(end.wall, max(gap.part(of: Design.DayTime.closes), 1 - seen)),
            )
        }
        return end
    }

    /// Returns a text in the middle of a block, which is only seen while it has room there and
    /// the block is black or white and not in between.
    private func text(
        _ text: WeekChange.Seen<MeasuredText>,
        _ style: TextStyle,
        in place: ClosedRange<Double>,
        _ sides: ClosedRange<Double>,
    ) -> Mark {
        let side = (place.length - text.value.width).half
        let grown = style.grown(by: space.text)
        let label = Label(
            texts: [text.value.text],
            grown,
            room: Box(
                left: place.lowerBound,
                top: level - grown.line.half,
                width: place.length,
                height: grown.line,
            ),
            .center,
        )
        let contrast = abs(day.filled + day.filled - 1).part(of: Design.WeekChange.text)
        return Mark(
            form: .label(label),
            tone: day.filled > 1.0.half ? .siteText : .ink,
            opacity: text.part * side.part(of: sides) * contrast,
        )
    }
}
