import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The other calendars side by side")
struct OthersLineTests {
    /// Draws the line of the other calendars in a window of a width.
    private static func drawing(
        _ test: TestSession,
        width: Int,
        density: Int = 1,
    ) throws -> Drawing {
        let others = try test.figures().others
        let line = OthersLine(
            name: others?.name.title ?? "",
            lineup: others.flatMap { test.measures.lineup(of: $0, TextWidths()) },
            stage: .line,
            measures: test.measures,
            strength: 1,
        ) { step in
            Issue.record("Nobody has asked for \(step).")
        }
        return Drawing(
            of: Board { line },
            on: .white,
            width: width,
            height: 860,
            density: density,
        )
    }

    /// Returns how wide a line is drawn when nothing limits it, in points.
    private static func drawnWidth(
        _ line: OtherCalendars.Line,
        of others: OtherCalendars,
        text: Double,
    ) -> Double {
        let lineup = OthersLineup(line: line, hasPeriod: true, work: others.work, room: nil)
        let row = OthersRow(
            name: others.name.title,
            lineup: lineup,
            opened: nil,
            closing: 0,
            isSeen: true,
        ) { step in
            Issue.record("Nobody has asked for \(step).")
        }
        return Drawing.width(of: row.environment(\.textScale, text))
    }

    @Test(
        arguments: [0.85, 1, 1.3],
        [Step.tap(.others(.week)), .tap(.hours(.year)), .tap(.work(.month))],
    )
    func `a line is as wide as its texts tell, and never wider`(
        text: Double,
        step: Step,
    ) async throws {
        let source = OfficeSource(clubs: 3)
        let test = try TestSession(source: source) { OfficeSource.choose(in: &$0) }
        await test.follow { !$0.picture.isEmpty }
        test.finish(step)
        let others = try #require(try test.figures().others)
        #expect(others.lines.count == 3)
        for line in others.lines {
            let drawn = Self.drawnWidth(line, of: others, text: text)
            // Room is kept free for wider hours than those of the moment.
            let digits = { (hours: String) in
                SystemFont.width(of: hours, size: 15 * text, weight: .semibold).rounded(.up)
            }
            let free = line.figures.map { figure in
                digits(others.widestHours(of: figure)) - digits(figure.hours.text ?? "")
            }
            let work = others.work.map { OthersRow.width(of: $0, text: text, TextWidths()) } ?? 0
            let width = work + OthersRow.width(of: line, among: others, text: text, TextWidths())
            let more = width - drawn - free.reduce(0, +)
            // A name that is too long ends with a letter, and up to a letter before its limit.
            let isLong = line.figures.contains { $0.name.count > 20 }
            #expect(more > -0.001 && more < (isLong ? 12 * text : 0) + 0.001)
        }
    }

    @Test
    func `the longest line that fits stands there, and never less than two calendars`()
        async throws
    {
        let test = try TestSession()
        await test.follow()
        let others = try #require(try test.figures().others)
        let widths = TextWidths()
        func count(in space: Double) -> Int? {
            OthersLineup(of: others, in: space, text: 1, widths)?.figures.count
        }
        let all = others.lines.map { OthersRow.width(of: $0, among: others, text: 1, widths) }
        #expect(all.map(count) == [4, 3, 2, 1].map { max($0, 2) })
        #expect(all.map { count(in: $0 - 1) } == [3, 2, 2, 2])
        #expect(count(in: 900) == 4 && count(in: 0) == 2)
    }

