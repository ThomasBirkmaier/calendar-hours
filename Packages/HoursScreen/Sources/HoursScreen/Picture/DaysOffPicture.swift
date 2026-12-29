import HoursCore

/// Draws the days off for one reason above their weeks, while the sentence about them is read.
///
/// Each is a dot where its hours would stand: in the room between the target of its week and that
/// of a full one. So a holiday is a dot above a lower week, and a vacation is a column of dots in a
/// gap.
struct DaysOffPicture {
    let columns: ChangingWeeks<WeekColumn>
    let scale: StripScale
    let light: Light

    /// Returns the dots of a week, or nothing where the strip shows days and not hours.
    func marks(of number: Int) -> [Mark] {
        guard !light.daysOff.isEmpty, scale.share < 1, let column = columns[number],
            let target = column.target, let fullTarget = column.fullTarget
        else { return [] }
        let day = scale.height(of: fullTarget / Double(Design.Open.workingDays))
        let radius = (scale.width * Design.Light.dot).clamped(to: Design.Light.dots)
        var level = scale.base - scale.height(of: max(target, column.hours))
        return column.days.compactMap { entry in
            // One that comes or goes makes room for itself among the others.
            let part = entry.look.dot * entry.look.off
            guard let reason = entry.reason, part > 0 else { return nil }
            level -= day * part
            let middle = Spot(left: scale.middle(of: number), top: level + (day * part).half)
            return Mark(
                form: .dot(Mark.Dot(middle: middle, radius: radius, outline: nil)),
                tone: .ink,
                opacity: part * (light.daysOff[reason] ?? 0) * (1 - scale.share),
            )
        }
    }
}
