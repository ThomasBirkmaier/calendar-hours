import HoursScreen
import SwiftUI

/// A holiday with its day and a box to tick.
struct HolidayCell: View {
    /// The holiday.
    let holiday: TitleChoice
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(\.settingsSizes)
    private var sizes
    @Environment(\.textScale)
    private var scale

    private var isChosen: Bool { holiday.state == .chosen }

    var body: some View {
        ChoiceButton(
            spoken: holiday.spoken,
            isChosen: isChosen,
            change: holiday.change,
            take: take,
        ) {
            HStack(spacing: ChoiceDesign.Box.right) {
                TickBox(isChosen: isChosen)
                VStack(alignment: .leading, spacing: 0) {
                    Text(verbatim: holiday.title)
                        .lettering(sizes.nameOfHoliday, .regular, isChosen ? .ink : .soft)
                    if let day = holiday.evidence {
                        Text(verbatim: day.text).lettering(sizes.note, .regular, .soft)
                    }
                }
            }
            .frame(
                maxWidth: .infinity,
                minHeight: sizes.box(sizes.holiday, scale),
                alignment: .leading,
            )
        }
    }
}
