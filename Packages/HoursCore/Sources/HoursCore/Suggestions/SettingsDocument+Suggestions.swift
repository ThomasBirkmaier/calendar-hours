extension SettingsDocument {
    private static let roleWords: [CalendarRole: Set<String>] = [
        .work: ["work", "job", "arbeit"],
        .vacation: ["vacation", "urlaub"],
        .holidays: ["holidays", "feiertage"],
    ]
    private static let commuteWords: Set<String> = [
        "commute", "train", "pendeln", "fahrt", "anfahrt", "heimfahrt", "zug", "arbeitsweg",
    ]

    /// Returns the roles that the names of the calendars speak for.
    ///
    /// Nothing is suggested once a calendar has a role. A suggestion counts only after the user has
    /// confirmed it, which sets the role.
    public func suggestedRoles(for calendars: [DeviceCalendar]) -> [CalendarID: CalendarRole] {
        guard assignedCalendars.isEmpty else { return [:] }
        return calendars.reduce(into: [:]) { suggested, calendar in
            let words = Words(of: calendar.description.title)
            let roles = Self.roleWords.filter { words.contain(anyOf: $0.value) }.keys
            suggested[calendar.id] = roles.count == 1 ? roles.first : nil
        }
    }

    /// Returns those of the titles that speak for a commute.
    ///
    /// Nothing is suggested once a commute title is selected. A suggestion counts only after the
    /// user has confirmed it, which selects the title.
    public func suggestedCommutes(among options: [TitleOption]) -> [TitleOption] {
        guard titles(in: .commute).isEmpty else { return [] }
        return options.filter { Words(of: $0.title.text).contain(anyOf: Self.commuteWords) }
    }
}
