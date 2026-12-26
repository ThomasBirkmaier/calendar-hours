import AppKit
import HoursCore
import HoursDevice
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The window of the settings at the first start", .timeLimit(.minutes(1)))
struct FirstSettingsTests {
    private let host: SettingsHost

    init() throws {
        let source = InventedSource(today: .wednesday, work: InventedSettings.empty.work)
        host = SettingsHost(try TestSession(source: source) { $0 = SettingsDocument() })
    }

    /// Returns a window that nobody sees, as only in one something moves by itself.
    private func window(around view: NSView) -> NSWindow {
        let window = NSWindow()
        window.isReleasedWhenClosed = false
        window.contentView?.addSubview(view)
        return window
    }

    private func picture(of view: NSHostingView<SettingsWindow>) throws -> [UInt8] {
        try Drawing(of: view, on: .white).contents(of: view.bounds)
    }

    @Test
    func `what is found while it is open stands as if it had always been there`() async throws {
        let last = window(around: host.settings)
        try await host.draw()
        await host.test.follow { $0.figures(at: $0.restsFrom)?.year.hours.actual.content != nil }
        while host.page?.introduction == nil { try await host.draw() }
        let other = NSHostingView(
            rootView: SettingsWindow(session: host.test.session, window: host.window)
        )
        let next = window(around: other)
        other.setFrameSize(other.fittingSize)
        var tries = 0
        while try picture(of: host.settings) != picture(of: other), tries < 60 {
            tries += 1
            other.setFrameSize(other.fittingSize)
            try await host.draw()
        }
        #expect(tries < 60 && last != next)
    }
}
