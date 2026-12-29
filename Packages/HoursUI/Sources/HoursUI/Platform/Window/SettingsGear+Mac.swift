#if os(macOS)
    import HoursScreen
    import SwiftUI

    /// The gear in the bar of the window that opens the settings and closes them.
    ///
    /// It turns by three of its teeth on this way, so in the end it looks as before.
    struct SettingsGear: View {
        /// How far it turns while the settings open, in degrees.
        private static let turn = -135.0
        /// How long this takes, as long as the figures that uncover them, in seconds.
        private static let time = 0.51
        /// How wide the round ground is on which it stands while they are open, inside the glass,
        /// and how much this darkens it.
        private static let ground = 30.0
        private static let shade = 0.11

        /// What it says and does.
        let text: TapText
        /// Whether the settings are open.
        let isOpen: Bool
        /// Does what a click asks for.
        let take: (Tap) -> Void
        @Environment(\.accessibilityReduceMotion)
        private var reducesMotion

        var body: some View {
            Button {
                if let tap = text.tap { take(tap) }
            } label: {
                Image(systemName: "gearshape")
                    .rotationEffect(.degrees(isOpen ? Self.turn : 0))
                    .animation(reducesMotion ? nil : .calm(Self.time), value: isOpen)
                    .background {
                        Circle()
                            .fill(.primary.opacity(isOpen ? Self.shade : 0))
                            .frame(width: Self.ground, height: Self.ground)
                            .animation(.calm(Springs.sign), value: isOpen)
                    }
            }
            .help(Text(verbatim: text.text))
            .accessibilityLabel(Text(verbatim: text.spoken))
            .accessibilityAddTraits(isOpen ? .isSelected : [])
            .accessibilityIdentifier("settings")
        }
    }
#endif
