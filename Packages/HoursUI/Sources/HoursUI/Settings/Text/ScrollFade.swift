import SwiftUI

/// The mask of a text that fades out at the edges beyond which it goes on.
struct ScrollFade: View {
    private typealias Design = SettingsDesign.Text

    /// Knows how much text there is above and below.
    let watch: ScrollWatch

    var body: some View {
        let reach = watch.reach
        VStack(spacing: 0) {
            LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom)
                .frame(height: min(max(reach.offset, 0), Design.headFade))
            Color.black
            LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom)
                .frame(height: min(max(reach.rest, 0), Design.footFade))
        }
    }
}
