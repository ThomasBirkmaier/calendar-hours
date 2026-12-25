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

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(page.rows) { row in
                TargetRowView(row: row, formats: formats, take: take)
                ListLine()
            }
            if let tap = page.addition.tap {
                WordRow(text: page.addition, size: HomeDesign.Size.name) { take(tap) }
            }
        }
    }
}
