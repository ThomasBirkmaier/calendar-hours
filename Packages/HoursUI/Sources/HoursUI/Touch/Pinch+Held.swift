import HoursScreen

extension Pinch {
    /// Whether both fingers are still down after this part of the movement.
    var isHeld: Bool {
        switch self {
        case .begins, .moves: true
        case .ends, .lost: false
        }
    }
}
