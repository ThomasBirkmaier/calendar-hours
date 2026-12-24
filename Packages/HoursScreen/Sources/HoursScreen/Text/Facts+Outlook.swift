import HoursCore

extension Facts {
    /// Returns how a month can still reach the on-site goal.
    ///
    /// There is nothing to reach without a goal, in a past month and in one without a day that
    /// counts.
    func outlook(of month: Month) -> Slot<GoalOutlook> {
        guard let goal = reading.content?.goal else { return reading.flatMap { _ in .nothing } }
        return summary(of: Period(.month, containing: month.first))
            .flatMap { _ in evaluation }
            .flatMap { evaluation in
                let outlook = evaluation.outlook(of: month, goal: goal, today: moment.today)
                return Slot(outlook, withheldBy: cause)
            }
    }
}
