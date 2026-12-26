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
        arguments: [2, 5, 11, 13],
        [CGSize(width: 440, height: 860), CGSize(width: 360, height: 640)],
    )
    func `every calendar has a box of its own on each page`(clubs: Int, size: CGSize) async throws {
        let test = try await Self.session(clubs: clubs)
        let room = Room(size: Size(width: size.width, height: size.height))
        test.session.adapt(to: room, reducesMotion: false)
        test.finish(.tap(.others(.week)))
        for _ in 0..<4 {
            let boxes = test.stops().filter { $0.element.tap?.isOfOthers == true }.map(\.box)
            #expect(boxes.count == clubs + 1)
            #expect(boxes.allSatisfy { $0.width >= 24 && $0.height >= 24 })
            for (index, box) in boxes.enumerated() {
                let others = boxes.dropFirst(index + 1).map(box.intersection)
                #expect(others.allSatisfy { min($0.width, $0.height) < 0.001 })
            }
            test.session.turnList()
        }
    }

    @Test
    func `the words for the calendars that a line leaves out open the list and close it`()
        async throws
    {
        let test = try await Self.session(clubs: 9)
        let rest = try #require(test.lineup(of: try test.figures())?.line?.rest)
        let list = Tap.step(.tap(.others(.week)))
        let last = try #require(test.stops().last { $0.element.tap?.isOfOthers == true })
        #expect(rest.tap == list && last.element.tap == list && last.element.spoken == rest.spoken)
        test.finish(.tap(.others(.week)))
        let closing = try #require(test.stops().last { $0.element.tap?.isOfOthers == true })
        #expect(closing.element.tap == list && closing.id == last.id)
    }

    @Test
    func `a line with room for all calendars leads to no list`() async throws {
        let test = try await Self.session(clubs: 1)
        #expect(!test.stops().contains { $0.element.tap == .step(.tap(.others(.week))) })
    }
}
