public import HoursCore

/// The actual hours and the target hours of a period, such as “37.5 / 36”.
///
/// They are tapped and spoken as one, because both open the same.
public struct HoursFigure: Hashable, Sendable {
    /// The length of the period that they belong to.
    public let unit: Period.Unit
    /// The actual hours, such as “37.5”, or nothing for a period that is off as a whole.
    public let actual: Slot<String>
    /// The target hours, such as “36”, or nothing as well.
    public let target: Slot<String>
    /// The actual hours as a number, by whose value the digits roll, or nil while they are absent.
    ///
    /// It is zero for a period that is off as a whole.
    public let actualNumber: Double?
    /// The target hours as a number, or nil while they are absent.
    public let targetNumber: Double?
    /// The time with the commute, such as “42 with commute”, or nil as long as nothing is seen of
    /// the open hours and for a period without a commute.
    ///
    /// Where the days of the week always stand, that of the week stands with them.
    ///
    /// It opens nothing and is compared with nothing, because a commute is no work.
    public let withCommute: String?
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

    /// What stands in the place of the actual hours: the hours, “Off”, a dash while a cause
    /// withholds them, or nil as long as they are on their way.
    ///
    /// Only hours keep their place like this. A withheld attendance rate goes with its title.
    public var text: String? {
        switch actual {
        case .known(let hours): hours
        case .nothing: Wording.Hours.off
        case .waiting: nil
        case .withheld: Wording.noFigure
        }
    }

    /// Whether it is certain that nobody worked, so that the figure steps back.
    public var isZero: Bool { actualNumber == 0 }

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
        unit = name.period.unit
        let summary = facts.summary(of: name.period)
        let shown = facts.isOff(name.period) ? .nothing : summary
        let (cause, hours) = (facts.cause, formats.hours.hours)
        actual = shown.flatMap { Slot($0.actual.map(hours), withheldBy: cause?.of(.actualHours)) }
        target = shown.flatMap { Slot($0.target.map(hours), withheldBy: cause?.of(.targetHours)) }
        actualNumber = summary.content?.actual.map { $0 / .hours(1) }
        targetNumber = shown.content?.target.map { $0 / .hours(1) }
        let whole =
            state.openHours.contains(unit)
            ? shown.content?.withCommute.map(hours) : nil
        withCommute = whole.map(Wording.Hours.withCommute)
        isOpen = state.open == .hours(unit)
        let standsHere = state.daysStand && unit == .week
        let statements = [
            actual.spoken(
                { Wording.Hours.spokenActual(formats.spoken(hours: $0)) },
                nothing: Wording.Hours.spokenOff,
            ),
            isOpen || standsHere
                ? whole.map { Wording.Hours.spokenWithCommute(formats.spoken(hours: $0)) } : nil,
            target.content.map { Wording.Hours.spokenTarget(formats.spoken(hours: $0)) },
            statement,
        ]
        spoken = Wording.sentence(name.spoken, statements)
        step = state.step(to: .hours(unit))
        isButton = !(standsHere && isOpen)
    }
}
