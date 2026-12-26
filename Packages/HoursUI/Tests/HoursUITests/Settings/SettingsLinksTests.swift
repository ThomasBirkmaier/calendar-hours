import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The last line of the settings")
struct SettingsLinksTests {
    /// The line in a page that has much more height than it needs.
    private static func drawing(_ links: [TapText], width: Double) -> Drawing {
        let line = SettingsLinks(links: links) { Issue.record("Nobody has asked for \($0).") }
        let page = VStack(spacing: 0) {
            line
            Color.black
        }
        return Drawing(of: page.frame(width: width), on: .white, width: 400, height: 200)
    }

    /// Returns the first row of the page below the line.
    private static func foot(of links: [TapText], width: Double) -> Int? {
        let drawing = drawing(links, width: width)
        return (0..<200).first { drawing.brightness(0, $0) < 60 }
    }

    @Test
    func `the words stand side by side, or below each other where the room is too small`() throws {
        let session = try TestSession(access: .denied).session
        let links = try #require(session.missingAccess).links
        #expect(links.count == 2)
        #expect(Self.foot(of: links, width: 335) == 40)
        #expect(Self.foot(of: links, width: 200) == 80)
    }
}
