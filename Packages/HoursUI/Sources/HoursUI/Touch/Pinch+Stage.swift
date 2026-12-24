import HoursScreen

extension Pinch {
    /// Returns what a report of a recogniser for two fingers means.
    ///
    /// - Parameters:
    ///   - stage: How far the fingers are.
    ///   - factor: How far the fingers have spread since they were down.
    /// - Returns: The parts of the movement, one after the other.
    static func read(_ stage: Stage, factor: Double) -> [Self] {
        switch stage {
        case .begins: [.begins, .moves(factor)]
        case .goesOn: [.moves(factor)]
        case .ends: [.ends]
        case .isLost: [.lost]
        }
    }
}
