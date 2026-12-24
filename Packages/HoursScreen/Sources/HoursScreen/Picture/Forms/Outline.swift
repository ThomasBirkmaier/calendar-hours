import Foundation

extension Mark {
    /// Any form in straight pieces, so short that round corners look round.
    public struct Outline: Hashable, Sendable {
        /// The ends of the pieces, in their order.
        public let points: [Spot]
        /// Whether another piece leads from the last point back to the first one.
        public let isClosed: Bool
        /// The width of the line along the pieces, or nil when the area between them is filled.
        public let width: Double?
    }
}

extension Mark.Outline {
    /// Creates the way around a box with round corners, which begins at the left one at the top and
    /// goes as the hands of a clock do.
    init(around box: Box, _ corners: Corners, width: Double?) {
        let (upper, lower) = (corners.upper, corners.lower)
        let top = [box.left + upper, box.right - upper]
            .map { Spot(left: $0, top: box.top + upper) }
        let foot = [box.right - lower, box.left + lower]
            .map { Spot(left: $0, top: box.bottom - lower) }
        points = zip((top + foot).indices, top + foot)
            .flatMap { index, middle in
                Self.corner(index, around: middle, radius: index < top.count ? upper : lower)
            }
        isClosed = true
        self.width = width
    }

    /// Returns the points of a round corner, which is a quarter of a circle.
    private static func corner(_ index: Int, around middle: Spot, radius: Double) -> [Spot] {
        guard radius > 0 else { return [middle] }
        let quarter = Double.pi.half
        let pieces = max(
            Int((radius * quarter / Design.Bend.pieceOfCorner).rounded(.up)),
            Design.Bend.leastPieces,
        )
        return (0...pieces)
            .map { piece in
                // The first one leads from the left of its circle to the top.
                let angle = .pi + (Double(index) + Double(piece) / Double(pieces)) * quarter
                return Spot(
                    left: middle.left + radius * Foundation.cos(angle),
                    top: middle.top + radius * Foundation.sin(angle),
                )
            }
    }

    /// Returns the points, and one more wherever a piece goes over one of some places, which lie so
    /// far from the left edge of the screen and are in their order.
    func cut(at places: [Double]) -> [Spot] {
        let ends = points.dropFirst() + (isClosed ? points.prefix(1) : points.suffix(1))
        return zip(points, ends)
            .flatMap { start, end -> [Spot] in
                let bounds = min(start.left, end.left)...max(start.left, end.left)
                let between = places.filter { bounds.lowerBound < $0 && $0 < bounds.upperBound }
                let cuts = (start.left < end.left ? between : between.reversed())
                    .map { place in
                        let part = (place - start.left) / (end.left - start.left)
                        return Spot(left: place, top: start.top.mixed(with: end.top, part))
                    }
                return [start] + cuts
            }
    }
}
