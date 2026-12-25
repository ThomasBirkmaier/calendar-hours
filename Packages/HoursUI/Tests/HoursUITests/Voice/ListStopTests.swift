import CoreGraphics
import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("Where VoiceOver finds the calendars of the list")
struct ListStopTests {
    @Test(
        arguments: [2, 5, 11, 13],
        [CGSize(width: 440, height: 860), CGSize(width: 360, height: 640)],
    )
    func `every calendar has a box of its own on each page`(clubs: Int, size: CGSize) async throws {
        let source = OfficeSource(clubs: clubs)
        let test = try TestSession(source: source) { OfficeSource.choose(in: &$0) }
        await test.follow { !$0.picture.isEmpty }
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
}
