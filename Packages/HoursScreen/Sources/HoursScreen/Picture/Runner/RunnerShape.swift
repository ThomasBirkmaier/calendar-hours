/// The form of the glass over the week that is read.
struct RunnerShape {
    /// Where the glass of the system lies, which grows by itself under a finger.
    let rest: Box
    /// Where it is seen, which is larger under a finger.
    let box: Box
    /// How round its corners are.
    let radius: Double
    /// How wide the rims at its left and at its right edge are, which bend what lies below them.
    let rim: Double

    /// The sheet below the glass, which covers the strip.
    var sheet: Mark {
        let corners = Corners(upper: radius, lower: radius)
        let block = Mark.Block(box: box, corners: corners, outline: nil)
        return Mark(form: .block(block), tone: .pane, opacity: 1)
    }

    /// The part in which text is seen.
    var labelBox: Box { box.grown(by: -rim * Design.Runner.clear, atEnds: 0) }

    /// Creates the form at the moment of a scale.
    init(on scale: StripScale) {
        typealias Runner = Design.Runner
        let (pose, year) = (scale.pose, scale.year)
        let weeks = scale.width.half + Runner.sides.value(at: pose.oneWeek)
        let swell = pose.grasp * Runner.swell.side
        // It gets narrow rather than leave the screen, also when it grows under a finger. So the
        // cursor stays in its middle.
        let space = min(scale.cursor - scale.frame.left, scale.frame.right - scale.cursor)
        let half = min(
            weeks.mixed(with: Runner.weeksInYear * scale.width, year),
            max(space - Runner.margin - swell, scale.width),
        )
        // A date or the hours of a week stand in it, but not the sum of a month.
        let figure = max(pose.oneWeek, (1 - year) * (1 - scale.share))
        let top = scale.frame.top + Runner.top
        let foot = scale.base + Runner.foot.value(at: figure)
        rest = Box(left: scale.cursor - half, top: top, width: half + half, height: foot - top)
        box = rest.grown(by: swell, atEnds: pose.grasp * Runner.swell.end)
        radius = min(Runner.radius.value(at: pose.oneWeek), half)
        let most = Runner.rim.value(at: pose.oneWeek).mixed(with: Runner.rimInYear, year)
        // In a very narrow window both rims meet in the middle.
        rim = min(most + swell * Runner.swellOfRim, box.width.half)
    }
}
