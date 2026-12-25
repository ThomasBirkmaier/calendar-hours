extension DayOffPlace {
    /// Where the dot and the name stand, as seen from the events of the day.
    enum Side {
        /// At the start of the times, because there is no event.
        case start
        case behind
        case before
        /// Beside the date, where the dot has no name.
        case alone
    }

    /// The dot or the name in the row of a day, with its side.
    struct OnSide<Value> {
        let side: Side
        let value: Value

        /// Returns what lies between this and the same in another arrangement, or nil when it
        /// would have to cross the events on its way there.
        func joined(with other: Self, by join: (Value, Value) -> Value?) -> Self? {
            guard side == other.side else { return nil }
            return join(value, other.value).map { Self(side: side, value: $0) }
        }
    }
}
