/// Whether the app may read the events of the device.
public enum CalendarAccess: Sendable {
    /// The app may not read the events yet and should ask for it.
    ///
    /// An access that only allows adding events belongs here until the app has asked in vain.
    case undecided
    /// The app may read all events.
    case granted
    /// The app may not read events, and only the system settings can change that.
    case denied
}
