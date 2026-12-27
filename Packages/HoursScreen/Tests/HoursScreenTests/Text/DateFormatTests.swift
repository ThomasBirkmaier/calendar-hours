import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct DateFormatTests {
    private func format(_ locale: String) -> DateFormat {
        DateFormat(locale: Locale(identifier: locale))
    }

    @Test(arguments: [
        ("en_GB", "9 Oct"), ("en_US", "Oct 9"), ("de_DE", "9 Oct"), ("sv_SE", "9 Oct"),
        ("ja_JP", "Oct 9"), ("hu_HU", "Oct 9"),
    ])
    func `day and month stand in the order of the region, in English`(locale: String, text: String)
    {
        #expect(format(locale).date(Day(9, 10, 2_026)) == text)
    }

    @Test(arguments: [
        ("en_GB", ["19 – 25 Oct", "28 Sep – 4 Oct", "28 Dec – 3 Jan"]),
        ("en_US", ["Oct 19 – 25", "Sep 28 – Oct 4", "Dec 28 – Jan 3"]),
    ])
    func `the days of a week name each month once`(locale: String, texts: [String]) {
        let days = [Day(19, 10, 2_026), Day(28, 9, 2_026), Day(28, 12, 2_026)]
        #expect(days.map { format(locale).dates($0...$0.advanced(by: 6)) } == texts)
    }

    @Test(arguments: [
        ("en_GB", ["19 to 25 October", "28 September to 4 October"], "19 October"),
        ("en_US", ["October 19 to 25", "September 28 to October 4"], "October 19"),
    ])
    func `dates are spoken with whole words`(locale: String, weeks: [String], day: String) {
        let days = [Day(19, 10, 2_026), Day(28, 9, 2_026)]
        #expect(days.map { format(locale).spoken($0...$0.advanced(by: 6)) } == weeks)
        #expect(format(locale).spoken(days[0]) == day)
    }

    @Test(arguments: [
        ("en_GB", ["31", "7 Sep", "14", "28", "5 Oct"]),
        ("en_US", ["31", "Sep 7", "14", "28", "Oct 5"]),
    ])
    func `in a list only the first week of a month names it`(locale: String, texts: [String]) {
        let mondays = [
            Day(31, 8, 2_026), Day(7, 9, 2_026), Day(14, 9, 2_026), Day(28, 9, 2_026),
            Day(5, 10, 2_026),
        ]
        let weeks = mondays.map { Period(.week, containing: $0) }
        #expect(weeks.map { format(locale).inList($0) } == texts)
    }

    @Test
    func `numbers have the digits of the device and no marks between them`() {
        #expect(format("en_US").number(2_026) == "2026")
        #expect(format("de_CH").number(2_026) == "2026")
        #expect(format("ar_EG").number(2_026) == "٢٠٢٦")
        #expect(format("ar_EG").date(Day(19, 10, 2_026)) == "١٩ Oct")
    }
}
