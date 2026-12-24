import HoursScreen
import SwiftUI

/// The weeks of an open month or the months of an open year in the list.
struct PartRows: View {
    /// The weeks or the months.
    let parts: [PeriodPart]
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(parts) { part in
                ListButton(spoken: part.spoken, step: part.step, take: take) {
                    ListRow(
                        name: part.name.dates ?? part.name.title,
                        value: part.value.text,
                        isStrong: part.isSelected,
                    )
                }
            }
        }
        .padding(.leading, ListDesign.inset)
    }
}
