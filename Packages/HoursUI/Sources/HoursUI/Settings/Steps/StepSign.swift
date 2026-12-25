import SwiftUI

/// The lines of the icons for less and more, for back and on, and for taking away.
enum StepSign: Shape {
    /// A level line.
    case less
    /// A level and an upright line.
    case more
    /// A tip to the left.
    case earlier
    /// A tip to the right.
    case later
    /// Two lines from corner to corner.
    case cross

    private static func tip(at tip: Double, from side: Double, in rect: CGRect) -> [CGPoint] {
        [
            CGPoint(x: side, y: rect.minY), CGPoint(x: tip, y: rect.midY),
            CGPoint(x: side, y: rect.maxY),
        ]
    }

    private static func cross(in rect: CGRect) -> [[CGPoint]] {
        [
            [rect.origin, CGPoint(x: rect.maxX, y: rect.maxY)],
            [CGPoint(x: rect.maxX, y: rect.minY), CGPoint(x: rect.minX, y: rect.maxY)],
        ]
    }

    func path(in rect: CGRect) -> Path {
        let level = [
            CGPoint(x: rect.minX, y: rect.midY), CGPoint(x: rect.maxX, y: rect.midY),
        ]
        let upright = [
            CGPoint(x: rect.midX, y: rect.minY), CGPoint(x: rect.midX, y: rect.maxY),
        ]
        let lines =
            switch self {
            case .less: [level]
            case .more: [level, upright]
            case .earlier: [Self.tip(at: rect.minX, from: rect.maxX, in: rect)]
            case .later: [Self.tip(at: rect.maxX, from: rect.minX, in: rect)]
            case .cross: Self.cross(in: rect)
            }
        return Path { path in
            for line in lines { path.addLines(line) }
        }
    }
}
