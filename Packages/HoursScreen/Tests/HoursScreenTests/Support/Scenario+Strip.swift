import Foundation
import HoursCore

@testable import HoursScreen

extension Scenario {
    /// The picture of the strip.
    var picture: StripPicture { StripPicture(facts, .british) }

    /// Returns where the weeks lie once something is open and everything rests, by default at
    /// today.
    func scale(_ open: Place.Open?, at day: Day? = nil) -> StripScale {
        let read = day ?? today
        return StripScale(.resting(open, on: read), telling: read)
    }

    /// Returns what stands below the weeks of a month while it frames them.
    func textsOfWeeks(_ open: Place.Open, at day: Day) -> [String?] {
        let scale = scale(open, at: day)
        let labels = picture.labels(on: scale).compactMap(\.label)
        return Weeks.touching(Period(.month, containing: day))
            .map { week in
                labels.first { scale.week(at: $0.room.middle) == week }?.texts.first
            }
    }

    /// Returns the figures above the names of the months while a year is on show.
    func textsOfMonths(_ open: Place.Open, at day: Day) -> [String?] {
        picture.runner(on: scale(open, at: day)).months.map { $0.figure?.label?.texts.first }
    }
}

extension Facts {
    /// Returns what is known on a day before the first reading, by default for somebody who uses
    /// days on site.
    static func none(on day: Day, _ settings: SettingsDocument = .withCommute) -> Self {
        let clock = DayClock(timeZone: .current)
        let moment = Moment(at: clock.start(of: day), clock: clock, access: .granted)
        return Self(nil, by: settings, at: moment)
    }
}

extension StripPicture {
    /// Creates the picture of some weeks on a day, without any figure below them.
    init(_ columns: [Int: WeekColumn], today: Day) {
        let facts = Facts.none(on: today)
        self.init(columns, CalendarWeeks([], facts), facts, .british)
    }

    /// Returns the dates and hours in all weeks that are seen and below them, from left to right.
    func labels(on scale: StripScale) -> [Mark] {
        [false, true].flatMap { labels(on: scale, isOnGlass: $0) }
            .sorted { ($0.label?.room.left ?? 0) < ($1.label?.room.left ?? 0) }
    }
}
