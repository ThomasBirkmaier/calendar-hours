/// Names one single setting, so that each one is stored and merged on its own.
///
/// The parts are plain texts. A version of the app that does not know a kind of setting still keeps
/// it and hands it on.
struct SettingKey: Codable, Hashable, Sendable {
    private enum Kind: String {
        case goal
        case other
        case role
        case target
    }

    /// The kind of the titles of commutes, which the first version had.
    ///
    /// No other setting may ever use it: the first version would take it for a title.
    private static let commuteTitle = "commute"

    /// The on-site goal.
    static let onSiteGoal = Self(.goal)

    private static let years = 1...9_999
    private static let monthsInYear = 1...Month.countInYear

    private let kind: String
    private let names: [String]

    /// Whether this version no longer has such a setting.
    var isRetired: Bool { kind == Self.commuteTitle }

    /// The calendar whose role the setting holds, or nil for another kind of setting.
    var calendar: CalendarDescription? {
        pair(of: .role).map(CalendarDescription.init)
    }

    /// The calendar that the setting leaves out or shows again, or nil for another kind of setting.
    var leftOutCalendar: CalendarDescription? {
        pair(of: .other).map(CalendarDescription.init)
    }

    /// The start month whose weekly target the setting holds, or nil for another kind of setting.
    var startMonth: Month? {
        guard let numbers = pair(of: .target),
            let year = Int(numbers.0), let month = Int(numbers.1),
            Self.years.contains(year), Self.monthsInYear.contains(month)
        else { return nil }
        return Month(month, of: year)
    }

    init(roleOf calendar: CalendarDescription) {
        self.init(.role, calendar.title, calendar.account)
    }

    init(leavingOut calendar: CalendarDescription) {
        self.init(.other, calendar.title, calendar.account)
    }

    init(targetFrom month: Month) {
        self.init(.target, String(month.year), String(month.numberInYear))
    }

    init(_ title: EventTitle, in list: TitleList) {
        kind = list.rawValue
        names = [title.meaning.key]
    }

    private init(_ kind: Kind, _ names: String...) {
        self.kind = kind.rawValue
        self.names = names
    }

    /// Returns whether the setting selects a title for a list.
    func isTitle(in list: TitleList) -> Bool {
        kind == list.rawValue
    }

    /// Returns both names of a setting of a kind, or nil when it is of another kind.
    private func pair(of kind: Kind) -> (String, String)? {
        guard self.kind == kind.rawValue, let first = names.first, let last = names.dropFirst().last
        else { return nil }
        return (first, last)
    }
}

extension SettingKey: Comparable {
    static func < (left: Self, right: Self) -> Bool {
        (left.kind, left.names.joined(separator: "\n"))
            < (right.kind, right.names.joined(separator: "\n"))
    }
}
