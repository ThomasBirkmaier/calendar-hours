extension SettingsDocument {
    private static let roleWords: [CalendarRole: Set<String>] = [
        .work: ["work", "job", "arbeit"],
        .vacation: ["vacation", "urlaub"],
        .holidays: ["holidays", "feiertage"],
        .commute: ["commute", "commutes", "commuting", "pendeln", "arbeitsweg"],
    ]
    /// Words that speak for work only when a name holds nothing else.
    ///
    /// They wait until no other word has found a calendar for work, because beside “Work” one
    /// called “Office” can be that of a team.
    private static let workNames: Set<String> = ["office", "business", "büro", "beruflich"]

    /// Returns the roles that the names of the calendars speak for.
    ///
    /// Nothing is suggested once the user has given a calendar a role, even if none has one any
    /// more: whoever takes the last one away does not want it back. A suggestion counts only after
    /// the user has confirmed it, which sets the role.
    public func suggestedRoles(for calendars: [DeviceCalendar]) -> [CalendarID: CalendarRole] {
        guard decidedCalendars.isEmpty else { return [:] }
        let names = calendars.map { (id: $0.id, words: Words(of: $0.description.title)) }
        var suggested = names.reduce(into: [CalendarID: CalendarRole]()) { suggested, name in
            let roles = Self.roleWords.filter { name.words.contain(anyOf: $0.value) }.keys
            suggested[name.id] = roles.count == 1 ? roles.first : nil
        }
        guard !suggested.values.contains(.work) else { return suggested }
        for name in names where name.words.consist(onlyOf: Self.workNames) {
            suggested[name.id] = .work
        }
        return suggested
    }
}
