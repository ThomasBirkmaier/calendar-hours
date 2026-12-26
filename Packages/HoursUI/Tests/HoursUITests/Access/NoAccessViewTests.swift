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
        return rows(of: view.content)
    }

    private func rows(of view: some View) -> [Int] {
        let drawing = Drawing(of: view, on: .white, width: 440, height: 860)
        return (0..<860).filter { drawing.contents(of: $0).contains { $0 < 150 } }
    }

    /// Returns how far the box of the last words goes on below them.
    private func air() throws -> Int {
        let page = try #require(try TestSession(access: .denied).session.missingAccess)
        let line = SettingsLinks(links: page.links) { Issue.record("Nobody has asked for \($0).") }
        return Int(SettingsDesign.Links.height) - 1 - (try #require(rows(of: line).last))
    }

    @Test
    func `it stands in the middle of a window with the box of its last words`() throws {
        let (rows, air) = (try rows(.window), try air())
        let (head, foot) = (try #require(rows.first), try #require(rows.last) + air)
        #expect((5...15).contains(air))
        #expect(abs(head + foot - 859) <= 2)
    }

    @Test
    func `what does not fit goes on to the lower edge, so that nobody misses it`()
        async throws
    {
        let page = try #require(try TestSession(access: .denied).session.missingAccess)
        let view = NoAccessView(page: page, notices: [], foot: nil, sizes: .screen) { tap in
            Issue.record("Nobody has asked for \(tap).")
        }
        // At one of these heights, a line or the button lies across the edge.
        let windows = stride(from: 200, to: 300, by: 20)
            .map { HiddenWindow(view, size: CGSize(width: 440, height: $0)) }
        // The page comes slowly.
        try await Task.sleep(for: .seconds(1))
        let drawings = try windows.map { try $0.drawing() }
        #expect(drawings.contains { $0.foot == $0.height })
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
