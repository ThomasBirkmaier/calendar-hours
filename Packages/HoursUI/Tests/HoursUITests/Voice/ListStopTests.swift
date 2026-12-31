import CoreGraphics
import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("Where VoiceOver finds the calendars of the list")
struct ListStopTests {
    /// Makes a session with so many calendars without a role, in the week of today.
    private static func session(clubs: Int) async throws -> TestSession {
        let source = OfficeSource(clubs: clubs)
        let test = try TestSession(source: source) { OfficeSource.choose(in: &$0) }
        await test.follow { !$0.picture.isEmpty }
        test.rest()
        return test
    }

    @Test(
        arguments: [2, 5, 11, 12],
        [CGSize(width: 440, height: 860), CGSize(width: 360, height: 640)],
    )
    func `every calendar has a box of its own on each page`(clubs: Int, size: CGSize) async throws {
        let test = try await Self.session(clubs: clubs)
        let room = Room(size: Size(width: size.width, height: size.height))
        test.session.adapt(to: room, reducesMotion: false)
        test.finish(.tap(.others(.week)))
        for _ in 0..<4 {
            let boxes = test.stops().filter { $0.element.tap?.isOfOthers == true }.map(\.box)
            // The work comes first, and what closes the list comes last.
            #expect(boxes.count == 1 + clubs + 1)
            #expect(boxes.allSatisfy { $0.width >= 24 && $0.height >= 24 })
            for (index, box) in boxes.enumerated() {
                let others = boxes.dropFirst(index + 1).map(box.intersection)
                #expect(others.allSatisfy { min($0.width, $0.height) < 0.001 })
            }
            test.session.turnList()
        }
    }

    @Test(arguments: [1, 9])
    func `the whole line is one button for the list, which comes in its place`(
        clubs: Int
    ) async throws {
        let test = try await Self.session(clubs: clubs)
        let others = { test.stops().filter { $0.element.tap?.isOfOthers == true } }
        let line = try #require(others().first)
        #expect(others().count == 1 && line.element.tap == .step(.tap(.others(.week))))
        #expect(line.box.minX == 8 && line.box.maxX == 440 - 8)
        if clubs > 1 {
            let rest = try #require(test.lineup(of: try test.figures())?.line?.rest)
            #expect(line.element.spoken.hasSuffix(rest.spoken))
        }
        test.finish(.tap(.others(.week)))
        let list = others()
        #expect(list.last?.element.tap == .step(.close))
        // VoiceOver goes on with the first one of the list, and back to the line.
        #expect(line.id.next(in: test.stops().map(\.id)) == list.first?.id)
        test.finish(.close)
        #expect(list.last?.id.next(in: test.stops().map(\.id)) == line.id)
    }

    @Test(arguments: [Period.Unit.week, .year])
    func `beside open titles the line and what closes them share the row`(
        unit: Period.Unit
    ) async throws {
        let test = try await Self.session(clubs: 2)
        test.finish(.tap(.work(unit)))
        let stops = test.stops().filter { $0.element.tap?.isOfOthers == true }
        #expect(stops.map(\.element.tap) == [.step(.tap(.others(unit))), .step(.close)])
        #expect(stops.map(\.element.disclosure) == [.open, nil])
        #expect(stops[0].box.maxX == stops[1].box.minX && stops[1].box.maxX == 440 - 8)
        #expect(stops[1].box.width == 56 && stops[0].box.minY == stops[1].box.minY)
        // A finger finds both from a little above the row on.
        let measures = test.measures
        #expect(measures.boxOfClosing.contains(stops[1].box))
        #expect(measures.boxOfRow(isClosable: true).contains(stops[0].box))
    }
}
