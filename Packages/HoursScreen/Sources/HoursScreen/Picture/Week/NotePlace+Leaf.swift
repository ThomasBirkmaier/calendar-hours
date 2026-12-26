extension NotePlace {
    /// Creates the places of a cause beside the figure of the week in a wide window, or nil when
    /// they are not seen.
    ///
    /// The days on site, which nobody knows beside a cause, leave this room free, and a target with
    /// its difference ends before it. It stands on the line of the words above the days on site.
    init?(_ cause: CauseText, onLeafOf space: WeekSpace, _ ruler: Ruler) {
        typealias Beside = Design.BesideFigure
        let opacity = space.besideFigure
        guard opacity > 0 else { return nil }
        let (end, style) = (space.columns.right, Design.Text.note)
        let top = space.room.heights(space.pose).headline
        let place = TextAnchor(
            spot: Spot(left: end, top: top),
            side: .trailing,
            style: style,
            tone: .soft,
            opacity: opacity,
        )
        line = 0
        texts = [Text(place: place, width: Beside.width)]
        // From the foot of a text to that of a word below it is what lies around the line between.
        let foot = top + style.line + Beside.gap + Design.Word.head
        word = Word(
            cause.button.text,
            endingAt: Spot(left: end, top: foot),
            opacity,
            space,
            ruler,
        )
    }
}

extension Room {
    /// Returns how much is seen of what stands behind the target of the week where its days always
    /// stand: the difference, or the words of a week without events.
    ///
    /// It comes when the figure and the days have their places.
    public func besideFigure(_ pose: Pose) -> Double {
        let way = arrangementWay(pose)
        return way.room * way.page.part(of: Design.PageWay.ofWeekComes)
    }
}

extension WeekSpace {
    /// How much is seen of what has its place beside the figure of the week in a wide window.
    ///
    /// It comes when the figure and the days have theirs.
    var besideFigure: Double { seen * room.besideFigure(pose) }

    /// How much of the words of a week without events is seen below its line or above its days,
    /// which in a wide window stand behind the target.
    var belowFigure: Double {
        let way = room.arrangementWay(pose)
        return below * (1 - way.room * way.page.part(of: Design.PageWay.ofWeekGoes))
    }
}
