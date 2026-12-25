import CoreGraphics

/// The room in which a widget is arranged, and how much smaller it is then shown.
///
/// In a low widget the rows would touch each other, because their texts keep their size. So it is a
/// higher one that gets smaller as a whole.
struct WidgetRoom: Equatable {
    /// The lowest widget whose rows have enough air between them.
    private static let least = 155.0

    /// The size in which the widget is arranged.
    let size: CGSize
    /// What it is multiplied by when it is shown, which is 1 at most.
    let part: Double

    /// Creates the room of a widget.
    ///
    /// - Parameters:
    ///   - size: The size that it has on the screen.
    ///   - hasRows: Whether texts and lines stand one below the other in it.
    init(of size: CGSize, hasRows: Bool) {
        let fit = hasRows && size.height > 0 ? min(size.height / Self.least, 1) : 1
        part = fit
        self.size = CGSize(width: size.width / fit, height: size.height / fit)
    }
}
