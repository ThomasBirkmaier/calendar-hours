import HoursScreen
import SwiftUI

/// The weekly targets, one below the other, and the word that adds one.
struct TargetsView: View {
    /// The targets.
    let page: TargetsPage
    /// How the device writes numbers.
    let formats: Formats
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(\.settingsSizes)
    private var sizes

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Either all rows have one line or all have two, so their hours stand below each other.
            ViewThatFits(in: .horizontal) {
                rows(haveOneLine: true)
                rows(haveOneLine: false)
            }
            if let tap = page.addition.tap {
                WordRow(text: page.addition, size: sizes.name, height: sizes.target) { take(tap) }
            }
        }
    }

    private func rows(haveOneLine: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(page.rows) { row in
                TargetRowView(row: row, hasOneLine: haveOneLine, formats: formats, take: take)
                ListLine()
            }
        }
    }
}
