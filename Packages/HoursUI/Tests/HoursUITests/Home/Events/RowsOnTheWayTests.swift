import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("The titles on the way to one that opens or closes")
struct RowsOnTheWayTests {
    private static let long =
        "Table tennis against the club of the neighbouring village and its band"

    /// Opens a year with 40 trips on a day each and a training on 20 days, which is first.
    private static func trips(in room: Room) async throws -> TestSession {
        var events = Dictionary(uniqueKeysWithValues: (10...49).map { ("Trip \($0)", [$0]) })
        events["Training"] = Array(1...20)
        let test = try await TestSession.club(with: events, in: .year)
        test.session.adapt(to: room, reducesMotion: true)
        test.rest()
        return test
    }

    /// Returns the titles that are seen when the list has been scrolled.
    private static func seen(_ titles: MadeTitles, at offset: Double) -> [TitleRow] {
        titles.rows
            .filter { row in
                row.top + titles.grid.row > offset && row.top < offset + titles.grid.whole
            }
            .map(\.title)
    }

    @Test(arguments: [778.0, 1_000])
    func `titles that rise into sight on the way are there before it`(
        height: Double
    ) async throws {
        let test = try await Self.trips(in: Room(size: Size(width: 402, height: height), text: 1))
        let row = try test.events().grid.row
        let all = try test.titles().map(\.id)
        for above in 0...30 {
            test.finish(title: "Training")
            let offset = Double(above) * row
            let passed = try test.made().rowsPassed(at: offset)
            let before = try test.made(near: passed)
            let made = before.rows.map(\.id)
            for title in Self.seen(before, at: offset).filter({ !$0.isOpen }) {
                test.finish(title: title.name)
                let opened = try test.made(near: passed)
                let end = opened.offset(from: offset, below: 0)
                let after = try test.made(near: opened.rowsPassed(at: end))
                let late = Self.seen(after, at: end).map(\.id).filter { !made.contains($0) }
                // What lies above moves only with the list, so it can come at any time.
                #expect(try late.allSatisfy { try #require(all.firstIndex(of: $0)) < passed })
                test.finish(title: "Training")
            }
            test.finish(title: "Training")
        }
    }

    @Test
    func `a title that closes far down stays in sight, whatever names lie above it`() async throws {
        var events = Dictionary(uniqueKeysWithValues: (10...29).map { ("Trip \($0)", [$0]) })
        for day in 10...19 { events["Walk \(day): \(Self.long)"] = [day] }
        let test = try await TestSession.club(with: events, in: .year)
        let last = try #require(try test.titles().last)
        #expect(last.name.hasPrefix("Walk"))
        let room = try test.events().grid.whole
        let end = try test.made(near: 40).height
        // The end of the list is a row higher once the only event of its last title has gone.
        let passed = try test.made().rowsPassed(at: end + test.events().grid.row - room)
        let offset = try test.made(near: passed).offset(from: end, below: 0)
        #expect(abs(offset - end + room) < 0.001)
        #expect(try test.made().offset(from: end, below: 0) < offset - room)
    }
}
