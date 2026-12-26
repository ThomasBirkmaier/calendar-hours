import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The titles in the list for large text")
struct TitlesInListTests {
    /// Draws the group of the other calendars as it is now, as high as it is.
    private static func drawing(of test: TestSession) throws -> Drawing {
        let figures = try test.figures()
        let group = OthersGroup(
            others: try #require(figures.others),
            opened: figures.opened,
        ) { tap in
            Issue.record("Nobody has asked for \(tap).")
        }
        // Without a list that scrolls, its rows would spread over the whole picture.
        let stack = VStack(alignment: .leading, spacing: 0) { group }
            .fixedSize(horizontal: false, vertical: true)
        return Drawing(of: stack, on: .white, width: 390, height: 1_200)
    }

    /// Creates a session in which all calendars have a role.
    private static func workOnly() async throws -> TestSession {
        let source = OfficeSource()
        for (title, hour) in [("Focus", 10), ("Review", 12)] {
            source.createWork(title, at: TestClock(.wednesday, hour: hour).now)
        }
        let test = try TestSession(source: source) { OfficeSource.choose(in: &$0) }
        await test.follow { !$0.picture.isEmpty }
        test.rest()
        return test
    }

    /// Returns how dark the text is that stands on a foot, from 0 for black.
    private static func tone(of foot: Int, in drawing: Drawing) throws -> UInt8 {
        let box = CGRect(x: 0, y: foot - 14, width: 200, height: 14)
        return try #require(drawing.contents(of: box).min())
    }

    @Test
    func `a calendar shows its titles, and the open one its days`() async throws {
        let test = try await TestSession.club(with: ["Training": [1, 2]], in: .week)
        let calendar = try #require(test.session.screen.place.open)
        let closed = try Self.drawing(of: test).foot
        test.finish(title: "Training")
        let opened = try Self.drawing(of: test).foot
        // Two days come out, each with its name and the times of its event.
        #expect(opened > closed + 4 * 14)
        test.finish(title: "Training")
        #expect(try Self.drawing(of: test).foot == closed)
        test.finish(.tap(calendar))
        // Each title is a row for a finger.
        #expect(try Self.drawing(of: test).foot <= closed - 2 * 44)
    }

    @Test
    func `the only title shows its events without a tap`() async throws {
        let test = try await TestSession.club(playing: [1, 2], in: .week)
        let page = try test.events().page
        let rows = CalendarRows(page: page) { tap in
            Issue.record("Nobody has asked for \(tap).")
        }
        let view = rows.fixedSize(horizontal: false, vertical: true)
        let drawing = Drawing(of: view, on: .white, width: 390, height: 600)
        // Its row, and three days with a name and a time.
        #expect(drawing.feet(from: 0, to: 200).count == 1 + 3 * 2)
    }

    @Test
    func `the work is the first row while a month is open, also alone`() async throws {
        let test = try await Self.workOnly()
        #expect(try test.figures().others == nil)
        test.finish(.tap(.hours(.month)))
        // The name of the month and the word.
        let closed = try Self.drawing(of: test)
        #expect(closed.feet(from: 0, to: 390).count == 2)
        let work = try #require(try test.figures().others?.work)
        test.finish(work.step)
        let opened = try Self.drawing(of: test)
        #expect(opened.foot >= closed.foot + 2 * 44)
        // The word and the titles are as dark as in the picture, and the name of the month is not.
        let tones = try opened.feet(from: 0, to: 200).map { try Self.tone(of: $0, in: opened) }
        #expect(tones.count == 4 && tones.dropFirst().allSatisfy { $0 + 40 < tones[0] })
    }

    @Test
    func `the whole list has the work also without other calendars`() async throws {
        let test = try await Self.workOnly()
        test.finish(.tap(.hours(.month)))
        let foot = {
            let list = HomeList(
                figures: try test.figures(),
                unit: test.session.screen.place.unit,
                strip: test.session.strip,
                formats: test.session.formats,
            ) { tap in
                Issue.record("Nobody has asked for \(tap).")
            }
            return Drawing(of: list.content, on: .white, width: 390, height: 2_600).foot
        }
        let closed = try foot()
        test.finish(try #require(try test.figures().others?.work).step)
        // Two titles come, and only what has been worked up to today can go.
        #expect(try foot() > closed + 44)
    }

    @Test
    func `the work stands before the calendars, with its titles between them`() async throws {
        let test = try TestSession()
        await test.follow()
        test.finish(.tap(.hours(.month)))
        let closed = try Self.drawing(of: test)
        test.finish(try #require(try test.figures().others?.work).step)
        let opened = try Self.drawing(of: test)
        let feet = [closed, opened].map { $0.feet(from: 0, to: 200) }
        // The name of the month and the word stay where they are, and all calendars go down.
        let growth = opened.foot - closed.foot
        #expect(growth >= 44 && feet[0].count > 2)
        #expect(zip(feet[0], feet[1]).prefix(2).allSatisfy { abs($0 - $1) <= 1 })
        #expect(
            feet[1].suffix(feet[0].count - 2)
                == ArraySlice(feet[0].dropFirst(2).map { $0 + growth })
        )
    }

    @Test
    func `a title with one event says its day, beside its name or below it`() async throws {
        let test = try await TestSession.club(
            with: ["Dinner": [3], "Training": [1, 2]],
            in: .month,
        )
        let page = try test.events().page
        let titles = try test.titles()
        let place = try #require(titles.firstIndex { $0.name == "Dinner" })
        #expect(titles[place].day != nil)
        let drawing = { (width: Int) in
            let rows = CalendarRows(page: page) { tap in
                Issue.record("Nobody has asked for \(tap).")
            }
            let view = rows.fixedSize(horizontal: false, vertical: true)
            return Drawing(of: view, on: .white, width: width, height: 600)
        }
        let wide = drawing(390)
        let foot = wide.feet(from: 0, to: 390)[place]
        // The name ends far before the middle, and the hours take only the last points.
        #expect(wide.isPainted(in: CGRect(x: 200, y: foot - 14, width: 175, height: 14)))
        // The two titles with a single event have three lines there.
        #expect(
            drawing(120).feet(from: 0, to: 120).count == wide.feet(from: 0, to: 390).count + 4
        )
    }
}
