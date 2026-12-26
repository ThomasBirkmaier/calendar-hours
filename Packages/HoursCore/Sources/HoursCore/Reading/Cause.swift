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

    /// Returns the part of the cause that withholds a figure, or nil when the figure is certain.
    ///
    /// Without the access or a work calendar there is none. A missing calendar withholds only the
    /// figures that need its role.
    public func of(_ figure: Figure) -> Self? {
        guard case .missingCalendars(let calendars) = self else { return self }
        let needed = calendars.filter { figure.roles.contains($0.value) }
        return needed.isEmpty ? nil : .missingCalendars(needed)
    }
}
