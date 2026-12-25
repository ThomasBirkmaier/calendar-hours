/// What the strip shows of each week, on its way from what it was to what it is.
struct ChangingWeeks<Week: Changing> {
    /// What a week was before the newest change.
    struct Past: Hashable {
        /// What it came from, because the change before the newest one may still be on its way.
        let first: Week
        let last: Week

        /// Returns the week a part of the way between both.
        func mixed(_ part: Double) -> Week {
            part < 1 ? first.mixed(with: last, part) : last
        }
    }

    /// What is known now.
    let now: [Int: Week]
    /// The weeks that have changed or are not known any more, as they were before.
    let past: [Int: Past]
    /// How far they have gone, from 0 to 1.
    let part: Double
    /// How far they have gone on the way before.
    let lastPart: Double

    /// Returns what was seen of all weeks that another reading changes.
    ///
    /// One that has not been read before grows from its line, and one that is not known any more
    /// sinks into it.
    func past(before next: [Int: Week]) -> [Int: Past] {
        let numbers = Set(next.keys).union(now.keys).union(past.keys)
        return numbers.reduce(into: [:]) { past, number in
            let before = self.past(of: number)
            guard let goal = next[number] ?? before?.last.ungrown else { return }
            let start = before ?? Past(first: goal.ungrown, last: goal.ungrown)
            let rests = start.first == goal && start.last == goal
            if !rests { past[number] = start }
        }
    }

    /// Returns what a week was before another picture takes the place of this one, or nil when
    /// nothing is seen of it.
    ///
    /// When this picture still waits to set out, nobody has seen anything of it. So the way before
    /// it goes on, and the other picture waits in its place.
    private func past(of number: Int) -> Past? {
        guard part < 1, let before = past[number] else {
            return now[number].map { Past(first: $0, last: $0) }
        }
        guard part > 0 else { return before }
        return Past(first: before.mixed(lastPart), last: goal(of: number, after: before))
    }

    /// Returns what a week goes to from what it was, which is its empty line when it is not known
    /// any more.
    func goal(of number: Int, after past: Past) -> Week { now[number] ?? past.last.ungrown }

    /// Returns what is seen of a week, or nil when it is not known and has not been so lately.
    subscript(number: Int) -> Week? {
        guard part < 1, let before = past[number] else { return now[number] }
        return before.mixed(lastPart).mixed(with: goal(of: number, after: before), part)
    }
}

extension ChangingWeeks {
    /// Creates the weeks as they are in a pose.
    init(_ now: [Int: Week], after past: [Int: Past], in pose: Pose) {
        self.init(now: now, past: past, part: pose.renewal, lastPart: pose.lastRenewal)
    }
}
