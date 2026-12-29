import CoreGraphics
import HoursScreen

/// Turns the reports of a recogniser into the movement of a finger along one direction.
///
/// The direction is the one in which the finger sets out, and it stays until the finger is lifted.
@MainActor
final class DragReader {
    private var axis = Drag.Axis.across

    /// Returns what a report of the recogniser means.
    ///
    /// - Parameters:
    ///   - stage: How far the finger is.
    ///   - place: Where the finger is on the screen.
    ///   - way: How far the finger is away from where it came down, in points.
    ///   - speed: How fast it goes, in points per second.
    /// - Returns: The parts of the movement, one after the other.
    func read(_ stage: Stage, at place: CGPoint, way: CGPoint, speed: CGPoint) -> [Drag] {
        switch stage {
        case .begins:
            // The system counts the way from here on, and until then only the speed tells of it.
            let first = way == .zero ? speed : way
            axis = abs(first.x) > abs(first.y) ? .across : .down
            let start = Spot(left: place.x - way.x, top: place.y - way.y)
            return [.begins(axis, from: start), .moves(along(way))]
        case .goesOn: return [.moves(along(way))]
        case .ends: return [.moves(along(way)), .ends(speed: along(speed))]
        case .isLost: return [.lost]
        }
    }

    private func along(_ vector: CGPoint) -> Double {
        switch axis {
        case .across: vector.x
        case .down: vector.y
        }
    }

    deinit {
        // Nothing has to be given back.
    }
}
