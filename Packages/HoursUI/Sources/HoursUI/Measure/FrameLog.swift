import Foundation

/// What the display and the canvas did from the first drawing of a movement to its last one.
struct FrameLog {
    /// A refresh of the display.
    private struct Refresh {
        let time: TimeInterval
        /// How long the canvas has drawn since the refresh before, or nil when it has not.
        let cost: Double?
    }

    /// So many refreshes without a drawing end a movement.
    private static let rest = 12
    private static let thousand = 1_000.0

    private var refreshes: [Refresh] = []
    private var cost: Double?

    /// Describes a movement, or returns nil when it was a single drawing.
    ///
    /// The shortest time between two refreshes is the one of the display.
    private static func report(on movement: ArraySlice<Refresh>) -> String? {
        let steps = zip(movement, movement.dropFirst()).map { $1.time - $0.time }
        let costs = movement.compactMap(\.cost)
        guard let step = steps.min(), step > 0, let longest = steps.max(), let most = costs.max()
        else { return nil }
        let missing = steps.reduce(0) { $0 + ($1 / step).rounded() - 1 }
        let mean = costs.reduce(0, +) / Double(costs.count)
        return """
            \(movement.count) refreshes, one every \(text(step)) ms, \(Int(missing)) missing, \
            longest step \(text(longest)) ms, \(movement.count - costs.count) without a drawing, \
            drawn in \(text(mean)) ms, at most \(text(most)) ms
            """
    }

    private static func text(_ seconds: Double) -> String {
        let format = FloatingPointFormatStyle<Double>(locale: Locale(identifier: "en_US_POSIX"))
        return (seconds * thousand).formatted(format.precision(.fractionLength(1)))
    }

    /// Adds the seconds that the canvas needed to draw once.
    mutating func draw(for seconds: Double) {
        cost = (cost ?? 0) + seconds
    }

    /// Adds a refresh of the display, at a time in seconds.
    ///
    /// - Returns: What the movement was like when it has just ended, otherwise nil.
    mutating func refresh(at time: TimeInterval) -> String? {
        defer { cost = nil }
        // Nothing moves yet.
        guard cost != nil || !refreshes.isEmpty else { return nil }
        refreshes.append(Refresh(time: time, cost: cost))
        guard refreshes.count > Self.rest,
            refreshes.suffix(Self.rest).allSatisfy({ $0.cost == nil })
        else { return nil }
        let movement = refreshes.dropLast(Self.rest)
        refreshes = []
        return Self.report(on: movement)
    }
}
