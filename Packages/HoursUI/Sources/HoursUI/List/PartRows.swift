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
                ListButton(spoken: part.spoken, state: nil, step: part.step, take: take) {
                    ListRow(
                        name: part.name.dates ?? part.name.title,
                        nameTone: .soft,
                        detail: nil,
                        value: part.value.text,
                        tone: part.value.content == nil ? .soft : .ink,
                        isStrong: part.isSelected,
                    )
                }
            }
        }
        .padding(.leading, ListDesign.inset)
    }
}
