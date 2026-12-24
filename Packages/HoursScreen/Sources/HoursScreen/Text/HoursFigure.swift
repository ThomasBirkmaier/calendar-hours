import HoursCore

/// The actual hours and the target hours of a period, such as “37.5 / 36”.
///
/// They are tapped and spoken as one, because both open the same.
public struct HoursFigure: Hashable, Sendable {
    /// The actual hours, such as “37.5”.
    public let actual: Slot<String>
    /// The target hours, such as “36”.
    public let target: Slot<String>
    /// The sentence that VoiceOver speaks.
    public private(set) var spoken: String
    /// What a tap does.
    public let step: Step

    /// What stands behind the actual hours, or nil when they are absent: the target hours, such as
    /// “/ 36”, or where there are none the unit.
    public var behindActual: String? {
        guard actual.content != nil else { return nil }
        return target.content.map(Wording.Hours.behindActual) ?? Wording.Hours.unit
    }

    /// Creates the hours of a period with a name.
    init(of period: Period, _ name: PeriodName, _ facts: Facts, _ formats: Formats) {
        let report = facts.summary(of: period).map(formats.report)
        actual = report.flatMap { Slot($0.actual, withheldBy: facts.cause?.ofActualHours) }
        target = report.flatMap { Slot($0.target, withheldBy: facts.cause) }
        let statements = [
            actual.spoken({ Wording.Hours.spokenActual(formats.spoken(hours: $0)) }, nothing: nil),
            target.content.map { Wording.Hours.spokenTarget(formats.spoken(hours: $0)) },
        ]
        spoken = Wording.sentence(name.spoken, statements)
        step = .tap(.hours(period.unit))
    }

    /// Returns the figure whose sentence goes on with a statement, if there is one.
    func saying(_ statement: String?) -> Self {
        var figure = self
        figure.spoken = Wording.joined([spoken, statement])
        return figure
    }
}
