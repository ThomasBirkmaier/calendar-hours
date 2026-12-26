/// What a tap on some words asks for.
///
/// Whoever shows them hands it on and decides nothing. A figure or a day always leads to a place on
/// the screen and a choice always changes a setting, so these hold a `Step` or a `SettingsChange`
/// alone.
public enum Tap: Hashable, Sendable {
    /// Does a step on the screen.
    case step(Step)
    /// Changes what is set.
    case change(SettingsChange)
    /// Sets what the app has proposed at the first start and closes the settings.
    case start(SettingsChange)
    /// Lets the system ask for the calendar access.
    case accessQuestion
    /// Opens the calendar access of the app in the system settings.
    case systemSettings
    /// Opens the page that says what the app stores, in the browser.
    case privacyPolicy
    /// Asks whether all settings are to be deleted, and changes nothing yet.
    case deletionQuestion
}
