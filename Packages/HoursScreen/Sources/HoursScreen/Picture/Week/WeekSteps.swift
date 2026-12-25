/// What was known of a week and what is known of it now, each as it is at rest.
///
/// What has room in the line of the week is decided for each of these steps by itself. On the way
/// from one to the next it only comes or goes, so nothing changes its mind there.
struct WeekSteps {
    /// One of the steps.
    struct Step {
        /// The days as the strip shows them.
        let column: WeekColumn
        /// The hours of the longest week on the strip.
        let most: Double

        /// The target hours, or nil when there are none worth a mark.
        var goal: Double? {
            column.target.flatMap { $0 > Design.DayLine.leastTarget ? $0 : nil }
        }
    }

    /// The steps, the present one last.
    let all: [Step]
    /// How far the way to each of them has gone, from 0 to 1.
    ///
    /// The first one is where they begin, so its way has come to its end.
    let ways: [Double]

    /// Whether somebody starts or stops using days on site on these ways.
    var changesDaysOnSite: Bool {
        all.contains { $0.column.countsDaysOnSite != all.last?.column.countsDaysOnSite }
    }

    /// The numbers of the steps that say what is seen at rest: the present one or, while somebody
    /// starts or stops using days on site, the last one with them and the last one without them.
    var ends: [Int] {
        guard changesDaysOnSite else { return [all.count - 1] }
        return [true, false]
            .compactMap { uses in all.lastIndex { $0.column.countsDaysOnSite == uses } }
    }

    /// Returns how much is seen of something that a week at rest has or not.
    ///
    /// What only one of two steps has is there on the way between both. It comes as soon as this
    /// begins and goes at its end, so that it can come and go evenly with its room.
    ///
    /// - Parameter has: Whether each of the steps has it.
    /// - Returns: How much, from 0 to 1.
    func seen(_ has: [Bool]) -> Double {
        zip(ways, has)
            .reduce(0) { last, step in
                let next = step.1 ? 1.0 : 0
                return
                    last.mixed(with: max(last, next), step.0.part(of: Design.WeekChange.setsOut))
                    .mixed(with: next, step.0.part(of: Design.WeekChange.settled))
            }
    }
}

extension WeekSteps {
    /// Creates the only step of a week that no other reading has changed.
    init(at column: WeekColumn, most: Double) {
        self.init(all: [Step(column: column, most: most)], ways: [1])
    }
}

extension StripPicture {
    /// Returns the steps of a week in a pose, or nil when it is not known and has not been so
    /// lately.
    func steps(of week: Int, in pose: Pose) -> WeekSteps? {
        let weeks = columns(in: pose)
        let before = weeks.past[week]
        guard let goal = before.map({ weeks.goal(of: week, after: $0) }) ?? weeks.now[week] else {
            return nil
        }
        guard weeks.part < 1 else { return WeekSteps(at: goal, most: mostHours) }
        let present = WeekSteps.Step(column: goal, most: mostHours)
        // Another week that becomes the longest one changes the room of this one too.
        let past = before ?? ChangingWeeks.Past(first: goal, last: goal)
        let last = [past.first, past.last].map { WeekSteps.Step(column: $0, most: lastMostHours) }
        return WeekSteps(all: last + [present], ways: [1, weeks.lastPart, weeks.part])
    }
}
