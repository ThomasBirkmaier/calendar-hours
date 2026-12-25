import SwiftUI

/// Room for something that may go, which stays as high as it was until it comes back.
struct KeptRoom<Content: View>: View {
    /// Whether it is there.
    let isThere: Bool
    /// What is there.
    @ViewBuilder
    let content: Content
    /// How high it was at last.
    @State
    private var height = 0.0

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.clear
                .frame(height: isThere ? 0 : height)
                .animation(nil, value: isThere)
            if isThere {
                content
                    .onGeometryChange(for: Double.self) { area in
                        area.size.height
                    } action: { new in
                        height = new
                    }
            }
        }
    }
}
