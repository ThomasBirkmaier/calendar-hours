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
        let test = try TestSession()
        await test.follow()
        test.finish(.tap(.hours(.week)))
        let rest = test.stops()
        try test.touch(day)
        let (stops, open) = (test.stops(), try #require(try test.openDay()))
        let index = try #require(stops.lastIndex { $0.element.tap?.isOfDay == true })
        let onSheet = stops.filter(\.isOnSheet)
        #expect(onSheet == Array(stops[(index + 1)...].prefix(open.lines.count + 1)))
        #expect(onSheet.count == open.lines.count + 1)
        #expect(rest.allSatisfy { !$0.isOnSheet })
        #expect(onSheet.allSatisfy { $0.id.tap == .step(open.row.step) })
        let boxes = onSheet.map(\.box)
        #expect(boxes == onSheet.indices.map { open.box(ofText: $0) })
        let events = CGRect(open.sheet.events).insetBy(dx: -0.001, dy: -0.001)
        #expect(boxes.dropFirst().allSatisfy(events.contains))
        // All other stops are the same as before, whatever stands between them.
        let others = Set(stops.map(\.id)).subtracting(onSheet.map(\.id))
        #expect(others == Set(rest.map(\.id)) && Set(stops.map(\.id)).count == stops.count)
    }

    @Test
    func `the sheet lies above what can be tapped, and that above what is only read`()
        async throws
    {
        let test = try TestSession()
        await test.follow()
        test.finish(.tap(.hours(.week)))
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
