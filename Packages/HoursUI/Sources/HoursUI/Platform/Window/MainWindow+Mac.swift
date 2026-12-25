#if os(macOS)
    import HoursScreen
    import SwiftUI

    /// What the window of the Mac shows: the screen, and above it a bar without a ground of its
    /// own.
    struct MainWindow: View {
        /// The name of the app, which the window has as long as it shows no week.
        static let name = "Calendar Hours"

        /// The run of the app that is shown.
        let session: Session
        /// What the bar and the menus tell of the screen.
        let window: WindowState
        /// The height of the bar.
        @State
        private var top: CGFloat = 0
        @Environment(\.openURL)
        private var openURL

        var body: some View {
            let week = window.bar.figures?.week.name
            RootView(session: session)
                .environment(window.bar)
                .modifier(FrontWatch())
                .background { PlaceWatch(session: session, window: window) }
                .frame(
                    minWidth: WindowSize.leastWidth,
                    minHeight: max(WindowSize.leastHeight - top, 0),
                )
                .onGeometryChange(for: CGFloat.self, of: \.safeAreaInsets.top) { top = $0 }
                .navigationTitle(Text(verbatim: week?.title ?? Self.name))
                .navigationSubtitle(Text(verbatim: week?.dates ?? ""))
                .toolbar {
                    WindowToolbar(
                        figures: window.bar.figures,
                        notices: window.notices,
                        take: { session.take($0, opening: openURL) },
                        closeRules: session.closeRules,
                    )
                }
                .toolbarBackgroundVisibility(.hidden, for: .windowToolbar)
        }
    }
#endif
