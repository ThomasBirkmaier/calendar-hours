import Foundation

extension Evaluation {
    /// Returns the title of a calendar without what does not count in the alphabet: capital
    /// letters and accents.
    private static func sortedTitle(of calendar: DeviceCalendar) -> String {
        calendar.description.title
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
    }

    /// Returns the calendars without a role that are named beside a week, in their order.
    ///
    /// These are the ones with a timed event in the week or in the year beside it, which does not
    /// hold all days of a week at its ends. The one with the most hours in the year comes first,
    /// so each calendar keeps its place from week to week. Those with the same hours follow the
    /// alphabet.
    ///
    /// - Parameters:
    ///   - calendars: The calendars of the device, which have the names.
    ///   - week: The week.
    ///   - year: The year that is shown beside the week.
    /// - Returns: The calendars, or none when not all days of the year are evaluated.
    public func otherCalendars(
        among calendars: [DeviceCalendar],
        in week: Period,
        _ year: Period,
    ) -> [DeviceCalendar] {
        guard let hoursOfYear = summary(of: year)?.otherCalendars else { return [] }
        let hours = (summary(of: week)?.otherCalendars ?? [:]).mapValues { _ in Duration.zero }
            .merging(hoursOfYear) { $1 }
        return calendars.filter { hours[$0.id] != nil }
            .sorted { first, second in
                let left = hours[first.id, default: .zero]
                let right = hours[second.id, default: .zero]
                guard left == right else { return left > right }
                return Self.sortedTitle(of: first) < Self.sortedTitle(of: second)
            }
    }
}
