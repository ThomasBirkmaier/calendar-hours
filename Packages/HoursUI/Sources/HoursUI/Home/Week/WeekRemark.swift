import HoursScreen
import SwiftUI

/// What stands behind the target where the days of the week always stand: how much longer or
/// shorter the week is, or that nothing is known of it.
struct WeekRemark: View {
    /// What the week says.
    let week: WeekPage
    /// How much of it is seen, from 0 to 1.
    let strength: Double

    private var words: String? { if case .empty(let words) = week.note { words } else { nil } }

    var body: some View {
        if strength > 0 {
            Group {
                if let difference = week.difference.content?.text {
                    Text(verbatim: difference).lettering(HomeDesign.Size.name, .regular, .soft)
                } else if let words {
                    Text(verbatim: words).lettering(HomeDesign.Size.small, .regular, .soft)
                }
            }
            .fixedSize()
            .opacity(strength)
        }
    }
}
