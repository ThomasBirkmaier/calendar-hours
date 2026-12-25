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
    /// The weeks that have changed, as they were before.
    let past: [Int: Past]
    /// How far they have gone, from 0 to 1.
    let part: Double
    /// How far they have gone on the way before.
    let lastPart: Double

    /// Returns what was seen of all weeks that another reading changes.
    ///
    /// One that has not been read before grows from its line.
    func past(before next: [Int: Week]) -> [Int: Past] {
        next.reduce(into: [:]) { past, week in
            let ungrown = week.value.ungrown
            let before = self.past(of: week.key) ?? Past(first: ungrown, last: ungrown)
            let rests = before.first == week.value && before.last == week.value
            if !rests { past[week.key] = before }
        }
    }

    /// Returns what a week was before another picture takes the place of this one, or nil when it
    /// has not been read.
    ///
    /// When this picture still waits to set out, nobody has seen anything of it. So the way before
    /// it goes on, and the other picture waits in its place.
    private func past(of number: Int) -> Past? {
        guard let week = now[number] else { return nil }
        guard part < 1, let before = past[number] else { return Past(first: week, last: week) }
        return part > 0 ? Past(first: before.mixed(lastPart), last: week) : before
    }

    /// Returns whether a week is on its way to what it is now or waits for it.
    func changes(_ number: Int) -> Bool { part < 1 && past[number] != nil }

    /// Returns what is seen of a week, or nil when it has not been read.
    subscript(number: Int) -> Week? {
        guard let week = now[number], part < 1, let before = past[number] else {
            return now[number]
        }
        return before.mixed(lastPart).mixed(with: week, part)
    }
}

extension ChangingWeeks {
    /// Creates the weeks as they are in a pose.
    init(_ now: [Int: Week], after past: [Int: Past], in pose: Pose) {
        self.init(now: now, past: past, part: pose.renewal, lastPart: pose.lastRenewal)
    }
}
