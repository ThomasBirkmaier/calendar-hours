/// The space of the screen and where everything stands in it.
///
/// It depends on the size and on what is open, never on the figures of a week. So nothing that
/// changes while the strip runs can move the strip.
public struct Room: Hashable, Sendable {
    let size: Size
    /// How much larger than by default the device shows text.
    let text: Double
    /// The pixels of the screen.
    let pixels: Pixels
    /// How far the screen has grown from a low to a high one, and from a narrow to a wide one, each
    /// from 0 to 1.
    let growth: Double
    let breadth: Double
    /// The line on which the columns of the strip stand.
    let base: Double
    /// Everything as it stands when nothing is open.
    let rest: Heights
    /// The part of the space left over that goes above the headline.
    let headlineAir: Double
    /// What is left over when everything has its least height; negative when that is too much.
    private let spare: Double

    /// The width of a week while the strip shows a few weeks.
    var week: Double { Design.Strip.week.value(at: breadth) }
    /// The leaf that takes the whole width.
    var leaf: Leaf { Leaf(across: size.width, grown: breadth) }

    /// Whether the picture fits with text of this size.
    ///
    /// If not, the screen is a list.
    public var fits: Bool { spare >= 0 && fitsDays }

    /// Creates the space.
    ///
    /// - Parameters:
    ///   - size: The size of the safe area of the screen or of the window.
    ///   - text: How much larger than by default the device shows text.
    ///   - density: How many pixels lie side by side in one point of the screen.
    public init(size: Size, text: Double = 1, density: Double = 3) {
        self.size = size
        self.text = text
        pixels = Pixels(density: density)
        growth = size.height.part(of: Design.Rest.screens)
        breadth = size.width.part(of: Design.Strip.screens)
        let foot = Design.Rest.bottom.value(at: growth) + Design.Rest.foot
        // On a whole point, so that the columns stand sharp on every screen.
        base = (size.height - foot).rounded()
        let strip = base - Design.Rest.strip.value(at: growth)
        let figure = min(
            Design.Rest.figure.value(at: growth) * text,
            Self.widestFigure(in: size.width, grown: breadth, text: text),
        )
        spare = strip - Design.Rest.texts * text - figure * Design.Rest.digit
        // In a very tall window the strip takes the rest.
        let most = Design.Rest.mostAir
        let air = spare.clamped(to: 0...most)
        headlineAir = air * Design.Rest.air.headline
        rest = Heights(above: strip - max(spare - most, 0), figure: figure, text: text, air: air)
    }

    /// Returns the largest size of the text of the hours with which they and their target stay
    /// clear of the days on site.
    private static func widestFigure(
        in width: Double,
        grown breadth: Double,
        text: Double,
    ) -> Double {
        typealias Figure = Design.Figure
        let columns = Columns(in: Leaf(across: width, grown: breadth), open: 0, onSite: 1)
        let target = Figure.target.value(at: breadth)
        let space = columns.hours + Figure.over - columns.left - target * text
        return max(space, 0) / Figure.hours
    }

    /// Returns everything as it stands at one moment.
    ///
    /// The rows go evenly, because one of them lies under the finger that opens the week. They
    /// follow the open week before all else, because its days stand above them. Of what the week
    /// leaves, each of the others has the part that those before it leave: the events of a
    /// calendar, the list of all calendars and the days on site. So rows that are alike in two
    /// states stay alike on the way from one to the other, and the strip never covers them. Only
    /// the sizes of the figures go with the columns, which know nothing of all this. Without days
    /// on site beside them the hours are larger as long as they are the large figure.
    public func heights(_ pose: Pose) -> Heights {
        let opened = pose.opening.part(of: 0...Design.Opening.falling)
        let events = min(max(pose.events, 0), 1 - opened)
        let list = min(max(pose.list, 0), 1 - opened - events)
        let share = min(max(pose.share, 0), 1 - opened - events - list)
        return rest.mixed(with: days, share.part(ofRest: 1 - opened - events - list), figure: 0)
            .mixed(with: self.list(pose), list.part(ofRest: 1 - opened - events))
            .mixed(with: self.events, events.part(ofRest: 1 - opened))
            .mixed(withHoursOf: figureAlone, 1 - pose.onSite)
            .mixed(with: open, opened, figure: opened.eased)
            .mixed(withSizesOf: days, pose.share.clamped(to: 0...1))
            .mixed(withSettings: settings, pose.settings.clamped(to: 0...1))
    }

    /// Returns the columns above the strip at one moment.
    public func columns(_ pose: Pose) -> Columns {
        columns(pose, open: pose.share.clamped(to: 0...1))
    }

    /// Returns the same with the days on site open by another part.
    func columns(_ pose: Pose, open part: Double) -> Columns {
        Columns(in: leaf, open: part, onSite: pose.onSite)
    }

    /// Returns where the strip lies at one moment.
    public func strip(_ pose: Pose) -> Box {
        let top = heights(pose).strip
        return Box(left: 0, top: top, width: size.width, height: base - top)
    }

    /// Returns the same with the widths of its weeks.
    func stripSpace(_ pose: Pose) -> StripSpace {
        StripSpace(across: strip(pose), grown: breadth)
    }
}
