import Testing

@testable import HoursScreen

struct FormatsTests {
    @Test
    func `a single hour is spoken as one`() {
        let texts = ["0", "0.1", "1", "1.5", "37.5"]
        #expect(
            texts.map(Formats.british.spoken) == [
                "0 hours", "0.1 hours", "1 hour", "1.5 hours", "37.5 hours",
            ]
        )
        #expect(Formats.egyptian.spoken(hours: "١") == "١ hour")
    }

    @Test
    func `a rate has its sign where the region writes it`() {
        let formats = [Formats.british, .american, .german]
        #expect(formats.map { $0.percent(60) } == ["60%", "60%", "60\u{A0}%"])
    }

    @Test
    func `a number has the digits of the device and the words for one or for many`() {
        #expect(
            [1, 2].map { Formats.egyptian.count($0, Wording.Periods.moreDays) }
                == ["١ more day", "٢ more days"]
        )
        #expect(Formats.british.count(0, Wording.Settings.days) == "0 days")
    }
}
