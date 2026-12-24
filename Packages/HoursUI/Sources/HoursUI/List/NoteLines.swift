import HoursScreen
import SwiftUI

/// What stands below the hours of a week: why figures are absent, why days are off, or that nothing
/// is planned.
struct NoteLines: View {
    /// What there is to say, or nil.
    let note: WeekPage.Note?
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    var body: some View {
        switch note {
        case .cause(let cause):
            Text(verbatim: cause.title).listText(.subheadline, .regular, .soft)
            if let tap = cause.button.tap {
                Button(cause.button.text) { take(tap) }
                    .buttonStyle(ListWordStyle())
                    .padding(.vertical, ListDesign.air)
            }
        case .daysOff(let lines):
            ForEach(lines.first?.daysOff ?? []) { daysOff in
                Text(verbatim: daysOff.reason.title).listText(.subheadline, .regular, .soft)
            }
        case .empty(let text): Text(verbatim: text).listText(.subheadline, .regular, .soft)
        case nil: EmptyView()
        }
    }
}
