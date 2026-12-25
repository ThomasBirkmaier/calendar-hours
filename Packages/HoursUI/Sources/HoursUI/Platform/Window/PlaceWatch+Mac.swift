#if os(macOS)
    import HoursScreen
    import SwiftUI

    /// Tells the menus where the person is, and the bar and VoiceOver what the app has to say.
    ///
    /// It is a view of its own, because it is asked anew in every frame while something moves.
    struct PlaceWatch: View {
        /// The run of the app that is shown.
        let session: Session
        /// What the menus tell of the screen.
        let window: WindowState

        private var notices: [Notice] {
            session.missingAccess?.notices ?? window.bar.figures?.notices ?? []
        }

        /// Why figures are absent, or nil.
        private var cause: String? {
            if case .cause(let cause) = window.bar.figures?.week.note { cause.title } else { nil }
        }

        var body: some View {
            Color.clear
                .onChange(of: session.screen.place, initial: true) { window.place = $1 }
                .onChange(of: session.strip, initial: true) { window.strip = $1 }
                .onChange(of: notices, initial: true) { window.notices = $1 }
                .onChange(of: notices.map(\.words.spoken), initial: true, tell)
                .onChange(of: [cause].compactMap(\.self), initial: true, tell)
        }

        /// Returns what of the present texts was not there before.
        ///
        /// Both are the same at the start.
        static func news(_ last: [String], _ texts: [String]) -> [String] {
            last == texts ? texts : texts.filter { !last.contains($0) }
        }

        private func tell(_ last: [String], _ texts: [String]) {
            for text in Self.news(last, texts) {
                AccessibilityNotification.Announcement(text).post()
            }
        }
    }
#endif
