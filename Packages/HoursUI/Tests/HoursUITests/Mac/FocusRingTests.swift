import AppKit
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The ring around what has the focus", .timeLimit(.minutes(1)))
struct FocusRingTests {
    /// A box that takes the focus when it appears.
    private struct Stage: View {
        /// What says whether the ring is seen.
        let isByKeys: Bool
        let isInFront: Bool
        @FocusState
        private var stop: ContentStop?

        var body: some View {
            Color.clear
                .focusable(interactions: .edit)
                .stands(for: .strip, in: $stop)
                .modifier(FocusRing(stop: .strip, form: Rectangle()))
                .padding(20)
                .onAppear { stop = .strip }
                .environment(\.contentStop, $stop)
                .environment(\.showsFocus, isByKeys)
                .environment(\.isInFront, isInFront)
        }

        init(isByKeys: Bool, isInFront: Bool) {
            self.isByKeys = isByKeys
            self.isInFront = isInFront
        }
    }

    private func draw(_ stage: Stage) async throws -> Drawing {
        let window = NSWindow(
            contentRect: CGRect(x: 0, y: 0, width: 100, height: 80),
            styleMask: [.titled],
            backing: .buffered,
            defer: false,
        )
        window.isReleasedWhenClosed = false
        let host = NSHostingView(rootView: stage)
        window.contentView = host
        host.layoutSubtreeIfNeeded()
        try await Task.sleep(for: .milliseconds(50))
        return try Drawing(of: host, on: .white)
    }

    @Test
    func `it lies clear of the box, and only once somebody goes by keys`() async throws {
        let ring = try await draw(Stage(isByKeys: true, isInFront: true))
        #expect(ring.isPainted(in: CGRect(x: 16, y: 16, width: 68, height: 2)))
        #expect(!ring.isPainted(in: CGRect(x: 18, y: 18, width: 64, height: 44)))
        let start = try await draw(Stage(isByKeys: false, isInFront: true))
        #expect(!start.isPainted(in: CGRect(x: 0, y: 0, width: 100, height: 80)))
    }

    @Test
    func `a window behind others has none`() async throws {
        let behind = try await draw(Stage(isByKeys: true, isInFront: false))
        #expect(!behind.isPainted(in: CGRect(x: 0, y: 0, width: 100, height: 80)))
    }

    @Test
    func `around the glass it keeps the form of the glass, wherever the view lies`() {
        let box = CGRect(x: 40, y: 30, width: 60, height: 200)
        let form = GlassRing.Form(box: box, radius: 14)
        let nowhere = CGRect.zero
        #expect(form.path(in: nowhere).boundingRect == box)
        let around = form.inset(by: -3).path(in: nowhere)
        #expect(around.boundingRect == CGRect(x: 37, y: 27, width: 66, height: 206))
        // The corners grow with it, so that the space between both is the same everywhere.
        #expect(!around.contains(CGPoint(x: 41, y: 31)))
        #expect(around.contains(CGPoint(x: 43, y: 33)))
    }

    // One that the system makes without a view cannot hand anything on, and says so each time.
    @Test
    func `outside of the content nothing hands the focus on`() {
        #expect(EnvironmentValues().contentStop == nil)
        #expect(!EnvironmentValues().showsFocus)
    }
}
