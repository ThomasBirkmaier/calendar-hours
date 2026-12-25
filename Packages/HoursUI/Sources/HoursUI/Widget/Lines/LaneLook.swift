/// The measures of a bar in a widget, in points.
struct LaneLook {
    private typealias Design = WidgetDesign.Lane

    /// The bars of the medium widget, and the one of a month in the small widget.
    static let hours = Self(
        thickness: Design.thickness,
        notch: Design.notch,
        start: Design.startAtHours,
    )
    /// The bars of the days on site in the medium widget.
    static let rate = Self(
        thickness: Design.thickness,
        notch: Design.notch,
        start: Design.thickness,
    )
    /// The bar of the days on site in the small widget.
    static let largeRate = Self(
        thickness: Design.largeThickness,
        notch: Design.notch,
        start: Design.startAtLarge,
    )
    /// The bar in a circle.
    static let round = Self(
        thickness: Design.roundThickness,
        notch: Design.roundNotch,
        start: Design.roundThickness,
    )

    /// How thick the bar is.
    let thickness: Double
    /// How long each notch is.
    let notch: Double
    /// How far from the middle of the bar the notches begin.
    let start: Double

    /// How high everything is together.
    var height: Double { start + notch + start + notch }
}
