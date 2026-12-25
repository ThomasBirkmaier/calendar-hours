import HoursCore

/// The attendance rate of a period, such as “60%”.
public struct RateFigure: Hashable, Sendable {
    /// The rate with its sign.
    public let percent: Slot<String>
    /// How far the line of the rate is filled, from 0 to 1.
    ///
    /// The digits of the rate roll by its value.
    public let part: Double
    /// The sentence that VoiceOver speaks.
    public let spoken: String
    /// What a tap does.
    public let step: Step
    /// Whether the days behind the rate are open.
    public let isOpen: Bool

    /// Creates the attendance rate of a period.
    ///
    /// - Parameters:
    ///   - name: The name of the period.
    ///   - state: What is open.
    ///   - facts: What is known.
    ///   - formats: How the device writes numbers.
    ///   - statement: What VoiceOver says behind the rate, or nil.
    init(
        of name: PeriodName,
        _ state: OpenState,
        _ facts: Facts,
        _ formats: Formats,
        saying statement: String?,
    ) {
        let summary = facts.summary(of: name.period)
        let known = summary.flatMap { Slot($0.attendance, withheldBy: facts.cause) }
        percent = known.map { formats.percent($0.percent) }
        part = known.content.map(Self.part) ?? 0
        let rate = known.spoken(
            { Wording.Rate.spoken(formats.dates.number($0.percent)) },
            nothing: facts.noDays(in: name.period).lowercased(),
        )
        spoken = Wording.sentence(name.spoken, [rate, statement])
        step = .tap(.attendance(name.period.unit))
        isOpen = state.open == .attendance(name.period.unit)
    }

    /// Returns a rate as a part of 1.
    private static func part(_ rate: AttendanceRate) -> Double {
        Double(rate.attendanceDays) / Double(rate.recordedDays)
    }
}
