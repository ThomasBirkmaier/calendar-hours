extension NotePlace {
    /// Creates the place of the note of the week under the cursor, or nil when it is not seen.
    ///
    /// At rest there is no next week.
    init?(
        _ note: WeekPage.Note,
        _ last: WeekAtRest?,
        _ next: WeekAtRest?,
        _ change: WeekChange,
        in space: WeekSpace,
        _ ruler: Ruler,
    ) {
        let isNext = change.part > 1.0.half
        let week = isNext ? next : last
        let seen = isNext ? change.next : change.last
        switch note {
        case .daysOff(let lines):
            let opacity = seen * space.reasons
            guard opacity > 0, let week else { return nil }
            // While the days on site open, they go away without finding other places on the way.
            let columns = Columns(width: space.room.size.width, open: 0)
            let room = columns.left...columns.hours
            self.init(ReasonLine(lines, below: week.dots, in: room, ruler), opacity, space)
        case .empty:
            // Two weeks without a day have the same note.
            let stays = last?.isEmpty == true && next?.isEmpty == true
            self.init((stays ? 1 : seen) * space.below, until: space.columns.hours, space)
        case .cause:
            // It counts for all weeks, and nobody knows any days on site beside it. In the opened
            // week the scale of the hours comes to its place.
            self.init(space.rest, until: space.columns.right, space)
        }
    }

    /// Creates the places of the reasons for days off, which belong to the line and go with it.
    private init(_ reasons: ReasonLine, _ opacity: Double, _ space: WeekSpace) {
        line = reasons.index
        let foot = space.heights.line + Design.DayLine.noteFoot * space.text
        texts = reasons.texts.map { left, width in
            Self.text(at: Spot(left: left, top: foot), width: width, opacity, space)
        }
    }

    /// Creates the place of a note that stands alone and goes up with the figure as the week opens.
    private init?(_ opacity: Double, until end: Double, _ space: WeekSpace) {
        guard opacity > 0 else { return nil }
        let foot = space.heights.line + Design.DayLine.noteFoot * space.text
        let open = space.open.figure + Design.DayScale.foot * space.text
        let start = space.columns.left
        line = 0
        texts = [
            Self.text(
                at: Spot(left: start, top: foot.mixed(with: open, space.opening)),
                width: end - start,
                opacity,
                space,
            )
        ]
    }

    private static func text(
        at spot: Spot,
        width: Double,
        _ opacity: Double,
        _ space: WeekSpace,
    ) -> Text {
        let place = TextAnchor(
            spot: spot,
            side: .leading,
            style: Design.Text.note.grown(by: space.text),
            tone: .soft,
            opacity: opacity,
        )
        return Text(place: place, width: width)
    }
}
