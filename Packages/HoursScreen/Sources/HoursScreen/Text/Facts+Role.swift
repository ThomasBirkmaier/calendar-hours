import HoursCore

extension Facts {
    /// Returns whether a calendar of the device has a role, as the reading knows it.
    func hasRole(_ calendar: CalendarID) -> Bool {
        reading.content?.assignment.roles[calendar] != nil
    }
}
