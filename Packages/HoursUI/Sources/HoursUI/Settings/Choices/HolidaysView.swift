import HoursScreen
import SwiftUI

/// The holidays of a year side by side in two columns, and the button for all of them.
struct HolidaysView: View {
    /// The holidays.
    let page: TitlesPage
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(\.settingsSizes)
    private var sizes
    @Environment(\.isList)
    private var isList

    var body: some View {
        let holidays = page.choices.content ?? []
        let columns = isList ? 1 : ChoiceDesign.pair
        VStack(alignment: .leading, spacing: 0) {
            if let note = page.note { QuestionNote(text: note, isRow: true) }
            ColumnsLayout(count: columns, gap: ChoiceDesign.columns) {
                ForEach(Array(holidays.enumerated()), id: \.element.id) { index, holiday in
                    HolidayCell(holiday: holiday, take: take)
                        .modifier(LineAbove(isThere: index >= columns))
                }
                if let all = page.all, let tap = all.tap {
                    WordRow(text: all, size: sizes.nameOfHoliday, height: sizes.holiday) {
                        take(tap)
                    }
                    .modifier(LineAbove(isThere: holidays.count >= columns))
                }
            }
        }
    }
}
