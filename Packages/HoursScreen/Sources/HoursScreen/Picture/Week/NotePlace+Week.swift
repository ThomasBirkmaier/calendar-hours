extension NotePlace {
    /// Creates the place of the note of the week whose line is seen, or nil when nothing is seen
    /// of the note.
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
            guard let week, seen > 0 else { return nil }
            // Which of them have room is decided for the week at rest. Where others have it with
            // days on site than without them, those go before these come.
            let choices = week.dotsAtRest.map { ReasonLine.choice(of: lines, below: $0, ruler) }
            let onSite = space.columns.onSite
            let choice = onSite > 1.0.half ? choices.first : choices.last
            let opacity = seen * space.reasons * (Set(choices).count > 1 ? onSite.turning : 1)
            guard opacity > 0, let choice else { return nil }
            // While the days on site open, they go away without finding other places on the way.
            self.init(ReasonLine(choice, of: lines, below: week.dots, ruler), opacity, space)
        case .empty:
            // Two weeks without a day have the same note.
            let stays = last?.isEmpty == true && next?.isEmpty == true
            self.init((stays ? 1 : seen) * space.belowFigure, until: space.columns.hours, space)
        case .cause(let cause):
            if space.beside > 0 {
                self.init(cause, space, ruler)
            } else {
                self.init(cause, onLeafOf: space, ruler)
            }
        }
    }

    /// Creates the places of the reasons for days off, which belong to the line and go with it.
    private init(_ reasons: ReasonLine, _ opacity: Double, _ space: WeekSpace) {
        line = reasons.index
        let foot = space.heights.line + Design.DayLine.noteFoot * space.text
        texts = reasons.texts.map { left, width in
            Text(
                place: Self.anchor(at: Spot(left: left, top: foot), opacity, space),
                width: width,
                lines: 1,
            )
        }
        word = nil
    }

    /// Creates the place of a note that stands alone and goes up with the figure as the week opens.
    private init?(_ opacity: Double, until end: Double, _ space: WeekSpace) {
        guard opacity > 0 else { return nil }
        let foot = space.heights.line + Design.DayLine.noteFoot * space.text
        let open = space.timesFoot
        let start = space.columns.left
        line = 0
        let spot = Spot(left: start, top: foot.mixed(with: open, space.opening))
        let place = Self.anchor(at: spot, opacity, space)
        texts = [Text(place: place, width: end - start, lines: 1)]
        word = nil
    }

    /// Creates the places of a cause and of the word beside it, or nil when they are not seen.
    ///
    /// It counts for all weeks, and nobody knows any days on site beside it, so it has the whole
    /// width and stays while they are open. In the opened week the scale of the hours comes to its
    /// place.
    private init?(_ cause: CauseText, _ space: WeekSpace, _ ruler: Ruler) {
        guard space.beside > 0 else { return nil }
        let (start, end) = (space.columns.left, space.columns.right)
        let foot = space.heights.line + Design.DayLine.noteFoot * space.text
        let word = Word(
            cause.button.text,
            endingAt: Spot(left: end, top: foot),
            space.beside,
            space,
            ruler,
        )
        let width = word.frame.left - Design.Note.gap - start
        // In the last form only names of calendars are cut.
        let last = cause.titles.count - 1
        line =
            cause.titles.firstIndex { ruler.measured($0, Design.Text.note).width <= width } ?? last
        let place = Self.anchor(at: Spot(left: start, top: foot), space.beside, space)
        texts = [Text(place: place, width: width, lines: 1)]
        self.word = word
    }

    private static func anchor(
        at spot: Spot,
        _ opacity: Double,
        _ space: WeekSpace,
    ) -> TextAnchor {
        TextAnchor(
            spot: spot,
            side: .leading,
            style: Design.Text.note.grown(by: space.text),
            tone: .soft,
            opacity: opacity,
        )
    }
}
