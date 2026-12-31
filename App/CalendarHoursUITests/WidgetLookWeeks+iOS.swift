/// Scratch: what the widget speaks on 14 October 2026.
///
/// HoursScreen gives these sentences for the same invented calendars.
enum WidgetLookWeeks {
    /// The present week in the list, as the way back to it.
    static let now = "This week, 12 to 18 October: actual 37.5 hours, target 36 hours"
    /// The present week on the glass.
    static let nowOnGlass =
        "This week, 12 to 18 October: actual 37.5 hours, with the commute 42 hours, "
        + "target 36 hours, 60 percent on site, 1.5 hours over the target"
    /// The weeks before it, the last one first.
    static let before = [
        "Week 41, 5 to 11 October: actual 38.5 hours, target 36 hours",
        "Week 40, 28 September to 4 October: actual 35 hours, target 36 hours",
        "Week 39, 21 to 27 September: actual 29 hours, target 28.8 hours",
        "Week 38, 14 to 20 September: actual 37.3 hours, target 36 hours",
        "Week 37, 7 to 13 September: actual 32.8 hours, target 36 hours",
        "Week 36, 31 August to 6 September: actual 34.5 hours, target 36 hours",
        "Week 35, 24 to 30 August: off, Vacation",
    ]
    /// The month and the year at the foot.
    static let periods = [
        "October: actual 152.8 hours, target 151.2 hours, target up to today 72 hours, "
            + "59 percent on site, 1 more day on site needed",
        "2026: actual 1,427.3 hours, target 1,672 hours, target up to today 1,312 hours, "
            + "63 percent on site",
    ]
    /// All that the medium widget speaks.
    static let medium =
        now + ". This week, 12 to 18 October: 60 percent on site. "
        + "October: actual 152.8 hours, target 151.2 hours, target up to today 72 hours. "
        + "October: 59 percent on site, 1 more day on site needed. "
        + "2026: actual 1,427.3 hours, target 1,672 hours, target up to today 1,312 hours. "
        + "2026: 63 percent on site"

    /// How many weeks before the present one have a column.
    static let earlier = 6

    /// Returns what the columns speak from the left to the right while a week is read.
    ///
    /// It is counted back from the present one, which is 0, and has no button.
    static func columns(reading week: Int) -> [String] {
        let all = [now] + before.prefix(earlier)
        return all.enumerated().filter { $0.offset != week }.map(\.element).reversed()
    }

    /// Returns how many weeks before the present one a sentence speaks of, or nil for another one.
    static func back(of sentence: String) -> Int? {
        ([now] + before.prefix(earlier)).firstIndex { $0 == sentence }
    }

    /// Returns the name of a week, counted back in the same way, such as “Week 40, 28 September
    /// to 4 October”.
    static func name(back week: Int) -> String {
        name(of: week == 0 ? now : before[week - 1])
    }

    /// Returns what stands before the colon of a sentence.
    static func name(of sentence: String) -> String {
        String(sentence.prefix { $0 != ":" })
    }
}
