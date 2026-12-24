import HoursCore

/// The attendance rate of a period, such as “60 %”.
public struct ShareFigure: Hashable, Sendable {
    /// The rate with its sign.
    public let percent: Slot<String>
    /// How far the line of the rate is filled, from 0 to 1.
    public let part: Double
    /// The sentence that VoiceOver speaks.
    public private(set) var spoken: String
    /// What a tap does.
    public let step: Step

    /// Creates the attendance rate of a period with a name.
    init(of period: Period, _ name: PeriodName, _ facts: Facts, _ formats: Formats) {
        let summary = facts.summary(of: period)
        let number = summary.map(formats.report)
            .flatMap { Slot($0.attendance, withheldBy: facts.cause) }
        percent = number.map(Wording.Share.percent)
        part = summary.content?.attendance.map(Self.part) ?? 0
        let statement = number.spoken(Wording.Share.spoken, nothing: Wording.Share.spokenNothing)
        spoken = Wording.sentence(name.spoken, [statement])
        step = .tap(.attendance(period.unit))
    }

    /// Returns a rate as a part of 1.
    private static func part(_ rate: AttendanceRate) -> Double {
        Double(rate.attendanceDays) / Double(rate.recordedDays)
    }

    /// Returns the figure whose sentence goes on with a statement, if there is one.
    func saying(_ statement: String?) -> Self {
        var figure = self
        figure.spoken = Wording.joined([spoken, statement])
        return figure
    }
}
