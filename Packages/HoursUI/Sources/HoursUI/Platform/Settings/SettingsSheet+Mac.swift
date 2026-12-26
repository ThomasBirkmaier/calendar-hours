#if os(macOS)
    import HoursScreen
    import SwiftUI

    /// The sentences of the settings in their window, which is as high as they are.
    struct SettingsSheet: View {
        private typealias Design = SettingsWindowDesign

        /// What the settings say.
        let page: SettingsPage
        /// What sets the proposal at the first start, or nil later on.
        let start: TapText?
        /// The most height of the text, in points.
        let highest: Double
        /// How the device writes numbers.
        let formats: Formats
        /// Does what a click asks for.
        let take: (Tap) -> Void

        private var geometry: SettingsGeometry {
            SettingsGeometry(
                area: highest,
                fitsText: true,
                text: 1,
                line: Design.line,
                sizes: .pointer,
            )
        }

        var body: some View {
            VStack(alignment: .leading, spacing: 0) {
                SettingsText(
                    page: page,
                    geometry: geometry,
                    sides: Design.side...(Design.width - Design.side),
                    formats: formats,
                    take: take,
                )
                if let start, let tap = start.tap {
                    Button(start.text) { take(tap) }
                        .buttonStyle(
                            FilledButtonStyle(
                                size: Design.Start.size,
                                height: Design.Start.height,
                                air: Design.Start.air,
                            )
                        )
                        .answersKeys(tap, isSeen: true) { take(tap) }
                        .accessibilityLabel(Text(verbatim: start.spoken))
                        .padding(.top, Design.Start.head)
                        .padding(.leading, Design.side)
                }
            }
            .padding(.top, Design.head)
            .padding(.bottom, Design.foot)
            .background { ClosingButton(page: page, take: take) }
            .environment(\.settingsSizes, .pointer)
            .environment(\.signScale, SettingsSizes.pointer.signs)
        }
    }
#endif
