import HoursCore
import Testing

@testable import HoursScreen

/// What the sentence about the holidays says while the settings are open.
struct HolidaysSentenceTests {
    private var scenario = Scenario()

    private var sentence: String { scenario.sentences[2] }
    /// The word before the calendar.
    private var days: SettingsSentence.Word? { scenario.settingsPage.sentences[2].words.first }

    /// Adds a holiday on a day of December.
    private mutating func addHoliday(
        _ title: String,
        on number: Int,
        in calendar: String = Scenario.holidays,
    ) {
        let day = Day(number, 12, 2_026)
        scenario.addAllDay(title, on: day...day, in: calendar)
    }

    @Test
    mutating func `[SR-156a9dad08c5/AK-j29p] it asks which days are off and tells no number`() {
        addHoliday("Weihnachten", on: 25)
        let question = "plus [which days?] from [Holidays]"
        #expect(sentence == question)
        #expect(days?.spoken == "Which days from Holidays are off?")
        #expect(days?.step == .tap(.settings(.titles(.holidays))))
        // A title that no holiday here has is no answer, and cleared ticks are none either.
        scenario.select("Christmas Day", in: .holidays)
        #expect(sentence == question)
        scenario.select("Weihnachten", in: .holidays)
        #expect(sentence == "plus [1 day] from [Holidays]")
        #expect(days?.spoken == "1 day off from Holidays")
        scenario.select("Weihnachten", in: .holidays, isSelected: false)
        #expect(sentence == question)
    }

    @Test
    mutating func `[SR-156a9dad08c5/AK-w8s6] a holiday that takes no weekday is an answer`() {
        addHoliday("Boxing Day", on: 26)
        scenario.select("Boxing Day", in: .holidays)
        #expect(sentence == "plus [0 days] from [Holidays]")
    }

    @Test
    mutating func `beside a missing calendar it asks for nothing`() {
        addHoliday("Christmas Day", on: 25, in: "Bank holidays")
        scenario.calendars.append("Bank holidays")
        scenario.assign(.holidays, to: "Bank holidays")
        #expect(sentence == "plus [which days?] from [Holidays and Bank holidays]")
        // The ticks can belong to the one that is missing.
        scenario.removeCalendar(Scenario.holidays)
        #expect(sentence == "plus [days] from [Bank holidays and Holidays]")
    }
}
