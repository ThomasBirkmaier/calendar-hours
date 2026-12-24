public import Foundation

/// The space of the screen and where everything stands in it.
///
/// It depends on the size and on what is open, never on the figures of a week. So nothing that
/// changes while the strip runs can move the strip.
public struct Room: Hashable, Sendable {
    let size: CGSize
    /// How much larger than by default the device shows text.
    let text: Double
    /// How far the screen has grown from a small to a large one, from 0 to 1.
    let growth: Double
    /// The line on which the columns of the strip stand.
    let base: Double
    /// Everything as it stands when nothing is open.
    let rest: Heights
    /// What is left over when everything has its least height; negative when that is too much.
    private let spare: Double

    /// The part of the space left over that goes above the headline.
    var headlineAir: Double { max(spare, 0) * Design.Rest.air.headline }

    /// Whether the picture fits with text of this size.
    ///
    /// If not, the screen is a list.
    public var fits: Bool {
        spare >= 0 && rowHeight(for: Design.Open.days) >= leastRow
    }

    /// Creates the space.
    ///
    /// - Parameters:
    ///   - size: The size of the screen or of the window.
    ///   - text: How much larger than by default the device shows text.
    public init(size: CGSize, text: Double = 1) {
        self.size = size
        self.text = text
        growth = Double(size.height).part(of: Design.Rest.screens)
        base = size.height - Design.Rest.bottom.value(at: growth) - Design.Rest.foot
        let strip = base - Design.Rest.strip.value(at: growth)
        let figure = Design.Rest.figure.value(at: growth) * text
        spare = strip - Design.Rest.texts * text - figure * Design.Rest.digit
        rest = Heights(above: strip, figure: figure, text: text, air: max(spare, 0))
    }

    /// Returns everything as it stands at one moment.
    ///
    /// The rows go evenly, because one of them lies under the finger that opens the week.
    public func heights(_ pose: Pose, days: Int) -> Heights {
        let part = pose.opening.part(of: 0...Design.Opening.falling)
        return rest.mixed(with: open(days: days), part, figure: part.eased)
    }

    /// Returns where the strip lies at one moment.
    public func strip(_ pose: Pose, days: Int) -> CGRect {
        let top = heights(pose, days: days).strip
        return CGRect(x: 0, y: top, width: size.width, height: base - top)
    }
}

extension Heights {
    /// Creates the heights with nothing open, with a part of the space left over above each.
    init(above strip: Double, figure size: Double, text: Double, air: Double) {
        typealias Rest = Design.Rest
        let headline = Rest.headline * text + air * Rest.air.headline
        let head = headline + Rest.figureHead * text + air * Rest.air.figure
        figureSize = size
        figure = head + size * Rest.digit
        line = figure + Rest.lineHead * text + air * Rest.air.line
        month = line + Rest.monthHead * text + air * Rest.air.month
        row = Rest.row * text + air * Rest.air.row
        others = month + row + row
        self.strip = strip
    }
}
