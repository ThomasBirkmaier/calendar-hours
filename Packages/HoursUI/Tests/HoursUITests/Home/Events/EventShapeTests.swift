import CoreGraphics
import Foundation
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("How a title and its times share a row")
struct EventShapeTests {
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
    func `times stand beside a title as long as enough is left for it`() async throws {
        let title = "Table tennis against the club of the neighbouring village"
        let test = try await TestSession.club(playing: [1], in: .week, title)
        let (events, widths) = (try test.events(), TextWidths())
        let texts = (events.page.days.content ?? []).flatMap(\.events)
        let (short, long) = (try #require(texts.first), try #require(texts.last))
        let shape = EventShape(of: long, in: events.grid, text: 1, widths)
        #expect(!shape.hasTimesBelow && shape.lines > 1)
        #expect(EventShape(of: short, in: events.grid, text: 1, widths).lines == 1)
        let times = widths.width(of: long.times, size: 15, weight: .regular)
        let right = events.grid.space.left + events.grid.space.width
        #expect(abs(events.grid.titles + shape.title + 14 + times - right) < 0.001)
        // Large text needs more room, but not more air.
        let large = EventShape(of: short, in: events.grid, text: 1.2, widths)
        let wider = widths.width(of: short.times, size: 18, weight: .regular)
        #expect(abs(events.grid.titles + large.title + 14 + wider - right) < 0.001)
    }

    @Test
    func `times leave a long title the row when too little is left beside them`() async throws {
        let title = "Table tennis against the club of the neighbouring village"
        let test = try await TestSession.club(playing: [1], in: .year, title)
        let widths = TextWidths()
        let texts = (try test.events().page.days.content ?? []).flatMap(\.events)
        let (short, long) = (try #require(texts.first), try #require(texts.last))
        // The dates of a year in large text leave little.
        let room = Room(size: Size(width: 402, height: 700), text: 1.35)
        test.session.adapt(to: room, reducesMotion: false)
        test.rest()
        let grid = test.eventGrid
        let shape = EventShape(of: long, in: grid, text: 1.35, widths)
        #expect(shape.hasTimesBelow)
        #expect(shape.title == grid.space.left + grid.space.width - grid.titles)
        let size = 15 * 1.35
        #expect(shape.lines == widths.lines(of: long.title, size: size, in: shape.title) + 1)
        // A title that has room beside its times keeps them, however little that is.
        let other = EventShape(of: short, in: grid, text: 1.35, widths)
        #expect(!other.hasTimesBelow && other.lines == 1)
        #expect(other.title < grid.leastTitle)
    }
}
