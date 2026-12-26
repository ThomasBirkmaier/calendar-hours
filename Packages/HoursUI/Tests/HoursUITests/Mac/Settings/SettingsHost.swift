import AppKit
import HoursScreen
import SwiftUI

@testable import HoursUI

/// The window with the figures and that of the settings, as a run of the app has them.
///
/// Nobody sees them, and the system opens neither of them.
@MainActor
struct SettingsHost {
    let test: TestSession
    let window = WindowState()
    let settings: NSHostingView<SettingsWindow>
    private let figures: NSHostingView<MainWindow>

    /// The height that the settings want to have now.
    var height: Double { settings.fittingSize.height }
    /// What the settings say, or nil while they are closed.
    var page: SettingsPage? { window.bar.figures?.settingsBeside }

    init(_ test: TestSession) {
        self.test = test
        settings = NSHostingView(
            rootView: SettingsWindow(session: test.session, window: window)
        )
        figures = NSHostingView(rootView: MainWindow(session: test.session, window: window))
        figures.frame = CGRect(x: 0, y: 0, width: 440, height: 860)
    }

    /// Draws both until the settings are as high as told, which a question reaches by and by.
    func wait(for height: Double) async throws {
        while abs(self.height - height) > 0.5 { try await draw() }
    }

    /// Draws both, which also runs what they do after a change.
    func draw() async throws {
        test.rest()
        for _ in 0...1 {
            figures.layoutSubtreeIfNeeded()
            settings.setFrameSize(CGSize(width: 440, height: height))
            settings.layoutSubtreeIfNeeded()
            try await Task.sleep(for: .milliseconds(20))
        }
    }
}
