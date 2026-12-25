import SwiftUI

extension View {
    /// Lets the view fade in and out where it stands, each in its own time.
    ///
    /// - Parameters:
    ///   - comes: How it fades in, or nil to be there at once.
    ///   - goes: How it fades out, or nil to be gone at once.
    /// - Returns: The view.
    func fades(in comes: Animation?, out goes: Animation?) -> some View {
        transition(
            AsymmetricTransition(
                insertion: FadeTransition().animation(comes),
                removal: FadeTransition().animation(goes),
            )
        )
    }
}
