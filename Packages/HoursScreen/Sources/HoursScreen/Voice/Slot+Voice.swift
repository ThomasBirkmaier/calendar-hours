extension Slot {
    /// Whether a sentence about the figure says more than the name of its period.
    ///
    /// A cause can withhold many figures but is spoken only once, and nothing is said about a
    /// figure that is on its way.
    var hasAnswer: Bool {
        switch self {
        case .known, .nothing: true
        case .waiting, .withheld: false
        }
    }
}
