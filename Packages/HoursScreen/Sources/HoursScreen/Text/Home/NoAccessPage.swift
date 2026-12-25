import HoursCore

/// What the home screen says without calendar access: why nothing else stands there, and the way
/// that leads to the figures.
public struct NoAccessPage: Hashable, Sendable {
    /// What is wrong beside the access, in the same place as on the home screen.
    public let notices: [Notice]
    /// Why there is no figure.
    public let cause: CauseText

    /// Creates the page for the access that is missing.
    init(_ missingAccess: Cause, _ settings: ShownSettings, _ facts: Facts) {
        notices = Notice.all(settings, facts, isInSettings: false)
        cause = CauseText(missingAccess)
    }
}
