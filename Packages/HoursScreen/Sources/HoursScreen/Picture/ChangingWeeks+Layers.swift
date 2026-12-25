extension ChangingWeeks where Week == WeekColumn {
    /// A column that the strip draws, and how much of it is seen, from 0 to 1.
    typealias Layer = (column: WeekColumn, seen: Double)

    /// Returns what is seen on the way from some columns to the next one.
    private static func next(_ last: [Layer], _ week: WeekColumn, _ part: Double) -> [Layer] {
        guard part < 1, let front = last.last else { return [(week, 1)] }
        guard front.column.countsDaysOnSite != week.countsDaysOnSite else {
            return last.dropLast() + [(front.column.mixed(with: week, part), front.seen)]
        }
        let goes = 1 - part.part(of: Design.Column.lastGoes)
        return last.map { ($0.column, $0.seen * goes) }
            + [(week, part.part(of: Design.Column.nextComes))]
    }

    /// Returns the columns that the strip draws for a week, what lies behind first.
    ///
    /// It is a single one that goes evenly from what the week was to what it is, as long as its
    /// days are told apart in the same way. When somebody starts or stops using days on site, the
    /// days get another order. On their ways there they would run through one another, so none sets
    /// out: the new column comes in front of the last one, which goes when it cannot be seen any
    /// more. What is the same in both stays as it is, and the blocks of the others fill up or get
    /// empty where they stand.
    func layers(of number: Int) -> [Layer] {
        guard let week = now[number] else { return [] }
        guard part < 1, let before = past[number] else { return [(week, 1)] }
        let last = Self.next([(before.first, 1)], before.last, lastPart)
        return Self.next(last, week, part)
    }
}
