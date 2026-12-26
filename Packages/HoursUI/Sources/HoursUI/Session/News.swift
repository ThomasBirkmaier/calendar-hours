import HoursCore
import HoursDevice
import HoursScreen

/// What the model holds at one moment, so that the day and the figures change together.
struct News {
    /// What is true right now, such as the day of today.
    private(set) var moment: Moment

    private let reading: Reading?
    private let use: CalendarUse?
    private let settings: SettingsDocument

    /// What is known of the calendars.
    var facts: Facts { Facts(reading, by: settings, at: moment, use: use) }

    @MainActor
    init(of model: HoursModel) {
        moment = model.moment
        reading = model.reading
        use = model.use
        settings = model.document
    }

    /// Lets the same reading count at the moment of newer news, if it still does then.
    mutating func go(on newer: Self) {
        moment = newer.moment
    }
}
