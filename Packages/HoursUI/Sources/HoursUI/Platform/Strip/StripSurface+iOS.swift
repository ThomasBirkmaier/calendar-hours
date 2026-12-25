#if os(iOS)
    import SwiftUI

    /// The place where fingers move the weeks: a scroll view gives them their momentum, and a
    /// recogniser tells when they come and leave.
    ///
    /// Nothing in it can be seen.
    struct StripSurface: View {
        /// Decides what a movement of the scroll view means.
        @Bindable
        var scroll: StripScroll
        /// The session whose weeks move.
        let session: Session

        var body: some View {
            ScrollView(.horizontal) {
                Color.clear.frame(width: StripScroll.middle + StripScroll.middle)
            }
            .scrollIndicators(.hidden)
            .scrollPosition($scroll.position)
            .scrollTargetBehavior(session.landing)
            .onScrollGeometryChange(for: Double.self) { geometry in
                geometry.contentOffset.x + geometry.contentInsets.leading
            } action: { _, offset in
                scroll.move(to: offset)
            }
            .onScrollPhaseChange { scroll.change(from: $0, to: $1) }
            .contentShape(.rect)
            .gesture(TouchGesture { scroll.follow($0) })
        }
    }
#endif
