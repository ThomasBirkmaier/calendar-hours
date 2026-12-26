import AppKit
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The time with the commute in a page and in a sheet", .timeLimit(.minutes(1)))
struct WideCommuteTests {
    /// A sheet in which two days of the week are too low for one more line.
    private static let low = CGRect(x: 0, y: 0, width: 1_120, height: 600)

    private let test: TestSession

    init() async throws {
        test = try TestSession()
        await test.follow()
    }

    /// Draws everything above the strip.
    private func drawing(_ window: CGRect) throws -> Drawing {
        Drawing(
            of: try test.homeView(),
            on: .white,
            width: Int(window.width),
            height: Int(window.height),
        )
    }

    /// Returns where the first letters on a line stand, or the last ones at its end.
    private func box(on foot: Double, _ columns: Columns, atEnd: Bool = false) -> CGRect {
        CGRect(x: atEnd ? columns.hours - 60 : columns.left, y: foot - 9, width: 60, height: 9)
    }

    @Test(arguments: WideWindow.allCases)
    func `below the week it stands with nothing open`(window: WideWindow) throws {
        window.open(test)
        let measures = test.measures
        #expect(try test.figures().week.hours.withCommute != nil && measures.commute.opacity == 1)
        let box = box(on: measures.commute.foot, measures.columns)
        #expect(box.minY > measures.heights.figure)
        #expect(try drawing(window.box).isPainted(in: box))
    }

    @Test(arguments: WideWindow.allCases, [Period.Unit.month, .year])
    func `below a month and a year it stands in their own columns`(
        window: WideWindow,
        unit: Period.Unit,
    ) throws {
        window.open(test)
        let place = { unit == .month ? test.measures.month : test.measures.year }
        #expect(place().commute.opacity == 0)
        test.finish(.tap(.hours(unit)))
        let row = place()
        #expect(row.commute.opacity == 1 && row.commute.note == 1)
        #expect(row.columns.left > test.measures.columns.left || window == .page && unit == .month)
        #expect(try drawing(window.box).isPainted(in: box(on: row.commute.foot, row.columns)))
    }

    /// Opens the year in a low sheet and returns the place of its row.
    private func openLowYear() -> PeriodPlace {
        let size = Size(width: Self.low.width, height: Self.low.height)
        let room = Room(size: size, hasTitleBar: true)
        test.session.adapt(to: room, reducesMotion: false)
        test.finish(.tap(.hours(.year)))
        return test.measures.year
    }

    /// Returns the words for the target of today alone.
    private func target(_ today: UpToToday, hasCommute: Bool, _ row: PeriodPlace) -> some View {
        Board {
            TargetToday(
                today: today,
                hasCommute: hasCommute,
                place: row,
                measures: test.measures,
            )
        }
    }

    /// Draws one view of the low sheet alone.
    private func alone(_ view: some View) -> Drawing {
        let (width, height) = (Int(Self.low.width), Int(Self.low.height))
        return Drawing(of: view, on: .white, width: width, height: height)
    }

    @Test
    func `in the year of a low sheet it takes the place of the target of today`() throws {
        let row = openLowYear()
        #expect(row.commute.besideName == 1 && row.commute.note == 0)
        let year = try test.figures().year
        let today = try #require(year.upToToday)
        let line = box(on: row.height(of: \.note), row.columns, atEnd: true)
        #expect(alone(target(today, hasCommute: false, row)).isPainted(in: line))
        #expect(!alone(target(today, hasCommute: true, row)).isPainted(in: line))
        let words = WithCommute(
            text: year.hours.withCommute,
            place: row.commute,
            columns: row.columns,
            footOfName: row.height(of: \.note),
        )
        let drawn = alone(Board { words })
        #expect(drawn.isPainted(in: line))
        #expect(!drawn.isPainted(in: box(on: row.commute.foot, row.columns)))
        #expect(try drawing(Self.low).contents(of: line) == drawn.contents(of: line))
    }

    @Test
    func `the target of today is not seen for a moment before it as the year opens`() async throws {
        let closed = try #require(try test.figures().year.upToToday)
        let row = openLowYear()
        let open = try #require(try test.figures().year.upToToday)
        #expect(closed.text == nil && open.text != nil)
        let line = box(on: row.height(of: \.note), row.columns, atEnd: true)
        // Without a commute the words come, so a picture on their way shows what is seen of them.
        for hasCommute in [false, true] {
            let host = NSHostingView(rootView: target(closed, hasCommute: false, row))
            host.frame = Self.low
            let window = NSWindow()
            window.isReleasedWhenClosed = false
            window.contentView?.addSubview(host)
            host.layoutSubtreeIfNeeded()
            try await Task.sleep(for: .seconds(0.05))
            host.rootView = target(open, hasCommute: hasCommute, row)
            var isSeen = false
            for _ in 0..<10 {
                try await Task.sleep(for: .seconds(0.02))
                let points = try Drawing(of: host, on: .white).contents(of: line)
                isSeen = isSeen || points.contains { $0 < 255 }
            }
            host.removeFromSuperview()
            #expect(isSeen != hasCommute)
        }
    }
}
