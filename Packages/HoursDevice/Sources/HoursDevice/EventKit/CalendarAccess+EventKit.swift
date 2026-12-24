import EventKit
import HoursCore

extension CalendarAccess {
    /// Creates the access from what the system says.
    ///
    /// - Parameters:
    ///   - status: The access that the system reports.
    ///   - isRefused: Whether the system has asked for full access and did not get it.
    init(_ status: EKAuthorizationStatus, isRefused: Bool) {
        self =
            switch status {
            case .fullAccess: .granted
            case .notDetermined: .undecided
            case .writeOnly: isRefused ? .denied : .undecided
            case .denied, .restricted: .denied
            @unknown default: .denied
            }
    }
}
