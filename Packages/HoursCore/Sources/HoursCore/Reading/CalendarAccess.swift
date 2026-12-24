/// Whether the app may read the events of the device.
public enum CalendarAccess: Sendable {
    /// The app may not read the events yet and should ask for it.
    ///
    /// An access that only allows adding events belongs here until the app has asked in vain.
    case undecided
    /// The app may read all events.
    case granted
    /// The app may not read events and cannot ask for it.
    ///
    /// The user has denied it, or a restriction of the device forbids it, which the user may not
    /// be able to change. In a widget it also stands for an access that nobody has decided yet, as
    /// only the app can ask. So a widget leads to the app, and the app to the system settings.
    case denied
}
