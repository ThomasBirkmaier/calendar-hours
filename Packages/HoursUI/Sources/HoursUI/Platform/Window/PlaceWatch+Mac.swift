#if os(macOS)
    import HoursScreen
    import SwiftUI

    /// Tells the menus where the person is, and the bar and VoiceOver what the app has to say.
    ///
    /// It is a view of its own, because it is asked anew in every frame while something moves.
    struct PlaceWatch: View {
        /// What there is to say.
        private struct Talk: Equatable {
            let texts: [String]
            /// Whether every reason to say something can be seen.
            let isAll: Bool
        }

        /// The run of the app that is shown.
        let session: Session
        /// What the menus tell of the screen.
        let window: WindowState
        @State
        private var announcer = Announcer()

        private var notices: [Notice] {
            session.missingAccess?.notices ?? window.bar.figures?.notices ?? []
        }

        private var rows: [NoticeRow] { NoticeRow.rows(of: notices, in: session.screen.room) }

        private var talk: Talk {
            let figures = window.bar.figures
            var texts = notices.map(\.words.spoken)
            if case .cause(let cause) = figures?.week.note { texts.insert(cause.spoken, at: 0) }
            // A notice is seen only in the present week, and a cause only without the settings.
            let isHome = figures?.today == nil && figures?.settingsPage == nil
            return Talk(texts: texts, isAll: session.missingAccess != nil || isHome)
        }

        var body: some View {
            Color.clear
                .onChange(of: session.screen.place, initial: true) { window.place = $1 }
                .onChange(of: session.strip, initial: true) { window.strip = $1 }
                .onChange(of: rows, initial: true) { window.notices = $1 }
                .onChange(of: talk, initial: true) { _, talk in
                    for text in announcer.news(in: talk.texts, isAll: talk.isAll) {
                        AccessibilityNotification.Announcement(text).post()
                    }
                }
        }
    }
#endif
