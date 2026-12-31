public import SwiftUI

#if os(iOS)
    import HoursScreen
#endif

/// The scene that holds the app.
///
/// On the Mac there is one window, and closing it ends the app. A group of windows would let the
/// user open the same evaluation several times.
public struct MainScene: Scene {
    private let session: Session

    #if os(macOS)
        @State
        private var window = WindowState(clock: ContinuousClock())
    #else
        /// What the menu tells of the strip, or nil before the window is there.
        @State
        private var strip: StripValue?
    #endif

    /// The scene itself.
    public var body: some Scene {
        #if os(macOS)
            Window(MainWindow.name, id: MainWindow.id) {
                MainWindow(session: session, window: window)
            }
            .windowToolbarLabelStyle(fixed: .iconOnly)
            .windowResizability(.contentMinSize)
            .defaultSize(width: WindowSize.width, height: WindowSize.height)
            .commands { MainCommands(session: session, window: window) }
        #else
            WindowGroup {
                RootView(session: session)
                    .background { StripWatch(session: session) { strip = $0 } }
            }
            .commands { TimeCommands(session: session, strip: strip ?? session.strip) }
        #endif
    }

    /// Creates the scene.
    ///
    /// - Parameter session: The run of the app that it shows.
    public init(session: Session) {
        self.session = session
        #if os(macOS)
            // There is one window, so the menus need nothing for tabs.
            NSWindow.allowsAutomaticWindowTabbing = false
        #endif
    }
}
