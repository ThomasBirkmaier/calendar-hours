import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("What stands above the strip in a narrow window")
struct WindowColumnTests {
    /// How high the title bar is drawn here.
    private static let bar = 10.0

    private let phone: TestSession
    private let window: TestSession

    init() async throws {
        (phone, window) = (try TestSession(), try TestSession())
        for test in [phone, window] { await test.follow() }
        let size = Size(width: 440, height: 860)
        window.session.adapt(to: Room(size: size, hasTitleBar: true), reducesMotion: false)
    }

    /// Draws everything above the strip below an empty title bar.
    private static func drawing(of test: TestSession) throws -> Drawing {
        let home = try test.homeView().frame(height: 860).padding(.top, bar)
        return Drawing(of: home, on: .white, width: 440, height: 870)
    }

    /// Returns how many words stand on a line of the hours or of the days on site, where free
    /// columns part two of them.
    private static func words(
        of test: TestSession,
        on foot: Double,
        in columns: ClosedRange<Double>,
    ) throws -> Int {
        let drawing = try drawing(of: test)
        let isDark = (Int(columns.lowerBound)..<Int(columns.upperBound))
            .map { column in
                let line = CGRect(x: Double(column), y: bar + foot - 12, width: 1, height: 12)
                return drawing.isPainted(in: line)
            }
        return isDark.indices
            .count { isDark[$0] && !isDark[$0...].prefix(6).dropFirst().contains(true) }
    }

    /// Returns how many words stand on the line of the hours of the week.
    private func hours(of test: TestSession) throws -> Int {
        let measures = test.measures
        let columns = measures.columns.left...measures.columns.line - 4
        return try Self.words(of: test, on: measures.heights.figure, in: columns)
    }

    @Test
    func `the title bar has the name of the week, so nothing stands above its figure`() throws {
        let lines = try [phone, window]
            .map { test in
                let figure = Self.bar + test.measures.heights.figure
                let feet = try Self.drawing(of: test).feet(from: 0, to: 300)
                return feet.count { Double($0) < figure }
            }
        #expect(lines == [1, 0])
    }

    @Test
    func `the sign behind the target stays while the week is open, because it closes it`() throws {
        var ways: [[Int]] = []
        for test in [phone, window] {
            let rest = try hours(of: test)
            test.finish(.tap(.hours(.week)))
            let open = try hours(of: test)
            test.finish(.tap(.hours(.month)))
            ways.append([open - rest, try hours(of: test) - rest])
        }
        // The difference comes with the days, and on an iPhone the sign goes.
        #expect(ways == [[0, -1], [1, -1]])
    }

    @Test
    func `the sign that closes the days on site stands behind the words below their bar`() throws {
        let words = try [phone, window]
            .map { test in
                test.finish(.tap(.attendance(.week)))
                let (measures, columns) = (test.measures, test.measures.columns)
                let foot = measures.heights.line + HomeDesign.Week.split
                let line = columns.share...columns.shareEnd
                return try Self.words(of: test, on: foot, in: line)
            }
        #expect(words[0] > 0 && words[1] == words[0] + 1)
    }

    @Test
    func `the frame of the open week reaches behind the title bar`() throws {
        let edge = CGRect(x: 100, y: 0, width: 100, height: Self.bar)
        let rest = try Self.drawing(of: window)
        window.finish(.tap(.hours(.week)))
        let open = try Self.drawing(of: window)
        // The frame is thinner than a point.
        #expect(Set(rest.contents(of: edge)).count == 1)
        #expect(Set(open.contents(of: edge)).count > 1)
    }
}
