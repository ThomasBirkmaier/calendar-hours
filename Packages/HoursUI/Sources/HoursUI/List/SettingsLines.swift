import HoursScreen
import SwiftUI

/// The sentences of the settings in the list for large text, where they wrap.
struct SettingsLines: View {
    /// What the settings say.
    let page: SettingsPage
    /// How the device writes numbers.
    let formats: Formats
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    var body: some View {
        SentencesView(
            page: page,
            line: ListDesign.box,
            formats: formats,
            take: take,
            measure: nil,
        )
        .padding(.vertical, ListDesign.air)
        .background { ClosingButton(page: page, take: take) }
        .environment(\.isList, true)
    }
}
