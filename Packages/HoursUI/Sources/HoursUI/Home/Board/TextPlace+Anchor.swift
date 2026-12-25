import HoursScreen

extension TextPlace {
    /// Creates the place of a text that the picture has put somewhere.
    ///
    /// - Parameters:
    ///   - anchor: Where it stands and how it is written.
    ///   - width: The room for it, or 0 for a text that takes what it needs.
    init(_ anchor: TextAnchor, width: Double) {
        let lean =
            switch anchor.side {
            case .leading: 0.0
            case .center: 1.0.half
            case .trailing: 1.0
            }
        let left = anchor.spot.left - width * lean
        self.init(foot: anchor.spot.top, left: left, right: left + width, lean: .part(lean))
    }
}
