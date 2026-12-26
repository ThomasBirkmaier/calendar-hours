extension DayPicture {
    /// How much is seen of the names of the events while the day goes into its row.
    private var namesSeen: Double { side.part(of: Design.Spread.titleComes) }

    /// The names in the events.
    var titles: [Mark] {
        names { event, place, name in
            guard name.value.place == .inside else { return [] }
            let text = WeekChange.Seen(value: name.value.text, part: name.part * event.seen)
            return [self.text(text, Design.Text.title, in: place, Design.DayTime.titleSides)]
        }
    }

    /// The names beside the events, each on a ground on which no line of the hours is seen.
    var namesBeside: [Mark] {
        names { event, place, name in
            guard name.value.place != .inside else { return [] }
            let seen = name.part * event.seen * room(for: name.value, of: event, beside: place)
            return marks(of: name.value, beside: place).map { $0.faded(to: seen) }
        }
    }

    /// Returns the marks of all names.
    private func names(
        _ marks: (DayMix.Event, ClosedRange<Double>, WeekChange.Seen<EventName>) -> [Mark]
    ) -> [Mark] {
        guard namesSeen > 0 else { return [] }
        return zip(day.events, blocks)
            .flatMap { event, place in event.names.flatMap { marks(event, place, $0) } }
            .map { $0.faded(to: namesSeen) }
    }

    /// Returns the marks of a name beside a block.
    private func marks(of name: EventName, beside block: ClosedRange<Double>) -> [Mark] {
        typealias Standing = Design.StandingDay
        let isLeft = name.place == .left
        let air = Standing.nameAir
        let left = isLeft ? block.lowerBound - air - name.text.width : block.upperBound + air
        let height = Standing.nameHeight
        // The painter may find the text a little wider than it was measured.
        let room = Box(
            left: left,
            top: level - height.half,
            width: name.text.width,
            height: height,
        )
        .grown(by: Standing.nameGround, atEnds: 0)
        let corners = Corners(upper: 0, lower: 0)
        let ground = Mark.Block(box: room, corners: corners, outline: nil)
        let label = Label(texts: [name.text.text], Standing.name, room: room, .center)
        return [
            Mark(form: .block(ground), tone: .open, opacity: 1),
            Mark(form: .label(label), tone: .soft, opacity: 1),
        ]
    }

    /// Returns how much is seen of a name beside a block, from 0 where something reaches it to 1
    /// where it stands clear, as it does at rest.
    ///
    /// Of two weeks or arrangements, one can leave less room than the other. What only one of them
    /// has counts as far as it is there.
    private func room(
        for name: EventName,
        of event: DayMix.Event,
        beside block: ClosedRange<Double>,
    ) -> Double {
        let isLeft = name.place == .left
        let clear = { (edge: Double) in
            let air = isLeft ? block.lowerBound - edge : edge - block.upperBound
            return (air - name.beside).part(of: 0...Design.StandingDay.nameAir)
        }
        let events = zip(day.events, blocks).map { ($0.times, $1, $0.presence) }
        let commutes = day.commutes.map { ($0.value, scale.places(of: $0.value), $0.part) }
        let end = isLeft ? scale.places.lowerBound : scale.places.upperBound
        return (events + commutes)
            .reduce(clear(end)) { seen, other in
                // On the way out of the line, a block can lie on another side of a commute than in
                // its row.
                let (times, place, part) = other
                let isEarlier = times.middle < event.times.middle
                let isOther = times != event.times && isEarlier == isLeft
                let edge = isLeft ? place.upperBound : place.lowerBound
                return isOther ? min(seen, 1.0.mixed(with: clear(edge), part)) : seen
            }
    }
}
