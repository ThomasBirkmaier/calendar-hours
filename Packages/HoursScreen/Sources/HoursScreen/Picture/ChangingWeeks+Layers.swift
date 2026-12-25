extension ChangingWeeks where Week == WeekColumn {
    /// A column that the strip draws, and how much of it is seen, from 0 to 1.
    typealias Layer = (column: WeekColumn, seen: Double)

    /// Returns what is seen on the way from some columns to the next one.
    private static func next(_ last: [Layer], _ week: WeekColumn, _ part: Double) -> [Layer] {
        guard part < 1, let front = last.last else { return [(week, 1)] }
        guard front.column.isInOrder != week.isInOrder else {
            return last.dropLast() + [(front.column.mixed(with: week, part), front.seen)]
        }
        let goes = 1 - part.part(of: Design.Column.lastGoes)
        return last.map { ($0.column, $0.seen * goes) }
            + [(week, part.part(of: Design.Column.nextComes))]
    }

    /// Returns the columns that the strip draws for a week, what lies behind first.
    ///
    /// It is a single one that goes evenly from what the week was to what it is, as long as its
    /// days have the same order. When somebody starts or stops using days on site, they get another
    /// one. On their ways there they would run through one another, so none sets out: the new
    /// column comes in front of the last one, which goes once the new one is there. What is the
    /// same in both stays as it is, and the blocks of the others fill up or get empty where they
    /// stand. A week that is not known any more takes all of its columns with it into the line.
    ///
    /// A third change before the first one has come to its end finds both on their way, and only
    /// one column can be the last. Then the blocks go to where they lie between them at once, which
    /// takes a hand that turns back twice within half a second.
    func layers(of number: Int) -> [Layer] {
        guard part < 1, let before = past[number] else {
            return now[number].map { [($0, 1)] } ?? []
        }
        let last = Self.next([(before.first, 1)], before.last, lastPart)
        guard let week = now[number] else {
            return last.map { ($0.column.mixed(with: $0.column.ungrown, part), $0.seen) }
        }
        return Self.next(last, week, part)
    }
}

extension ChangingWeeks.Past where Week == WeekColumn {
    /// The same week, with its days in their order before it sets out.
    ///
    /// In an open grid each day has a row, so nobody sees which order they would have in a column.
    /// From there each goes to its own place in a column without days on site, and none passes
    /// another one.
    var inOrder: Self { Self(first: first.inOrder, last: last.inOrder) }
}
