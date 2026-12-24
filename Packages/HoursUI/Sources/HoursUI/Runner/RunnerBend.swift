import SwiftUI

/// Bends what lies below the rim of the runner, as thick glass does.
///
/// The rim shows what lies further in, so a week that comes under the glass goes around its edge.
/// The glass of the system would break the letters as well and blur everything, so the weeks are
/// drawn above it, and bent here.
struct RunnerBend {
    /// How much further in the edge shows the picture, as a part of the rim.
    private static let shift = 0.48
    /// How much the edge raises what stands on the base line, for each point of the rim and of the
    /// height.
    private static let lift = 0.0032
    /// The number of pieces that stand for the curve of a straight line in the rim.
    private static let pieces = 12
    /// How far a piece may lie beside its curve, in points.
    private static let tolerance = 0.05

    private let runner: Runner
    /// Where a straight line has to be parted, from left to right.
    ///
    /// The curve is steepest at the edge, so the parts are smallest there.
    private let stops: [Double]

    /// Creates the bend of a runner.
    init(_ runner: Runner) {
        self.runner = runner
        let depths = (0...Self.pieces)
            .map { piece in
                let part = Double(piece) / Double(Self.pieces)
                return runner.rim * (Self.shift + (1 - Self.shift) * part * part)
            }
        stops =
            depths.map { runner.box.minX + $0 } + depths.reversed().map { runner.box.maxX - $0 }
    }

    /// Returns how far inside of the edge a depth of the picture is seen, both as parts of the rim.
    ///
    /// The edge shows the picture at `depth = seen + shift * (1 - seen)²`, solved here for what is
    /// seen. What lies nearer to the edge goes on outside of the glass.
    private static func seen(_ depth: Double) -> Double {
        let rest = depth - shift
        guard rest > 0 else { return rest }
        let twice = shift + shift
        let slope = 1 - twice
        return ((slope * slope + twice * (rest + rest)).squareRoot() - slope) / twice
    }

    /// Returns where the glass shows a point of the picture.
    func place(of point: CGPoint) -> CGPoint {
        let box = runner.box
        let isLeft = point.x < box.midX
        let depth = isLeft ? point.x - box.minX : box.maxX - point.x
        guard depth < runner.rim, point.y <= runner.base else { return point }
        let seen = Self.seen(depth / runner.rim)
        let way = seen * runner.rim
        let edge = 1 - max(seen, 0)
        let raise = (runner.base - point.y) * Self.lift * runner.rim * edge * edge
        return CGPoint(x: isLeft ? box.minX + way : box.maxX - way, y: point.y - raise)
    }

    /// Returns an outline as the glass shows it.
    func outline(of path: Path) -> Path {
        let bounds = path.boundingRect
        let inside = runner.box.insetBy(dx: runner.rim, dy: 0)
        guard bounds.minX < inside.minX || bounds.maxX > inside.maxX else { return path }
        var bent = Path()
        var start = CGPoint.zero
        var last = CGPoint.zero
        func addLine(to end: CGPoint) {
            for point in points(from: last, to: end) { bent.addLine(to: point) }
            last = end
        }
        func add(_ element: Path.Element) {
            switch element {
            case .move(let point):
                bent.move(to: place(of: point))
                start = point
                last = point
            case .line(let point), .quadCurve(let point, _), .curve(let point, _, _):
                addLine(to: point)
            case .closeSubpath:
                addLine(to: start)
                bent.closeSubpath()
            }
        }
        Path(path.cgPath.flattened(threshold: Self.tolerance)).forEach(add)
        return bent
    }

    /// Returns the points that stand for a straight line behind the glass, without its start.
    func points(from start: CGPoint, to end: CGPoint) -> [CGPoint] {
        let between = stops.filter { min(start.x, end.x) < $0 && $0 < max(start.x, end.x) }
        let ordered = start.x < end.x ? between : between.reversed()
        let slope = (end.y - start.y) / (end.x - start.x)
        let parts = ordered.map { CGPoint(x: $0, y: start.y + ($0 - start.x) * slope) }
        return (parts + [end]).map(place)
    }
}
