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

    /// Creates the form at the moment of a scale.
    init(on scale: StripScale) {
        typealias Runner = Design.Runner
        let (pose, year, wide) = (scale.pose, scale.year, scale.space.wide)
        let besideWeek = Runner.besideWeek.value(at: scale.space.growth)
        let weeks = scale.width.half + Runner.besideMonth.mixed(with: besideWeek, pose.oneWeek)
        let whenNarrow = weeks.mixed(with: Runner.weeksInYear * scale.width, year)
        let least = pose.grasp * Runner.swellOfSide.least
        let part = pose.grasp * Runner.swellOfSide.part
        // It gets narrow rather than leave the screen, also when it grows under a finger. So the
        // cursor stays in its middle.
        let space = min(scale.cursor - scale.frame.left, scale.frame.right - scale.cursor)
        let half = min(
            whenNarrow.mixed(with: scale.width.half + Runner.besideWhenWide, wide),
            max((space - Runner.margin - least) / (1 + part + part), scale.width),
        )
        // A date or the hours of a week stand in it, but not the sum of a month. In a wide window
        // it is the same over a week and over one of a month, with and without days on site.
        let figure = max(pose.oneWeek, (1 - year) * (1 - scale.share * (1 - wide)))
        let top = scale.frame.top + Runner.top
        let foot = scale.base + Runner.foot.value(at: figure)
        rest = Box(left: scale.cursor - half, top: top, width: half + half, height: foot - top)
        box = rest.grown(by: least + part * rest.width, atEnds: pose.grasp * Runner.swell)
        let round = Runner.radius.value(at: pose.oneWeek)
            .mixed(with: Runner.radiusWhenWide.value(at: 1 - year), wide)
        radius = min(round, half)
        let most = Runner.rim.value(at: pose.oneWeek.mixed(with: 1, wide))
            .mixed(with: Runner.rimInYear, year)
        // In a very narrow window both rims meet in the middle.
        rim = min(most + pose.grasp * Runner.swellOfRim, box.width.half)
    }

    /// Returns how much of the room of a text lies in the glass from left to right, from 0 for one
    /// beside it to 1.
    func share(of room: Box) -> Double {
        let shared = min(room.right, box.right) - max(room.left, box.left)
        return (shared / room.width).clamped(to: 0...1)
    }
}
