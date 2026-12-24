import HoursCore
import HoursDevice
import HoursScreen

/// What the model holds at one moment, so that the day and the figures change together.
struct News {
    /// The day of today.
    let today: Day
    /// What is known of the calendars.
    let facts: Facts
    /// The days that the newest reading knows.
    private let days: [ClosedRange<Day>]

    /// The weeks of the reading by their numbers.
    var columns: [Int: WeekColumn] {
        let weeks = Set(
            days.flatMap { days in
                Weeks.number(of: days.lowerBound)...Weeks.number(of: days.upperBound)
            }
        )
        let found = weeks.compactMap { number in
            WeekColumn(Weeks.week(number), facts).map { (number, $0) }
        }
        return Dictionary(uniqueKeysWithValues: found)
    }

    @MainActor
    init(of model: HoursModel, _ settings: SettingsDocument) {
        today = model.moment.today
        facts = Facts(model.reading, by: settings, at: model.moment)
        days = model.reading?.snapshot.days ?? []
    }
}
