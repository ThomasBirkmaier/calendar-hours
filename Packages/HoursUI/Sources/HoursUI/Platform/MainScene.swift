public import SwiftUI

/// The scene that holds the app.
///
/// On the Mac there is one window, and closing it ends the app. A group of windows would let the
/// user open the same evaluation several times.
public struct MainScene: Scene {
    private let session: Session

    /// The scene itself.
    public var body: some Scene {
        #if os(macOS)
            Window("Calendar Hours", id: "main") {
                RootView(session: session)
                    .frame(minWidth: WindowSize.leastWidth, minHeight: WindowSize.leastHeight)
            }
            .windowStyle(.hiddenTitleBar)
            .windowResizability(.contentMinSize)
            .defaultSize(width: WindowSize.width, height: WindowSize.height + WindowSize.bar)
            .commands { TimeCommands(session: session) }
        #else
            WindowGroup { RootView(session: session) }
                .commands { TimeCommands(session: session) }
        #endif
    }

    /// Creates the scene.
    ///
    /// - Parameter session: The run of the app that it shows.
    public init(session: Session) {
        self.session = session
    }
}
