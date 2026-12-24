import HoursCore

extension Facts {
    /// Returns how many further days on site a month needs to reach the goal.
    ///
    /// There is nothing to reach without a goal, in a past month and in one without a day that
    /// counts.
    func remainingDays(in month: Month) -> Slot<Int> {
        guard let goal = reading.content?.daysOnSite?.goal else {
            return reading.flatMap { _ in .nothing }
        }
        return summary(of: Period(.month, containing: month.first))
            .flatMap { _ in evaluation }
            .flatMap { evaluation in
                let days = evaluation.remainingDays(in: month, goal: goal, today: moment.today)
                return Slot(days, withheldBy: cause)
            }
    }
}
