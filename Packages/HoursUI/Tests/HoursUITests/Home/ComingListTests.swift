import AppKit
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The list of all other calendars as it comes")
struct ComingListTests {
    private static let area = CGRect(x: 0, y: 0, width: 440, height: 860)
    private let test: TestSession

    init() async throws {
        test = try TestSession()
        await test.follow()
    }

    /// Returns the other calendars as the home screen has them now.
    private func page() throws -> some View {
        let others = try #require(try test.figures().others)
        let view = OthersView(
            name: others.name.title,
            others: others,
            lineup: test.measures.lineup(of: others, test.session.widths),
            closing: test.measures.isListed ? .tap(.others(.week)) : nil,
            stage: test.measures.isListed ? .list : .line,
            measures: test.measures,
            turn: { Issue.record("Nobody has turned a page.") },
            take: { Issue.record("Nobody has asked for \($0).") },
        )
        return Board { view }
            .frame(width: Self.area.width, height: Self.area.height, alignment: .topLeading)
            .background(.white)
    }

    // In the second case the list has been open before, and one of its pages was turned.
    @Test(arguments: [false, true])
    func `no row is seen before its time, so none stands over the line that still goes`(
        opensAnew: Bool
    ) throws {
        let host = try NSHostingView(rootView: page())
        host.frame = Self.area
        // Shows how it all is now, and gives the first picture of it.
        func shown() throws -> Drawing {
            host.rootView = try page()
            return try Drawing(of: host, on: .white)
        }
        _ = try shown()
        if opensAnew {
            for _ in 1...2 {
                test.finish(.tap(.others(.week)))
                if test.measures.isListed { test.session.turnList() }
                _ = try shown()
            }
        }
        test.finish(.tap(.others(.week)))
        let drawing = try shown()
        let cells = test.measures.cells.map { CGRect($0) }
        #expect(cells.count == 4 && test.measures.isListed && test.measures.page == 0)
        for cell in cells {
            let hours = CGRect(x: cell.maxX - 14, y: cell.minY, width: 14, height: cell.height)
            #expect(!drawing.isPainted(in: hours), "\(cell)")
        }
    }
}
