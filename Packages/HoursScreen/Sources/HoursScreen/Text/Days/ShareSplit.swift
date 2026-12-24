public import HoursCore

/// The days that an attendance rate is made of, such as “12 on site, 9 home, 1 off”.
///
/// It stands beside the rates of the week, the month and the year as long as one of them is open.
public struct ShareSplit: Hashable, Sendable {
    /// The days of each kind.
    public let text: Slot<String>
    /// A shorter form of the same for a narrow row, such as “12 site, 9 home, 1 off”.
    public let shortText: Slot<String>
    /// The sentence that VoiceOver speaks.
    public let spoken: String

    /// Creates the split of a period.
    public init(of period: Period, _ facts: Facts, _ formats: Formats) {
        let kinds = facts.certainRecords(of: period.days).map { $0.compactMap(\.attendance) }
        text = kinds.map { Self.text($0, onSite: Wording.Share.title, formats) }
        shortText = kinds.map { Self.text($0, onSite: Wording.Days.shortOnSite, formats) }
        let name = PeriodName(period, today: facts.moment.today, format: formats.dates)
        let statement = text.spoken(\.self, nothing: nil)
        spoken = Wording.sentence(name.spoken, [statement].compactMap(\.self))
    }

    /// Returns how many days there are of each kind, without the kinds that have none.
    private static func text(
        _ kinds: [DayRecord.Attendance],
        onSite: String,
        _ formats: Formats,
    ) -> String {
        guard !kinds.isEmpty else { return Wording.Days.noDays }
        let names = [
            (DayRecord.Attendance.onSite, onSite), (.atHome, Wording.Days.home),
            (.dayOff, Wording.Days.off),
        ]
        let counts = names.compactMap { kind, name in
            let count = kinds.count { $0 == kind }
            return count == 0 ? nil : Wording.Days.count(formats.dates.number(count), name)
        }
        return Wording.Days.split(counts)
    }
}
