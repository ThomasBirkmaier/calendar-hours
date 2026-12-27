import CoreGraphics
import Foundation
import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("What takes a click in a page and in a sheet")
struct WideWindowTests {
    private let test: TestSession

    init() async throws {
        test = try TestSession()
        await test.follow()
    }

    /// Returns the event that a click in the middle of the first row with one meets.
    private func firstEvent() throws -> DayEvent {
        let week = try test.drawing()
        let events = week.rows.lazy.flatMap { row in
            stride(from: row.box.left, to: row.box.right, by: 1).lazy
                .compactMap { left in
                    week.event(at: Spot(left: left, top: row.box.top + row.box.height / 2))
                }
        }
        return try #require(events.first { _ in true })
    }

    @Test(arguments: WideWindow.allCases)
    func `each figure has a box, but the hours of the week only once they lead back`(
        window: WideWindow
    ) throws {
        window.open(test)
        let others: [Step] = [
            .tap(.attendance(.week)), .tap(.hours(.month)), .tap(.attendance(.month)),
            .tap(.hours(.year)), .tap(.attendance(.year)),
        ]
        #expect(try test.boxes().map(\.id) == others)
        test.finish(.tap(.hours(.month)))
        let boxes = try test.boxes()
        #expect(boxes.map(\.id) == [.tap(.hours(.week))] + others)
        for (index, box) in boxes.enumerated() {
            #expect(window.whole.contains(box.box) && box.box.height > 40)
            let rest = boxes.dropFirst(index + 1)
            #expect(rest.allSatisfy { !$0.box.insetBy(dx: 0.1, dy: 0.1).intersects(box.box) })
        }
    }

    @Test(arguments: WideWindow.allCases)
    func `an event that is read comes in a quarter of a second and stays`(window: WideWindow) throws
    {
        window.open(test)
        let event = try firstEvent()
        let session = test.session
        #expect(session.pointing.events.reading(at: test.clock.now) == nil)
        #expect(session.restsFrom <= test.clock.now)
        let rest = try test.drawing()
        session.take(.event(event))
        // Without a frame for each step of the fade it would jump.
        #expect(session.isMoving && session.restsFrom > test.clock.now + 0.2)
        #expect(try test.drawing().marks == rest.marks)
        test.rest()
        #expect(
            session.pointing.events.reading(at: test.clock.now) == EventReading(event, seen: 1)
        )
        #expect(try test.drawing().marks != rest.marks)
        test.finish(.event(event))
        #expect(try test.drawing().marks == rest.marks)
    }

    @Test(arguments: WideWindow.allCases)
    func `no day opens a sheet`(window: WideWindow) throws {
        window.open(test)
        test.finish(.event(try firstEvent()))
        #expect(try test.openDay() == nil && test.figures().shownDay == nil)
    }
}
