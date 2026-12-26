#if os(macOS)
    import HoursScreen
    import SwiftUI

    /// The ring around the glass while the strip has the focus.
    struct GlassRing: ViewModifier {
        /// The form of the glass, wherever the view lies.
        struct Form: InsettableShape {
            /// Where the glass is seen.
            let box: CGRect
            /// How round its corners are.
            let radius: Double
            /// How much smaller it is on each side.
            private var inset = 0.0

            /// Creates the form of a glass.
            init(box: CGRect, radius: Double) {
                self.box = box
                self.radius = radius
            }

            func path(in _: CGRect) -> Path {
                Path(
                    roundedRect: box.insetBy(dx: inset, dy: inset),
                    cornerRadius: max(radius - inset, 0),
                    style: .circular,
                )
            }

            func inset(by amount: CGFloat) -> Self {
                var form = self
                form.inset += amount
                return form
            }
        }

        /// The glass.
        let runner: Runner

        func body(content: Content) -> some View {
            content.modifier(
                FocusRing(
                    stop: .strip,
                    form: Form(box: CGRect(runner.box), radius: runner.radius),
                )
            )
        }
    }
#endif
