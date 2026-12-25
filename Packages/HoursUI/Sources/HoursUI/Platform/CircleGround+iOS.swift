#if os(iOS)
    import SwiftUI
    import WidgetKit

    /// What the system puts below a round widget on the Lock Screen.
    struct CircleGround: View {
        var body: some View { AccessoryWidgetBackground() }
    }
#endif
