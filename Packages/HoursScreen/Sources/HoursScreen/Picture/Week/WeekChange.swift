/// The way of the strip from one week to the next one, as the picture above it follows.
struct WeekChange: Hashable {
    /// Something of one of the two weeks, or of both, and how much of it is seen, from 0 to 1.
    struct Seen<Value> {
        let value: Value
        let part: Double
    }

    /// The part of the way for what both weeks have, which sets out and arrives gently.
    let part: Double
    /// How much is seen of what only the last week has, and of what only the next one has.
    ///
    /// The one is gone before the other comes, so they never mix.
    let last: Double
    let next: Double

    /// Creates the way at a place of the strip, at which a whole number is the middle of a week.
    init(at week: Double) {
        let way = week - week.rounded(.down)
        part = way.eased
        last = 1 - way.part(of: Design.WeekChange.lastGoes)
        next = way.part(of: Design.WeekChange.nextComes)
    }

    /// Returns how far there is something that a week can have or not, from 0 to 1.
    func presence(_ last: Bool, _ next: Bool) -> Double {
        (last ? 1.0 : 0).mixed(with: next ? 1 : 0, part)
    }

    /// Finds what is seen of something that a week can have or not.
    ///
    /// - Parameters:
    ///   - last: What the last week has.
    ///   - next: What the next one has.
    ///   - join: Returns what lies between both, or nil when one has nothing to do with the other.
    /// - Returns: What lies between both, or that of one of the weeks.
    func seen<Value>(
        _ last: Value?,
        _ next: Value?,
        joinedBy join: (Value, Value) -> Value?,
    ) -> [Seen<Value>] {
        if let last, let next, let both = join(last, next) { return [Seen(value: both, part: 1)] }
        return [(last, self.last), (next, self.next)]
            .compactMap { value, part in value.map { Seen(value: $0, part: part) } }
            .filter { $0.part > 0 }
    }

    /// Returns what is seen of something that a week can have or not, such as a text.
    ///
    /// What both have stays, and anything else comes or goes.
    func seen<Value: Equatable>(_ last: Value?, _ next: Value?) -> [Seen<Value>] {
        seen(last, next) { $0 == $1 ? $0 : nil }
    }
}
