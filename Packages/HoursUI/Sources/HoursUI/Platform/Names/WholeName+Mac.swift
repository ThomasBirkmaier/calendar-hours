#if os(macOS)
    import HoursScreen
    import SwiftUI

    /// Tells the whole of a name that is cut while the pointer rests on it.
    struct WholeName: ViewModifier {
        /// The name of a calendar.
        let name: String
        @State
        private var width = Double.infinity

        func body(content: Content) -> some View {
            Group {
                if isCut(at: width) { content.help(Text(verbatim: name)) } else { content }
            }
            .onGeometryChange(for: CGSize.self, of: \.size) { width = $0.width }
        }

        /// Returns whether a width has no room for all of the name.
        func isCut(at width: Double) -> Bool {
            // The system rounds the width of a text up.
            SystemFont.width(of: name, size: HomeDesign.Size.small, weight: .regular) > width
        }
    }
#endif
