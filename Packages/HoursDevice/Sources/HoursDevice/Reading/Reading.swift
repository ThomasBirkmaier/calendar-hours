public import Foundation
public import HoursCore

/// What the app and the widget know after a look at the calendars.
public struct Reading: Sendable {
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
    }

    /// When the calendars were read.
    public let time: Date
    /// The clock of the time zone in which the days are counted.
    public let clock: DayClock
    /// The calendars of the device, none without access.
    public let calendars: [DeviceCalendar]
    /// The calendars of the device that have a role.
    public let assignment: CalendarAssignment
    /// What the user has set, for the calendars of the device.
    public let rules: EvaluationRules
    /// The events of the days that were read, none without access.
    ///
    /// The lists of titles are made from them, so the days to read always hold those around today.
    public let events: [CalendarEvent]
    /// The evaluation, or nil without access.
    ///
    /// It leaves out the numbers that a missing calendar would make wrong. The hours of the other
    /// calendars stay.
    public let evaluation: Evaluation?
    /// Why the calendars leave numbers open, or nil when they do not.
    ///
    /// A number can still be absent without a cause, like the target hours without a weekly target.
    public let cause: Cause?
    /// Whether the app needs an update, because a later version on another device stored a setting
    /// that this version cannot read.
    ///
    /// The setting has no effect here, so the numbers can be wrong.
    public let needsUpdate: Bool

    /// The day on which the calendars were read.
    public var today: Day {
        clock.day(of: time)
    }
}

extension Reading.Cause {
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
