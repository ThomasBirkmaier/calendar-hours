import SwiftUI

/// The mask of a list of events or titles, which lets its foot dissolve where the list goes on.
struct EventsFade: View {
    /// How much of the list is seen, from its top on, in points.
    let height: Double
    /// How much of the foot dissolves, or nil while a finger moves the list and only the list knows
    /// how much is left of it.
    let fade: Double?
    /// Knows how much there is below.
    let watch: ScrollWatch

    private var foot: Double {
        fade ?? min(max(watch.reach.rest, 0), EventDesign.fade)
    }

    var body: some View {
        VStack(spacing: 0) {
            Color.black
            LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom)
                .frame(height: foot)
        }
        .frame(height: height)
        .frame(maxHeight: .infinity, alignment: .top)
    }
}
