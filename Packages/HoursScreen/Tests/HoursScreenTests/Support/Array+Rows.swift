extension Array where Element == Double {
    /// How much of a row each day of a week has: those from Monday on a whole one, and the last
    /// days as much as is said.
    static func rows(_ count: Int, _ others: Double...) -> Self {
        let rows = Self(repeating: 1, count: count) + others
        return rows + Self(repeating: 0, count: 7 - rows.count)
    }
}
