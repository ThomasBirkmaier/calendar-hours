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
    /// - Returns: The calendars, or none when not all days of both periods are evaluated.
    public func otherCalendars(
        among calendars: [DeviceCalendar],
        in week: Period,
        _ year: Period,
    ) -> [DeviceCalendar] {
        guard let inWeek = summary(of: week)?.otherCalendars,
            let inYear = summary(of: year)?.otherCalendars
        else { return [] }
        return
            calendars
            .compactMap { calendar in
                let hours = inYear[calendar.id] ?? inWeek[calendar.id].map { _ in .zero }
                return hours.map { (calendar: calendar, inYear: $0) }
            }
            .sorted { first, second in
                guard first.inYear == second.inYear else { return first.inYear > second.inYear }
                return Self.sortedTitle(of: first.calendar) < Self.sortedTitle(of: second.calendar)
            }
            .map(\.calendar)
    }
}
