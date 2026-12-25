import HoursScreen

extension Drag {
    /// Whether the finger is still down after this part of the movement.
    var isHeld: Bool {
        switch self {
        case .begins, .moves: true
        case .ends, .lost: false
        }
    }
}
