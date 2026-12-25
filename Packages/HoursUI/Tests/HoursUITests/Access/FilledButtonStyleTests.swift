import AppKit
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The filled button")
struct FilledButtonStyleTests {
    private static func height(scale: Double) -> Double {
        let button = Button("Open Settings") { Issue.record("Nobody has pressed it.") }
            .buttonStyle(FilledButtonStyle())
            .environment(\.textScale, scale)
        return NSHostingView(rootView: button).fittingSize.height
    }

    @Test
    func `the button grows with its words and keeps its air`() {
        #expect(Self.height(scale: 1) == 50)
        #expect(Self.height(scale: 3) > 3 * 17 + 2 * 14)
    }
}
