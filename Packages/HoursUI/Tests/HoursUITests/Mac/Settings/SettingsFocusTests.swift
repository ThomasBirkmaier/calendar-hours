import AppKit
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("Where the keys go as the settings open and close", .timeLimit(.minutes(1)))
struct SettingsFocusTests {
    /// Notes what has the focus.
    @MainActor
    private final class Note {
        var stop: ContentStop?
        /// Whether the system leads the keys to buttons.
        var leadsToButtons = true

        deinit {
            // Nothing has to be given back.
        }
    }

    /// A figure, the strip and, while the settings are open, two of their words.
    private struct Stage: View {
        static let figure = ContentStop.figure(.hours(.month))

        let session: Session
        let note: Note
        @FocusState
        private var stop: ContentStop?

        var body: some View {
            VStack {
                box(Self.figure)
                box(.strip)
                if session.screen.place.isInSettings {
                    box(SettingsFocusTests.word(.calendars(.work)))
                    box(SettingsFocusTests.word(.goal))
                }
            }
            .onAppear { stop = Self.figure }
            .modifier(KeyFocus(stop: $stop, session: session) { note.leadsToButtons })
            .onChange(of: stop) { note.stop = $1 }
        }

        init(session: Session, note: Note) {
            self.session = session
            self.note = note
        }

        private func box(_ stop: ContentStop) -> some View {
            Color.clear.focusable(interactions: .edit).stands(for: stop, in: $stop)
        }
    }

    private let test: TestSession
    private let note = Note()
    private let window: NSWindow

    private var session: Session { test.session }

    init() async throws {
        test = try TestSession()
        await test.follow()
        window = NSWindow(
            contentRect: CGRect(x: 0, y: 0, width: 200, height: 200),
            styleMask: [.titled],
            backing: .buffered,
            defer: false,
        )
        window.isReleasedWhenClosed = false
        let host = NSHostingView(rootView: Stage(session: test.session, note: note))
        window.contentView = host
        host.layoutSubtreeIfNeeded()
        await reach(Stage.figure)
    }

    /// Returns the word of the settings that opens a question.
    private static func word(_ question: Place.Question) -> ContentStop {
        .button(.step(.tap(.settings(question))))
    }

    /// Waits until something has the focus.
    private func reach(_ stop: ContentStop) async {
        while note.stop != stop {
            guard (try? await Task.sleep(for: .milliseconds(20))) != nil else { return }
        }
    }

    @Test
    func `they go to the first sentence, and then back to where they were`() async {
        session.take(.tap(.settings(nil)))
        await reach(Self.word(.calendars(.work)))
        session.take(.back)
        await reach(Stage.figure)
        #expect(note.stop == Stage.figure)
    }

    @Test
    func `a question that opens with the settings gets them at once`() async {
        session.take(.tap(.settings(.goal)))
        await reach(Self.word(.goal))
        #expect(session.screen.place.isInSettings)
    }

    @Test
    func `they stay where they are when the system leads them to no button`() async {
        note.leadsToButtons = false
        session.take(.tap(.settings(nil)))
        try? await Task.sleep(for: .milliseconds(200))
        #expect(session.screen.place.isInSettings && note.stop == Stage.figure)
        session.take(.back)
        try? await Task.sleep(for: .milliseconds(200))
        #expect(note.stop == Stage.figure)
    }
}
