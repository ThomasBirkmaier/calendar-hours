import HoursCore

/// What the home screen says without calendar access: why nothing else stands there, and the way
/// that leads to the figures.
public struct NoAccessPage: Hashable, Sendable {
    /// What is wrong beside the access, in the same place as on the home screen.
    public let notices: [Notice]
    /// Why there is no figure.
    public let cause: CauseText
    /// The way to the privacy policy and, once the access is denied while a setting is stored, to
    /// the deletion of all settings.
    ///
    /// So nobody has to give the access again to delete them.
    public let links: [TapText]

    /// Creates the page for the access that is missing, in a window or on a phone.
    init(_ missingAccess: Cause, _ settings: ShownSettings, _ facts: Facts, isInWindow: Bool) {
        notices = Notice.all(settings, facts, isAsked: false)
        cause = CauseText(missingAccess, isInWindow: isInWindow)
        let canDelete = missingAccess == .accessDenied && !settings.document.isEmpty
        links = canDelete ? [.privacyPolicy, .deletion] : [.privacyPolicy]
    }
}
