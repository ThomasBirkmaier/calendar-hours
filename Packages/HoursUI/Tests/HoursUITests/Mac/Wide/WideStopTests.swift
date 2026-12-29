import CoreGraphics
import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("Where VoiceOver stops in a page and in a sheet")
struct WideStopTests {
    private let test: TestSession

    init() async throws {
        test = try TestSession()
        await test.follow()
    }

    /// Returns the stop at the first element that tells of something.
    private func stop(at subject: SpokenHome.Element.Subject) -> HomeMeasures.VoiceStop? {
        test.stops().first { $0.element.subject == subject }
    }

    @Test(
        arguments: WideWindow.allCases,
        [nil, Step.tap(.hours(.month)), .tap(.attendance(.year))],
    )
    func `the stops hold every element in its order and lie in the window`(
        window: WideWindow,
        step: Step?,
    ) throws {
        window.open(test)
        if let step { test.finish(step) }
        let stops = test.stops()
        #expect(stops.map(\.element) == test.spoken(of: try test.figures()).figures)
        #expect(Set(stops.map(\.id)).count == stops.count)
        #expect(stops.allSatisfy { !$0.box.isEmpty && window.whole.contains($0.box) })
        // No two that can be tapped cover each other, so a pointer finds all of them.
        // The days behind a rate lead to their weeks, so those of one share a place on the strip.
        let boxes =
            stops.filter { $0.element.tap != nil && $0.box.maxY <= test.measures.heights.strip }
            .map { $0.box.insetBy(dx: 0.1, dy: 0.1) }
        for (index, box) in boxes.enumerated() {
            #expect(boxes.dropFirst(index + 1).allSatisfy { !$0.intersects(box) })
        }
    }

    @Test(arguments: WideWindow.allCases)
    func `the hours of the week and each day have their own place`(window: WideWindow) throws {
        window.open(test)
        let hours = try #require(stop(at: .hours(.week)))
        #expect(hours.element.tap == nil)
        let rows = try test.drawing().rows
        #expect(rows.count == 5)
        for row in rows {
            #expect(stop(at: .day(row.id))?.box == CGRect(row.box))
        }
        // The same place takes the click once something else is open.
        test.finish(.tap(.hours(.month)))
        #expect(test.stops().first?.element.tap == .step(.tap(.hours(.week))))
        #expect(test.stops().first?.box == hours.box)
    }

    @Test(arguments: WideWindow.allCases)
    func `the weeks of an open month share the whole strip`(window: WideWindow) throws {
        window.open(test)
        test.finish(.tap(.hours(.month)))
        let top = test.measures.heights.strip
        let boxes = test.stops().filter { $0.box.minY >= top && $0.element.tap != nil }.map(\.box)
        let (first, last) = (try #require(boxes.first), try #require(boxes.last))
        #expect(boxes.count >= 4 && first.minX == 0 && abs(last.maxX - window.box.width) < 1e-6)
        #expect(zip(boxes, boxes.dropFirst()).allSatisfy { abs($0.maxX - $1.minX) < 1e-6 })
    }

    @Test(arguments: WideWindow.allCases)
    func `an event that is read has the place of its day`(window: WideWindow) throws {
        window.open(test)
        let day = try #require(test.stops().first { $0.element.tap?.isOfNextEvent == true })
        guard case .step(let step) = day.element.tap else { return }
        test.finish(step)
        let stops = test.stops()
        let index = try #require(stops.firstIndex { $0.element.subject == day.element.subject })
        #expect(stops[index].box == day.box && stops[index + 1].box == day.box)
        #expect(stops[index + 1].element.tap == nil && stops[index + 1].element.subject == nil)
    }

    @Test
    func `on a sheet each calendar has its place, and the signs of the days have all of them`()
        throws
    {
        WideWindow.sheet.open(test)
        let places = test.measures.places.map(CGRect.init)
        let calendars = test.stops().filter { $0.element.tap?.isOfOthers == true }
        #expect(!calendars.isEmpty)
        #expect(zip(calendars, places.dropFirst()).allSatisfy { $0.box == $1 })
        test.finish(.tap(.attendance(.month)))
        let key = try #require(stop(at: .dayKey))
        #expect(key.box == places.reduce(.null) { $0.union($1) })
        #expect(test.stops().allSatisfy { $0.element.tap?.isOfOthers != true })
    }
}
