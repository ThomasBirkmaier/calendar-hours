import HoursCore

extension Facts {
    /// Returns how many further days on site a month needs to reach a goal.
    ///
    /// There is nothing to reach in a past month and in one without a day that counts.
    func remainingDays(until goal: OnSiteGoal, in month: Month) -> Slot<Int> {
        summary(of: Period(.month, containing: month.first))
            .flatMap { _ in evaluation }
            .flatMap { evaluation in
                let days = evaluation.remainingDays(in: month, goal: goal, today: moment.today)
                return Slot(days, withheldBy: cause)
            }
    }
}