    @Test
    func `the open calendar has its whole name, and others give way to it`() async throws {
        let test = try await TestSession.club(playing: [1], in: .week)
        let (others, widths) = (try #require(try test.figures().others), TextWidths())
        let opened = others.all.filter(\.isOpen)
        let open = try #require(opened.first)
        func lineup(in space: Double) throws -> OthersLineup {
            try #require(OthersLineup(of: others, in: space, text: 1, widths))
        }
        let all = others.lines.map { OthersRow.width(of: $0, among: others, text: 1, widths) }
        #expect(all.count == 3 && all == all.sorted(by: >))
        for (index, width) in all.enumerated() {
            let exact = try lineup(in: width)
            #expect(exact.line == others.lines[index])
            #expect(exact.hasPeriod && exact.room == nil)
            #expect(exact.figures.contains(open))
        }
        // The time goes once the calendar is alone, and only then the name is cut.
        let short = try lineup(in: all[2] - 1)
        #expect(!short.hasPeriod && short.room == nil && short.line == others.lines[2])
        let name = widths.width(of: open.name, size: 15, weight: .regular).rounded(.up)
        let period = OthersRow.width(ofPeriodIn: others, text: 1, widths) + OthersRow.side
        #expect(try lineup(in: all[2] - period).room == nil)
        #expect(try lineup(in: all[2] - period - 30).room == name - 30)
        #expect(try lineup(in: 0).room == 0)
    }

    @Test
    func `the name of an open calendar keeps its room in a week with many hours`() async throws {
        let source = OfficeSource(clubs: 3)
        let next = TestClock(.wednesday, hour: 12).now + 7 * 86_400
        // One hour in this week, and half an hour more than twelve in the next one.
        for match in 1...12 { source.createMatch("Match", at: next + Double(match) * 3_600) }
        source.createMatch("Match", at: next + 12.5 * 3_600)
        let test = try TestSession(source: source) { OfficeSource.choose(in: &$0) }
        await test.follow { !$0.picture.isEmpty }
        let calendars = try #require(try test.figures().others).all
        test.finish(try #require(calendars.first { $0.name.count > 20 }).step)
        let few = try #require(try test.figures().others)
        test.finish(.move(1))
        let many = try #require(try test.figures().others)
        #expect([few, many].map { $0.all.first(where: \.isOpen)?.hours.text } == ["1", "12.5"])
        // Where the name has room as a whole there is no limit for it.
        let rooms = [few, many]
            .map { others in
                stride(from: 200.0, to: 400, by: 1)
                    .map { OthersLineup(of: others, in: $0, text: 1, TextWidths())?.room }
            }
        #expect(rooms[0] == rooms[1])
        #expect(rooms[0].first != .some(nil) && rooms[0].last == .some(nil))
    }

    @Test
    func `a sign behind the hours of the open calendar closes its events`() async throws {
        let test = try await TestSession.club(playing: [1], in: .week)
        let drawing = try Self.drawing(test, width: 440)
        let (others, widths) = (try #require(try test.figures().others), TextWidths())
        let opened = others.all.filter(\.isOpen)
        let open = try #require(opened.first)
        let before = [(others.name.title, 0.0), (open.name, 0), (open.hours.text ?? "", 1)]
            .map { text, isHours in
                widths.width(of: text, size: 15, weight: isHours > 0 ? .semibold : .regular)
                    .rounded(.up)
            }
        let end =
            test.measures.columns.left + before.reduce(0, +) + 2 * OthersRow.side
            + OtherCalendarText.gap
        let foot = test.measures.heights.calendars
        let sign = CGRect(x: end + 9, y: foot - 8, width: 10, height: 6)
        #expect(drawing.isPainted(in: sign))
        #expect(!drawing.isPainted(in: CGRect(x: end + 1, y: foot - 11, width: 7, height: 11)))
    }

    @Test(arguments: [2, 3])
    func `the calendars stand on one foot with the number of the others`(density: Int) async throws
    {
        let test = try TestSession()
        await test.follow()
        let drawing = try Self.drawing(test, width: 440, density: density)
        let calendars = try #require(drawing.commonFoot(from: 0, to: (440 - 60) * density))
        // The digit alone, because its plus sign has no foot.
        let others = drawing.commonFoot(from: (440 - 30) * density, to: 440 * density)
        #expect(calendars == others)
    }

    @Test(arguments: [(30.0, 30), (90, 50)])
    func `a view takes no more than its limit and no more than it needs`(ideal: Double, end: Int) {
        let view = AtMostLayout(width: 50) {
            Color.black.frame(maxWidth: ideal, maxHeight: 10)
        }
        let drawing = Drawing(of: view, on: .white)
        #expect(drawing.isPainted(end - 1, 5) && !drawing.isPainted(end + 1, 5))
    }

    @Test
    func `the calendars that do not fit are counted at the right edge`() async throws {
        let test = try TestSession()
        await test.follow()
        let others = try #require(try test.figures().others)
        #expect(others.all.count == 4)
        let drawing = try Self.drawing(test, width: 440)
        let heights = test.measures.heights
        let count = CGRect(
            x: 440 - 44,
            y: heights.others,
            width: 36,
            height: heights.strip - heights.others,
        )
        #expect(drawing.isPainted(in: count))
        // The digits keep free the room for the widest hours, so they never touch the count.
        let gap = CGRect(x: 440 - 60, y: heights.others + 1, width: 12, height: count.height - 1)
        #expect(!drawing.isPainted(in: gap))
    }
}
