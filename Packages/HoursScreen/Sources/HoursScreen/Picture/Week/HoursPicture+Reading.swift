extension HoursPicture {
    /// The times and the name of the event that is read, and two lines down to it.
    ///
    /// The lines lie behind all blocks, so they pass the days above it without cutting anything.
    var reading: [Mark] {
        guard let read else { return [] }
        let foot = foot + Design.Reading.head * space.text
        let place = scale.places(of: read.event.times)
        let lines = [place.lowerBound, place.upperBound]
            .map { left in
                let line = Mark.Line(
                    start: Spot(left: left, top: foot),
                    end: Spot(left: left, top: read.top),
                    width: Design.Line.hair,
                )
                return Mark(form: .line(line), tone: .soft, opacity: 1)
            }
        let texts = read.event.texts(on: scale, until: space.columns.right)
            .map { text in
                let label = label(text.text, text.style, at: text.left, .leading)
                return Mark(form: .label(label), tone: .ink, opacity: 1)
            }
        return (lines + texts).map { $0.faded(to: read.event.seen) }
    }

    /// How much is seen of the name of the calendar beside it.
    var roomForCalendar: Double { room(where: \.coversCalendar) }

    /// Returns how much is seen of an hour above the scale beside an event that is read.
    func room(for hour: Double) -> Double { room { $0.covered.contains(hour) } }

    /// Returns how much is seen of something that makes room for the event that is read where this
    /// covers it.
    private func room(where covers: (ReadEvent) -> Bool) -> Double {
        guard let event = read?.event, covers(event) else { return 1 }
        return 1 - event.seen
    }
}
