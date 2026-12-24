import HoursCore

/// The weekly targets, each with the month from which it applies.
public struct TargetsPage: Hashable, Sendable {
    /// What a first target asks for until the person changes it.
    private static let usualHours = 40

    /// The targets, the earliest one first.
    public let rows: [TargetRow]
    /// Adds a target after the last one.
    public let addition: TapText

    /// Creates the page.
    ///
    /// The first target applies from January, so that the whole year has its target hours. Another
    /// one starts with the next month, because a change is mostly known before it applies.
    ///
    /// - Parameters:
    ///   - settings: What is set.
    ///   - facts: What is known.
    ///   - formats: How the device writes numbers and dates.
    init(_ settings: SettingsDocument, _ facts: Facts, _ formats: Formats) {
        let targets = settings.weeklyTargets.byStartMonth.sorted { $0.key < $1.key }
        let thisMonth = facts.moment.today.month
        let months = targets.map(\.key)
        rows = targets.enumerated()
            .map { position, target in TargetRow(at: position, in: months, target.value, formats) }
        addition =
            if let (month, target) = targets.last {
                Self.addition(
                    Wording.Targets.addChange,
                    target,
                    from: max(month, thisMonth).advanced(by: 1),
                )
            } else {
                Self.addition(
                    Wording.Targets.setTarget,
                    .hours(Self.usualHours),
                    from: Month(1, of: thisMonth.year),
                )
            }
    }

    private static func addition(
        _ words: String,
        _ target: Duration,
        from month: Month,
    ) -> TapText {
        TapText(words, .change(.target(TargetChange(target: target, month: month))))
    }
}
