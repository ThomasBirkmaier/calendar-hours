import HoursCore
import HoursScreen
import SwiftUI

/// The sign of the days of one kind with their name and their number.
struct DayKeyEntryView: View {
    /// The room for the sign, and from it to the name.
    private static let sign = 20.0
    private static let gap = 7.0

    /// The days.
    let entry: DayKey.Entry
    /// Whether the number stands at the other end of the room and not right behind the name.
    let isSpread: Bool

    private var sign: RuleLine.Sign {
        switch entry.id {
        case .onSite: .onSite
        case .atHome: .atHome
        case .dayOff: .dayOff
        }
    }

    var body: some View {
        HStack(spacing: 0) {
            RuleSign(sign: sign)
                .frame(width: Self.sign)
                .padding(.trailing, Self.gap)
            Text(verbatim: entry.name)
                .lettering(HomeDesign.Size.small, .regular, .soft)
                .fixedSize()
                .modifier(OnMiddle())
                .padding(.trailing, OtherCalendarText.gap)
            if isSpread { Spacer(minLength: 0) }
            Text(verbatim: entry.count.text ?? "")
                .lettering(
                    HomeDesign.Size.small,
                    .semibold,
                    entry.count.content == nil ? .soft : .ink,
                )
                .fixedSize()
                .modifier(OnMiddle())
        }
        .frame(maxHeight: .infinity)
    }
}
