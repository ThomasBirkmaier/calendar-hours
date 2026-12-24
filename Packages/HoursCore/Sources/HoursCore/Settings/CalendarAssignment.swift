/// The calendars of this device that have a role in the settings.
public struct CalendarAssignment: Hashable, Sendable {
    /// The calendars of the device with their roles.
    public let roles: [CalendarID: CalendarRole]
    /// The calendars that have a role but are missing on the device.
    public let missing: Set<CalendarDescription>

    /// Finds the calendars of the settings among the calendars of the device.
    ///
    /// A calendar matches by its title and account. When the account has another title on this
    /// device, the title of the calendar decides, if only one calendar of the device has it.
    public init(_ settings: SettingsDocument, calendars: [DeviceCalendar]) {
        let assigned = settings.assignedCalendars
        let found = assigned.keys.map { ($0, Self.find($0, in: calendars)?.id) }
        missing = Set(found.filter { $0.1 == nil }.map(\.0))
        roles = found.reduce(into: [:]) { roles, match in
            if let id = match.1 { roles[id] = assigned[match.0] }
        }
    }

    private static func find(
        _ description: CalendarDescription,
        in calendars: [DeviceCalendar],
    ) -> DeviceCalendar? {
        let sameTitle = calendars.filter { $0.description.title == description.title }
        let exact = sameTitle.first { $0.description.account == description.account }
        return exact ?? (sameTitle.count == 1 ? sameTitle.first : nil)
    }

    /// Returns the calendars that have a role.
    public func calendars(for role: CalendarRole) -> Set<CalendarID> {
        Set(roles.filter { $0.value == role }.keys)
    }
}
