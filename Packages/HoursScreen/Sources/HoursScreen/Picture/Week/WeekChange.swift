/// The way of the strip from one week to the next one, as the picture above it follows.
///
/// The rows of a week go the same way from one arrangement to the next one.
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
}

extension WeekChange {
    /// Creates the way at a place of the strip, at which a whole number is the middle of a week.
    init(at week: Double) {
        let way = week - week.rounded(.down)
        self.init(
            part: way.eased,
            last: 1 - way.part(of: Design.WeekChange.lastGoes),
            next: way.part(of: Design.WeekChange.nextComes),
        )
    }

    /// Creates the way from the events of one calendar to those of another, which has taken a part
    /// of the rows from it.
    ///
    /// This part goes with the strip, so it is eased already.
    init(toCalendar part: Double) {
        let comes = Design.StandingDay.comesWithCalendar
        self.init(
            part: part,
            last: (1 - part).part(of: comes),
            next: part.part(of: comes),
        )
    }

    /// Returns how much is seen of something that is alike in both weeks, from how much of it is
    /// seen in each.
    ///
    /// What both have stays, and the rest comes or goes.
    func seen(_ last: Double, _ next: Double) -> Double {
        let both = min(last, next)
        return both + (last - both) * self.last + (next - both) * self.next
    }

    /// Finds what is seen of the things that a week can have or not, such as texts.
    ///
    /// - Parameters:
    ///   - last: What the last week has.
    ///   - next: What the next one has.
    ///   - join: Returns what lies between two of them, or nil when one has nothing to do with the
    ///     other.
    /// - Returns: What lies between both, and all that comes or goes.
    func seen<Value>(
        _ last: [Seen<Value>],
        _ next: [Seen<Value>],
        joinedBy join: (Value, Value) -> Value?,
    ) -> [Seen<Value>] {
        var coming = next
        var seen: [Seen<Value>] = []
        for one in last {
            let pair = coming.indices.reduce(nil as (index: Int, value: Value)?) { pair, index in
                pair ?? join(one.value, coming[index].value).map { (index, $0) }
            }
            guard let (index, value) = pair else {
                seen.append(one.faded(to: self.last))
                continue
            }
            let other = coming[index]
            let both = min(one.part, other.part)
            coming[index] = Seen(value: other.value, part: other.part - both)
            seen += [
                Seen(value: value, part: both),
                Seen(value: one.value, part: one.part - both).faded(to: self.last),
            ]
        }
        return (seen + coming.map { $0.faded(to: self.next) }).filter { $0.part > 0 }
    }

    /// Finds what is seen of a single thing that a week can have or not.
    func seen<Value>(
        _ last: Value?,
        _ next: Value?,
        joinedBy join: (Value, Value) -> Value?,
    ) -> [Seen<Value>] {
        seen(Seen.all([last]), Seen.all([next]), joinedBy: join)
    }

    /// Returns what is seen of the things that a week can have or not, of which the same ones stay.
    func seen<Value: Equatable>(_ last: [Seen<Value>], _ next: [Seen<Value>]) -> [Seen<Value>] {
        seen(last, next) { $0 == $1 ? $0 : nil }
    }
}

extension WeekChange.Seen {
    /// Returns what there is of some things, each seen as a whole.
    static func all(_ values: [Value?]) -> [Self] {
        values.compactMap { $0.map { Self(value: $0, part: 1) } }
    }

    /// Returns the same with only a part of it seen.
    func faded(to part: Double) -> Self { Self(value: value, part: self.part * part) }
}
