import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("What the sheet of a day says")
struct SheetTextTests {
    /// Returns the texts of a day in the week of today.
    private static func texts(of day: Weekday, in test: TestSession) throws -> [SheetText] {
        try test.touch(day)
        return SheetText.all(of: try #require(try test.figures().shownDay))
    }

    @Test
    func `every event has a line with its title, its times and the word for a commute`()
        async throws
    {
        let test = try await TestSession.opened()
        let texts = try Self.texts(of: .tuesday, in: test)
        #expect(texts.count == 5 && texts.map(\.id) == Array(texts.indices))
        #expect(texts.map(\.kind) == ["Commute", nil, nil, nil, "Commute"])
        #expect(texts.map(\.title)[1] == "Project work" && texts[1].times == "08:15 – 12:15")
    }

    @Test
    func `the reason of a day off stands before its events, and is no event itself`()
        async throws
    {
        let test = try await TestSession.dayOff(with: ["Review", "Call"])
        let texts = try Self.texts(of: .wednesday, in: test)
        #expect(texts.first == SheetText(id: -1, title: "Vacation", kind: nil, times: nil))
        #expect(texts.map(\.id) == [-1, 0, 1])
        #expect(texts.dropFirst().map(\.title) == ["Review", "Call"])
        let free = try await TestSession.dayOff(with: [])
        #expect(try Self.texts(of: .wednesday, in: free).map(\.title) == ["Vacation"])
    }

    @Test
    func `a day without events says so, and one with events does not`() async throws {
        let test = try await TestSession.office("Review", and: 1)
        let texts = try Self.texts(of: .tuesday, in: test)
        #expect(texts == [SheetText(id: -1, title: "No work", kind: nil, times: nil)])
        #expect(try Self.texts(of: .wednesday, in: test).map(\.title) == ["Review"])
    }

    @Test
    func `only the title of an event is strong, and the word stands six points behind it`() {
        let widths = TextWidths()
        let ride = SheetText(id: 0, title: "Train", kind: "Commute", times: "07:36 – 08:15")
        let runs = ride.runs(size: 13, gap: 6, widths)
        #expect(runs.map(\.text) == ["Train", " ", "Commute"])
        #expect(runs.map(\.weight) == [.medium, .regular, .regular])
        let space = widths.width(of: " ", size: 13, weight: .regular)
        #expect(abs(space + runs[1].kern - 6) < 0.001 && runs[0].kern == 0)
        let words = SheetText(id: -1, title: "Holiday", kind: nil, times: nil)
        #expect(words.runs(size: 13, gap: 6, widths).map(\.weight) == [.regular])
    }
}
