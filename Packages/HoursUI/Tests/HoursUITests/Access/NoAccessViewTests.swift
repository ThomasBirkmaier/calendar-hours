import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The page without calendar access")
struct NoAccessViewTests {
    /// Returns the rows of a screen of 440 by 860 in which something dark is painted.
    private func rows(_ sizes: AccessSizes) throws -> [Int] {
        let page = try #require(try TestSession(access: .denied).session.missingAccess)
        let view = NoAccessView(page: page, notices: [], foot: .zero, sizes: sizes) { tap in
            Issue.record("Nobody has asked for \(tap).")
        }
        let drawing = Drawing(of: view.content, on: .white, width: 440, height: 860)
        return (0..<860).filter { drawing.contents(of: $0).contains { $0 < 150 } }
    }

    @Test
    func `it stands in the middle of a window`() throws {
        let rows = try rows(.window)
        #expect(abs(try #require(rows.first) + (try #require(rows.last)) - 859) <= 2)
    }

    @Test
    func `it is lower in a window, where a pointer needs less room than a finger`() throws {
        #expect(try rows(.window).count < rows(.screen).count)
        let session = try TestSession(access: .denied).session
        #expect(session.missingAccess?.cause.button.text == "Open Settings")
        session.adapt(
            to: Room(size: Size(width: 1_120, height: 720), hasTitleBar: true),
            reducesMotion: false,
        )
        #expect(session.missingAccess?.cause.button.text == "Open System Settings")
    }
}
