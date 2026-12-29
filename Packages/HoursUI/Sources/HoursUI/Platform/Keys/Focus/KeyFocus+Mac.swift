#if os(macOS)
    import AppKit
    import Foundation
    import HoursCore
    import HoursScreen
    import OSLog
    import SwiftUI

    /// Lets the views in a window hand on the focus and see whether the person goes by keys.
    ///
    /// The keys go to the sentences of the settings as soon as these open, and back to where they
    /// were once these close.
    struct KeyFocus: ViewModifier {
        /// What has the focus.
        let stop: FocusState<ContentStop?>.Binding
        /// The session that is seen.
        let session: Session
        @State
        private var sight = KeySight()
        /// What had the focus before the settings opened, or nil without any.
        @State
        private var before: ContentStop?
        /// The question that has been open last since then, or nil before the first one.
        @State
        private var question: Place.Question?

        /// The word of the settings to which the keys go when what has the focus is gone, or nil
        /// while they are closed: the one with the last question, or else the first one.
        private var word: ContentStop? {
            guard case .settings(let open) = session.screen.place.open else { return nil }
            return .button(.step(.tap(.settings(open ?? question ?? .calendars(.work)))))
        }

        /// The question of the word that shows the focus, or nil without one.
        private var asked: Place.Question? {
            guard sight.isByKeys, case .button(.step(let step)) = stop.wrappedValue else {
                return nil
            }
            return step.question
        }

        func body(content: Content) -> some View {
            content
                .environment(\.contentStop, stop)
                .environment(\.showsFocus, sight.isByKeys)
                .onAppear {
                    sight.watch()
                    KeyOrder.watch()
                }
                .onDisappear { sight.end() }
                .modifier(FocusKeeper(stop: stop, word: word, session: session))
                .onChange(of: stop.wrappedValue, tell)
                .onChange(of: asked) { session.read(asked, by: .keys) }
                .onChange(of: session.screen.place.open) { _, open in
                    question = if case .settings(let next) = open { next ?? question } else { nil }
                }
                .onChange(of: session.screen.place.isInSettings) { _, isOpen in
                    if UserDefaults.standard.bool(forKey: "stay") { return }
                    let next = isOpen ? word : before ?? .strip
                    before = isOpen ? stop.wrappedValue : nil
                    stop.wrappedValue = next
                }
        }

        private func tell(_ last: ContentStop?, _ next: ContentStop?) {
            let holder = NSApplication.shared.keyWindow?.firstResponder
            let words = "from \(name(last)) to \(name(next)) at \(name(holder))"
            Logger(subsystem: "focus", category: "focus").notice("\(words, privacy: .public)")
        }

        private func name(_ value: (some Any)?) -> String {
            value.map { String(describing: $0) } ?? "nothing"
        }
    }
#endif
