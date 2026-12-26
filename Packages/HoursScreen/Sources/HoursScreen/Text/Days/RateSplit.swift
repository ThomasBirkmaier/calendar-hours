import HoursCore

/// The days that an attendance rate is made of, such as “12 on site, 9 home, 1 off”.
///
/// It stands beside the rates of the week, the month and the year as long as one of them is seen
/// open.
public struct RateSplit: Hashable, Sendable {
    /// The days of each kind.
    public let text: Slot<String>
    /// A shorter form of the same for a narrow row, such as “12 site, 9 home, 1 off”.
    public let shortText: Slot<String>
    /// The days that count as on site and all of them, such as “13 of 22 days”.
    ///
    /// It is for a year beside large text, where the short form would be smaller than 11 points.
    public let shortestText: Slot<String>
    /// The sentence that VoiceOver speaks.
    public let spoken: String

    /// Creates the split of the rate of a period with a name, or nil while no rate is open.
    init?(of name: PeriodName, _ state: OpenState, _ facts: Facts, _ formats: Formats) {
        guard state.showsRates else { return nil }
        let kinds = facts.records(of: name.period.days, for: .attendance)
            .map { $0.compactMap(\.attendance) }
        let noDays = facts.noDays(in: name.period)
        let split = { (onSite: String) in
            kinds.map { $0.isEmpty ? noDays : Self.text($0, onSite: onSite, formats) }
        }
        text = split(DayRecord.Attendance.onSite.name)
        shortText = split(Wording.Days.shortOnSite)
        shortestText = kinds.map { $0.isEmpty ? noDays : Self.sum($0, formats) }
        let statement = text.spoken({ $0.lowercased() }, nothing: nil)
        spoken = Wording.sentence(name.spoken, [statement])
    }

    /// Returns how many days there are of each kind, without the kinds that have none.
    private static func text(
        _ kinds: [DayRecord.Attendance],
        onSite: String,
        _ formats: Formats,
    ) -> String {
        let counts = DayRecord.Attendance.inOrder
            .compactMap { kind in
                let count = kinds.count { $0 == kind }
                let name = kind == .onSite ? onSite : kind.name
                return count == 0 ? nil : Wording.Days.count(formats.dates.number(count), name)
            }
        return Wording.joined(counts)
    }

    /// Returns how many days are no days at home, of all of them.
    private static func sum(_ kinds: [DayRecord.Attendance], _ formats: Formats) -> String {
        let attended = formats.dates.number(kinds.count { $0 != .atHome })
        return Wording.Days.part(attended, of: formats.count(kinds.count, Wording.Days.counted))
    }
}
