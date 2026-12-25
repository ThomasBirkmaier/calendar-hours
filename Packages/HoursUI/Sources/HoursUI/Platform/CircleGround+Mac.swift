#if os(macOS)
    import SwiftUI

    /// Nothing, because a Mac has no round widgets.
    struct CircleGround: View {
        var body: some View { Color.clear }
    }
#endif
