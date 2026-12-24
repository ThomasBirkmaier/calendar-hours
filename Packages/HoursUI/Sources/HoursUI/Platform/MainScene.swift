public import SwiftUI

/// The scene that holds the app.
///
/// On the Mac there is one window, and closing it ends the app. A group of windows would let the
/// user open the same evaluation several times.
public struct MainScene<Content: View>: Scene {
    private let content: Content

    /// The scene itself.
    public var body: some Scene {
        #if os(macOS)
            Window("Calendar Hours", id: "main") { content }
        #else
            WindowGroup { content }
        #endif
    }

    /// Creates the scene.
    ///
    /// - Parameter content: Builds the first view of the app.
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
}
