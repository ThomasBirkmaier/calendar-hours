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
        let left = scale.place(of: weeks.first).mixed(with: scale.cursor, pose.oneWeek) - space
        let right = scale.place(of: weeks.last).mixed(with: scale.cursor, pose.oneWeek) + space
        let box = Box(
            left: left,
            top: scale.frame.top,
            width: right - left,
            height: scale.frame.height + Frame.foot.mixed(with: Frame.footInWeek, pose.oneWeek),
        )
        return Mark(
            form: .frame(Mark.Frame(box: box, radius: Frame.radius, width: Design.Line.hair)),
            tone: .edge,
            opacity: 1 - pose.oneWeek.part(of: Frame.goes),
        )
    }

    /// What takes the strip away at both edges, but not in a year, which ends there.
    var fades: [Mark] {
        typealias Fade = Design.Fade
        let seen = 1 - scale.year
        let left = Fade.left.mixed(with: Fade.leftOfDays, scale.share) * seen
        guard left > 0 else { return [] }
        return [
            fade(from: scale.frame.left, full: left * Fade.letters * scale.share, empty: left),
            fade(from: scale.frame.right, full: 0, empty: -Fade.right * seen),
        ]
    }

    /// Returns what covers the strip at an edge of the screen, by the ways from there that it is
    /// full and that it reaches at all.
    private func fade(from edge: Double, full: Double, empty: Double) -> Mark {
        let box = Box(
            left: min(edge, edge + empty),
            top: scale.frame.top + Design.Fade.top,
            width: abs(empty),
            height: scale.frame.height - Design.Fade.top - Design.Fade.foot,
        )
        return Mark(
            form: .fade(Mark.Fade(box: box, full: edge + full, empty: edge + empty)),
            tone: .open,
            opacity: 1,
        )
    }
}
