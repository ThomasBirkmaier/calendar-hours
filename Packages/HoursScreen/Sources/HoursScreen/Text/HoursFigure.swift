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
    public let spoken: String
    /// What a tap does.
    public let step: Step
    /// Whether what the hours are made of is open.
    public let isOpen: Bool
    /// Whether a tap does something.
    ///
    /// Where the days of the week always stand, the hours of the week have nothing to open. A tap
    /// only leads back to them while something else is open.
    public let isButton: Bool

    /// What stands behind the actual hours, or nil when they are absent: the target hours, such as
    /// “/ 36”, or where there are none the unit.
    public var behindActual: String? {
        guard actual.content != nil else { return nil }
        return target.content.map(Wording.Hours.behindActual) ?? Wording.Hours.unit
    }

    /// Creates the hours of a period.
    ///
    /// - Parameters:
    ///   - name: The name of the period.
    ///   - state: What is open.
    ///   - facts: What is known.
    ///   - formats: How the device writes numbers.
    ///   - statement: What VoiceOver says behind the hours, or nil.
    init(
        of name: PeriodName,
        _ state: OpenState,
        _ facts: Facts,
        _ formats: Formats,
        saying statement: String?,
    ) {
        let report = facts.summary(of: name.period).map(formats.report)
        actual = report.flatMap { Slot($0.actual, withheldBy: facts.cause?.ofActualHours) }
        target = report.flatMap { Slot($0.target, withheldBy: facts.cause) }
        let statements = [
            actual.spoken({ Wording.Hours.spokenActual(formats.spoken(hours: $0)) }, nothing: nil),
            target.content.map { Wording.Hours.spokenTarget(formats.spoken(hours: $0)) },
            statement,
        ]
        spoken = Wording.sentence(name.spoken, statements)
        step = .tap(.hours(name.period.unit))
        isOpen = state.open == .hours(name.period.unit)
        isButton = !(state.daysStand && name.period.unit == .week && isOpen)
    }
}
