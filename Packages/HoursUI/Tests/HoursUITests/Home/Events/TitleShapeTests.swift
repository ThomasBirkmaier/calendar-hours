import CoreGraphics
import Foundation
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("How a title, its day and its hours share a row")
struct TitleShapeTests {
    private static let titles = [
        "Match", "Table tennis against the club of the neighbouring village",
        "Donaudampfschifffahrtsgesellschaftskapitänsversammlung", "Rehearsal – hall 2, 3 and 4",
        "Long ride along the river and home over the hills with everybody who can come",
        "🚲 Tour 🚲 🚲 🚲 with a picnic, a swim and a long, long way back", "練習 練習 練習 練習 練習 練習 練習",
    ]

    /// Returns how many lines high a title is drawn in a width, for a size of the text.
    private static func lines(
        of title: String,
        in width: Double,
        _ grid: EventGrid,
        _ text: Double,
    )
        -> Double
    {
        var size = CGSize.zero
        let view = Text(verbatim: title)
            .modifier(WrappedLettering(size: 15, tone: .ink, line: grid.line))
            .environment(\.textScale, text)
        ImageRenderer(content: view.frame(width: width)).render { drawn, _ in size = drawn }
        return size.height / grid.line
    }

    @Test(arguments: [90.0, 117.5, 160, 218, 300], [1, 1.2, 1.35])
    func `a title is drawn in as many lines as its row has`(width: Double, text: Double) throws {
        let (test, widths) = (try TestSession(), TextWidths())
        let room = Room(size: Size(width: 402, height: 874), text: text)
        test.session.adapt(to: room, reducesMotion: false)
        for title in Self.titles {
            let lines = widths.lines(of: title, size: 15 * text, in: width)
            let drawn = Self.lines(of: title, in: width, test.eventGrid, text)
            // Signs from another font are a little higher, and a row may keep a line for them.
            let least = title.contains("🚲") && text > 1 ? -1.45 : -0.45
            let more = drawn - Double(lines)
            #expect(more > least && more < 0.45, "\(title) has \(lines) lines, not \(drawn)")
        }
    }

    @Test
    func `a name keeps free the room for the day, also while its title is open`() async throws {
        let test = try await TestSession.club(with: [Self.titles[1]: [1]], in: .week)
        let row = try #require(try test.titles().firstIndex { $0.name == Self.titles[1] })
        let widths = test.session.widths
        for text in [1, 1.35] {
            let (title, events) = (try test.titles()[row], try test.events())
            let shape = events.shape(of: title, text: text, widths)
            let width = { widths.width(of: $0, size: 15 * text, weight: $1) }
            let hours = width(events.page.widestHours, .semibold)
            #expect(abs(shape.day - (events.grid.space.right - hours - 14)) < 0.001)
            let day = try #require(title.day)
            #expect(abs(shape.name - (shape.day - width(day, .regular) - 14)) < 0.001)
            #expect(shape.lines == (text > 1 ? 3 : 2))
            test.finish(title: title.name)
            let opened = try test.titles()[row]
            #expect(opened.day == nil)
            #expect(try test.events().shape(of: opened, text: text, widths) == shape)
            test.finish(title: title.name)
        }
    }

    @Test
    func `a name without a day ends before the sign that closes its title`() async throws {
        let test = try await TestSession.club(with: [Self.titles[1]: [1, 2]], in: .week)
        let (title, events) = (try #require(try test.titles().first), try test.events())
        #expect(title.name == Self.titles[1] && title.day == nil)
        let shape = events.shape(of: title, text: 1, test.session.widths)
        let hours = test.session.widths.width(of: title.hours, size: 15, weight: .semibold)
        #expect(abs(shape.name - (events.grid.space.right - hours - 40)) < 0.001)
    }

    @Test
    func `hours of more digits than usual push the day aside`() async throws {
        let many = Dictionary(uniqueKeysWithValues: [("Party", [1]), ("Training", [2, 3])])
        let test = try await TestSession.club(with: many, in: .week)
        let (grid, widths) = (try test.events().grid, test.session.widths)
        let title = try #require(try test.titles().first { $0.name == "Party" })
        let usual = TitleShape(of: title, beside: "8.75", in: grid, text: 1, widths)
        let wide = TitleShape(of: title, beside: "1", in: grid, text: 1, widths)
        // Hours of the title itself always have their room.
        let own = widths.width(of: title.hours, size: 15, weight: .semibold)
        #expect(abs(wide.day - (grid.space.right - own - 14)) < 0.001)
        #expect(usual.day < wide.day)
    }
}
