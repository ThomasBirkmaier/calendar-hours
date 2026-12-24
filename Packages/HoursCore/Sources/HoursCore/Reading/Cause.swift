/// Why the calendars leave numbers open.
public enum Cause: Hashable, Sendable {
    /// The app may not read the calendars yet and should ask for it.
    case accessUndecided
    /// The app may not read the calendars and cannot ask for it.
    ///
    /// In a widget it also stands for an access that nobody has decided yet.
    case accessDenied
    /// No calendar has the role work.
    case noWorkCalendar
    /// Calendars have a role but are not on this device.
    case missingCalendars([CalendarDescription: CalendarRole])

    /// Creates the cause of a missing access, or nil when it is granted.
    init?(_ access: CalendarAccess) {
        switch access {
        case .undecided: self = .accessUndecided
        case .denied: self = .accessDenied
        case .granted: return nil
        }
    }

    /// Creates the cause that lies in the choice of the calendars, or nil when they are all there.
    init?(_ assignment: CalendarAssignment) {
        if !assignment.hasChosenWork {
            self = .noWorkCalendar
        } else if !assignment.missing.isEmpty {
            self = .missingCalendars(assignment.missing)
        } else {
            return nil
        }
    }
}
