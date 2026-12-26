import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("Room for one more in the line of the other calendars")
struct RoomInLineTests {
    /// Returns how much of a way is left for the others when the new one begins to come.
    private static func rest(of way: Double) -> Double {
        let spring = Spring(duration: Springs.others, bounce: 0)
        return way - spring.value(target: way, time: OthersRow.wait)
    }

    @Test(arguments: [1, 1.235])
    func `a calendar comes once those in front of it are out of its place`(text: Double) {
        let widths = TextWidths()
        let width = { OthersRow.width(ofName: $0, text: text, widths) }
        // No name of a month is longer or shorter, and the hours can get shorter with it.
        let way = width("September") - width("May") + width("88.8") - width("8")
        #expect(way > 2 * OthersRow.side)
        #expect(Self.rest(of: way) < 2 * OthersRow.side)
    }

    @Test
    func `the work comes once the calendars behind it are out of its place`() async throws {
        let test = try TestSession()
        await test.follow()
        test.finish(.tap(.hours(.month)))
        let work = try #require(try test.figures().others?.work)
        let way = OthersRow.width(of: work, text: 1, test.session.widths)
        #expect(way > 2 * OthersRow.side)
        #expect(Self.rest(of: way) < 2 * OthersRow.side)
    }
}
