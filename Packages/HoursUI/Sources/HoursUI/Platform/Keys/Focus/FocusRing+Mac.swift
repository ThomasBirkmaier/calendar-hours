#if os(macOS)
    import SwiftUI

    /// The fine ring around what has the focus, as soon as somebody goes by keys.
    ///
    /// That of the system is thick, and it lies around the strip from the start on, because a view
    /// that takes arrow keys counts as one that is written in.
    struct FocusRing<Form: InsettableShape>: ViewModifier {
        /// What stays clear between the box and the ring.
        private let gap = 2.0

        /// What has to have the focus.
        let stop: ContentStop
        /// The form of the box.
        let form: Form
        @Environment(\.contentStop)
        private var focus
        @Environment(\.showsFocus)
        private var isShown
        @Environment(\.isInFront)
        private var isInFront
        @Environment(\.displayScale)
        private var density

        func body(content: Content) -> some View {
            let width = PixelGrid(density: density).width(LineWidth.target)
            content.overlay {
                if isShown, isInFront, focus?.wrappedValue == stop {
                    form.inset(by: -gap - width)
                        .strokeBorder(Color.accentColor, lineWidth: width)
                        .allowsHitTesting(false)
                }
            }
        }
    }
#endif
