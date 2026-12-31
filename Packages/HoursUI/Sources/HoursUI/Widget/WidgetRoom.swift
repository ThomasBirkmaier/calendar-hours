import CoreGraphics

/// The room in which a widget is arranged, and how much smaller it is then shown.
///
/// In a low widget the rows would touch each other, because their texts keep their size. So it is a
/// higher one that gets smaller as a whole. The large widgets have no room to spare in any size, so
/// it is always the drawn one that gets smaller or larger.
struct WidgetRoom: Equatable {
    /// The lowest small or medium widget whose rows have enough air between them.
    private static let least = 155.0

    /// The size in which the widget is arranged.
    let size: CGSize
    /// What it is multiplied by when it is shown.
    let part: Double

    /// Creates the room of a widget.
    ///
    /// - Parameters:
    ///   - size: The size that it has on the screen.
    ///   - shape: Its arrangement.
    init(of size: CGSize, in shape: WidgetShape) {
        let fit =
            switch shape {
            case .small, .medium: min(size.height / Self.least, 1)
            case .large, .weeks: size.height / LargeDesign.height
            case .rectangle, .circle, .line: 1.0
            }
        part = fit > 0 ? fit : 1
        self.size = CGSize(width: size.width / part, height: size.height / part)
    }
}
