import Foundation
import HoursCore
import Testing

struct TimeFormatTests {
    private static let berlin = DayClock(timeZone: .init(identifier: "Europe/Berlin") ?? .gmt)
    private static let auckland = DayClock(timeZone: .init(identifier: "Pacific/Auckland") ?? .gmt)

    @Test(arguments: [
        ("en_GB", "13:05"), ("de_DE", "13:05"), ("en_US", "1:05\u{202F}PM"),
        ("en_US@hours=h23", "13:05"), ("en_GB@hours=h12", "1:05\u{202F}pm"),
    ])
    func `a time stands as the device writes it`(locale: String, text: String) {
        let format = TimeFormat(locale: Locale(identifier: locale))
        let time = Self.berlin.start(of: .monday) + 47_100
        #expect(format.time(time, clock: Self.berlin) == text)
    }

    @Test
    func `a time belongs to the time zone of its day`() {
        let format = TimeFormat(locale: Locale(identifier: "en_GB"))
        let start = Self.auckland.start(of: .monday)
        #expect(format.time(start, clock: Self.auckland) == "0:00")
        #expect(format.time(start, clock: Self.berlin) == "12:00")
    }
}
