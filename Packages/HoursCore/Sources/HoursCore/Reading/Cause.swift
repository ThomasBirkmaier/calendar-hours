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

    /// The part of the cause that leaves the actual hours open, or nil when they are known.
    ///
    /// They need every work calendar, but no other one. The target hours and the attendance rate
    /// need all calendars with a role, because each of them can make days off.
    public var ofActualHours: Self? {
        guard case .missingCalendars(let calendars) = self else { return self }
        let work = calendars.filter { $0.value == .work }
        return work.isEmpty ? nil : .missingCalendars(work)
    }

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
