import HoursCore
import HoursDevice
import HoursScreen

/// What the model holds at one moment, so that the day and the figures change together.
struct News {
    /// The day, the time zone and the access.
    let moment: Moment
    /// The newest reading, or nil when it no longer counts.
    private let reading: Reading?

    /// The weeks of the reading by their numbers.
    var columns: [Int: WeekColumn] {
        guard let reading, let evaluation = reading.evaluation else { return [:] }
        let weeks = Set(
            reading.snapshot.days.flatMap { days in
                Weeks.number(of: days.lowerBound)...Weeks.number(of: days.upperBound)
            }
        )
        let found = weeks.compactMap { number in
            WeekColumn(Weeks.week(number), in: evaluation, today: moment.today)
                .map { (number, $0) }
        }
        return Dictionary(uniqueKeysWithValues: found)
    }

    @MainActor
    init(of model: HoursModel) {
        moment = model.moment
        reading = model.reading.flatMap { model.moment.confirms($0) ? $0 : nil }
    }
}
