import HoursScreen
import SwiftUI

/// A holiday with its day and a box to tick.
struct HolidayCell: View {
    /// The holiday.
    let holiday: TitleChoice
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(\.textScale)
    private var scale

    var body: some View {
        ChoiceButton(
            spoken: holiday.spoken,
            isChosen: holiday.isChosen,
            change: holiday.change,
            take: take,
        ) {
            HStack(spacing: ChoiceDesign.Box.right) {
                TickBox(isChosen: holiday.isChosen)
                VStack(alignment: .leading, spacing: 0) {
                    Text(verbatim: holiday.title)
                        .lettering(
                            HomeDesign.Size.small,
                            .regular,
                            holiday.isChosen ? .ink : .soft,
                        )
                    if let day = holiday.evidence {
                        Text(verbatim: day.text).lettering(HomeDesign.Size.note, .regular, .soft)
                    }
                }
            }
            .frame(
                maxWidth: .infinity,
                minHeight: SettingsDesign.Question.box(SettingsDesign.Question.row, scale),
                alignment: .leading,
            )
        }
    }
}
