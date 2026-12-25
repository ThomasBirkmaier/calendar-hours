import HoursCore
import HoursDevice
import HoursScreen

/// What the model holds at one moment, so that the day and the figures change together.
struct News {
    /// The day of today.
    let today: Day
    /// What is known of the calendars.
    let facts: Facts

    @MainActor
    init(of model: HoursModel, _ settings: SettingsDocument) {
        today = model.moment.today
        facts = Facts(model.reading, by: settings, at: model.moment)
    }
}
