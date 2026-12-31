import HoursCore
import Testing

@testable import HoursScreen

/// The hours that the widgets show.
struct WidgetHoursTests {
    private var scenario = Scenario()
    private let october = Month(10, of: 2_026)

    /// The hours of a widget from the first row to the last one.
    private func hours(_ form: WidgetPage.Form) throws -> [HoursFigure] {
        try scenario.widget(form).rows.map(\.hours)
    }

    @Test(arguments: [WidgetPage.Form.small, .medium])
    mutating func `[SR-469a1c1e9416/AK-hqnw] [SR-469a1c1e9416/AK-fbws] the hours of the week`(
        form: WidgetPage.Form
    ) throws {
        try scenario.setTarget(40)
        scenario.addWork(from: scenario.today, 22, 30)
        let week = try #require(try scenario.widget(form).rows.first)
        #expect(week.name.title == "This week")
        #expect(week.hours.actual == .known("22.5") && week.hours.target == .known("40"))
    }

    @Test(arguments: [WidgetPage.Form.small, .medium])
    mutating func `[SR-469a1c1e9416/AK-fwkj] without a target only the actual hours`(
        form: WidgetPage.Form
    ) throws {
        scenario.addWork(from: scenario.today, 22, 30)
        let week = try #require(try hours(form).first)
        #expect(week.actual == .known("22.5") && week.target == .nothing)
        #expect(week.behindActual == "h")
    }

    @Test
    mutating func `[SR-469a1c1e9416/AK-yhf6] [SR-2f176a635318/AK-ndhf] the hours of all periods`()
        throws
    {
        try scenario.setTarget(0)
        try scenario.setTarget(40, from: Month(2, of: 2_026))
        try scenario.setTarget(36, from: october)
        scenario.addAllDay("Hiking", on: Day(3, 8, 2_026)...Day(26, 8, 2_026))
        scenario.addAllDay("Hiking", on: Day(30, 10, 2_026)...Day(30, 10, 2_026))
        scenario.addAllDay("Hiking", on: Day(21, 12, 2_026)...Day(25, 12, 2_026))
        scenario.addOrdinaryDays(Period(.week, containing: scenario.today).days)
        scenario.addWork(from: Day(1, 10, 2_026), 115, 18)
        scenario.addWork(from: Day(1, 1, 2_026), 1_274, 30)
        let rows = try scenario.widget(.medium).rows
        #expect(rows.map(\.name.title) == ["This week", "October", "2026"])
        #expect(
            rows.map(\.hours.actual) == [.known("37.5"), .known("152.8"), .known("1,427.3")]
        )
        #expect(rows.map(\.hours.target) == [.known("36"), .known("151.2"), .known("1,672")])
        #expect(rows.map(\.hours.behindActual) == ["/ 36", "/ 151.2", "/ 1,672"])
        // The large widget has the month and the year at its foot.
        #expect(try scenario.widget(.large).rows == Array(rows.dropFirst()))
    }

    @Test
    mutating func `[SR-469a1c1e9416/AK-njv4] a month without a target`() throws {
        scenario.addWork(from: Day(1, 10, 2_026), 90)
        let month = try hours(.medium)[1]
        #expect(month.actual == .known("90") && month.target == .nothing)
        #expect(month.behindActual == "h")
    }

    @Test(arguments: [WidgetPage.Form.rectangle, .lockScreen])
    mutating func `[SR-38055892fe0d/AK-xzfv] the hours of the week on the Lock Screen`(
        form: WidgetPage.Form
    ) throws {
        try scenario.setTarget(40)
        scenario.addWork(from: scenario.today, 22, 30)
        let hours = try hours(form)
        #expect(hours.map(\.actual) == [.known("22.5")] && hours.map(\.target) == [.known("40")])
    }

    @Test(arguments: [WidgetPage.Form.rectangle, .lockScreen])
    mutating func `[SR-38055892fe0d/AK-nkrp] without a target only the hours on the Lock Screen`(
        form: WidgetPage.Form
    ) throws {
        scenario.addWork(from: scenario.today, 22, 30)
        let hours = try hours(form)
        #expect(hours.map(\.actual) == [.known("22.5")] && hours.map(\.target) == [.nothing])
    }
}
