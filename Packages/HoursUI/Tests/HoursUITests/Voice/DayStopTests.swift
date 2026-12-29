import CoreGraphics
import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("What VoiceOver comes to on the sheet of a day")
struct DayStopTests {
    @Test(arguments: [Weekday.monday, .tuesday, .friday])
    func `the events come behind the days, each with its own frame on the sheet`(
        day: Weekday
    ) async throws {
        let test = try await TestSession.opened()
        let rest = test.stops()
        try test.touch(day)
        let (stops, open) = (test.stops(), try #require(try test.openDay()))
        let index = try #require(stops.lastIndex { $0.element.tap?.isOfDay == true })
        let events = open.lines.filter { $0.id >= 0 }
        let ofDay = Array(stops[(index + 1)...].prefix(events.count + 1))
        // The name lies in the row of the day, below the button that closes the sheet.
        #expect(stops.filter(\.isOnSheet) == Array(ofDay.dropFirst()) && !events.isEmpty)
        #expect(rest.allSatisfy { !$0.isOnSheet })
        #expect(ofDay.allSatisfy { $0.id.subject == .day(open.row.id) })
        let boxes = ofDay.map(\.box)
        #expect(boxes == ofDay.indices.map { open.box(ofText: $0) })
        let area = CGRect(open.sheet.events).insetBy(dx: -0.001, dy: -0.001)
        #expect(boxes.dropFirst().allSatisfy(area.contains))
        // All other stops are the same as before, whatever stands between them.
        let others = Set(stops.map(\.id)).subtracting(ofDay.map(\.id))
        #expect(others == Set(rest.map(\.id)) && Set(stops.map(\.id)).count == stops.count)
    }

    @Test
    func `the reason of a day off is spoken with its name, and its events have their own frames`()
        async throws
    {
        let test = try await TestSession.dayOff(with: ["Review", "Call"])
        try test.touch(.wednesday)
        let open = try #require(try test.openDay())
        let events = test.stops().filter(\.isOnSheet)
        #expect(events.map(\.box) == [open.box(ofText: 1), open.box(ofText: 2)])
        #expect(events.first?.box.minY == CGRect(open.sheet.events).minY + 21)
        #expect(events.first?.element.spoken.hasPrefix("Review") == true)
    }

    @Test
    func `the sheet lies above what can be tapped, and that above what is only read`()
        async throws
    {
        let test = try await TestSession.opened()
        try test.touch(.tuesday)
        let stops = test.stops()
        let layers = [true, false]
            .map { canTap in
                Set(
                    stops.filter { !$0.isOnSheet && ($0.element.tap != nil) == canTap }.map(\.layer)
                )
            }
        #expect(layers == [[1], [0]])
        #expect(Set(stops.filter(\.isOnSheet).map(\.layer)) == [2])
    }
}
