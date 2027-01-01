import CoreGraphics

/// Where things stand in a widget of any size, by their places in the one that was drawn.
///
/// What stands at an edge keeps its distance from it, and what stands between moves in proportion.
struct WidgetMeasures {
    /// The widget that was drawn.
    struct Drawn {
        /// The small and the medium one.
        static let usual = Self(height: WidgetDesign.height, side: WidgetDesign.side)
        /// The large ones.
        static let large = Self(height: LargeDesign.height, side: LargeDesign.side)

        /// Its height.
        let height: Double
        /// What lies between a text and the side of it.
        let side: Double
    }

    /// What of the drawn widget belongs to its upper and to its lower edge.
    private static let head = 32.0
    private static let foot = 37.0

    /// The size of the widget, in points.
    let size: CGSize
    /// The pixels of the screen.
    let grid: PixelGrid
    /// The widget that the places belong to.
    var drawn = Drawn.usual

    /// The left edge of the texts and lines.
    var left: Double { drawn.side }
    /// Their right edge.
    var right: Double { size.width - drawn.side }

    /// Returns the height at which something stands that is drawn at this one.
    func height(of place: Double) -> Double {
        let end = drawn.height - Self.foot
        if place <= Self.head { return place }
        if place >= end { return size.height - (drawn.height - place) }
        let part = (place - Self.head) / (end - Self.head)
        return Self.head.mixed(with: size.height - Self.foot, part)
    }

    /// Returns the place of a text between both sides that begins at the left one.
    func text(at foot: Double) -> TextPlace {
        TextPlace(foot: height(of: foot), left: left, right: right, lean: .part(0))
    }

    /// Returns the box of a line with a height around its middle.
    ///
    /// Its edges and its middle lie between two pixels, so that a shape can round within the box.
    func line(at middle: Double, height: Double, from left: Double, to right: Double) -> CGRect {
        let half = grid.edge(near: height.half)
        return CGRect(
            x: grid.edge(near: left),
            y: grid.edge(near: middle) - half,
            width: max(grid.edge(near: right) - grid.edge(near: left), 0),
            height: half + half,
        )
    }
}
