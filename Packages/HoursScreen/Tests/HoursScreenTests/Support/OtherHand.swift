import Foundation

@testable import HoursScreen

/// What another hand or a second finger does while one rests on the strip.
enum OtherHand: CaseIterable {
    case pinch
    case pull
    case swipe
    case key
    case today

    /// Takes hold of what it moves.
    func begin(on screen: inout Screen, at moment: Date) {
        switch self {
        case .pinch: screen.pinch(.begins, at: moment)
        case .pull: screen.drag(.begins(.down), at: moment)
        case .swipe: screen.drag(.begins(.across), at: moment)
        case .key: screen.take(.move(1), at: moment)
        case .today: screen.take(.today, at: moment)
        }
    }

    /// Does all of it at once.
    func act(on screen: inout Screen, at moment: Date) {
        begin(on: &screen, at: moment)
        switch self {
        case .pinch:
            screen.pinch(.moves(0.2), at: moment)
            screen.pinch(.ends, at: moment)
        case .pull:
            screen.drag(.moves(150), at: moment)
            screen.drag(.ends(speed: 0), at: moment)
        case .swipe:
            screen.drag(.moves(-90), at: moment)
            screen.drag(.ends(speed: 0), at: moment)
        case .key, .today: break
        }
    }
}
