/// Draws the hairline around the weeks that are read, and lets the strip fade at the edges of the
/// screen.
struct FramePicture {
    let scale: StripScale

    /// The hairline.
    ///
    /// Around a single week there is none, because the glass is enough.
    var frame: Mark {
        typealias Frame = Design.Frame
        let pose = scale.pose
        let weeks = Framed(pose).weeks
        let space = scale.width.half + Frame.pad.mixed(with: Frame.padInYear, scale.year)
        let left = scale.cursor.mixed(with: scale.place(of: weeks.first), pose.framing) - space
        let right = scale.cursor.mixed(with: scale.place(of: weeks.last), pose.framing) + space
        let box = Box(
            left: left,
            top: scale.frame.top,
            width: right - left,
            height: scale.frame.height + Frame.foot.mixed(with: Frame.footInWeek, pose.oneWeek),
        )
        return Mark(
            form: .frame(Mark.Frame(box: box, radius: Frame.radius, width: Design.Line.hair)),
            tone: .edge,
            opacity: pose.framing.part(of: Frame.comes),
        )
    }

    /// What takes the strip away at both edges, but not in a year, which ends there.
    ///
    /// Behind the letters of the weekdays nothing is left of it, also on the way to a year, whose
    /// weeks end beside them.
    var fades: [Mark] {
        typealias Fade = Design.Fade
        let (left, right, wide) = (scale.frame.left, scale.frame.right, scale.space.wide)
        let side = Fade.side.value(at: wide) * (1 - scale.year)
        let beside = Fade.besideLetters.mixed(with: Fade.besideLettersWhenWide, wide)
        let whole = beside.upperBound
            .mixed(with: Design.Grid.lettersBesideYear.value(at: wide), scale.year)
        let full = scale.letters + beside.lowerBound
        return [
            fade(
                from: left,
                full: left.mixed(with: full, scale.share),
                empty: (left + side).mixed(with: scale.letters + whole, scale.share),
            ),
            fade(from: right, full: right, empty: right - side),
        ]
        .compactMap(\.self)
    }

    /// Returns what covers the strip from an edge of the screen to where it is full and to where it
    /// ends, or nil when it does not reach into the screen.
    private func fade(from edge: Double, full: Double, empty: Double) -> Mark? {
        guard empty != edge else { return nil }
        let box = Box(
            left: min(edge, empty),
            top: scale.frame.top + Design.Fade.top,
            width: abs(empty - edge),
            height: scale.frame.height - Design.Fade.top - Design.Fade.foot,
        )
        return Mark(
            form: .fade(Mark.Fade(box: box, full: full, empty: empty)),
            tone: .open,
            opacity: 1,
        )
    }
}
