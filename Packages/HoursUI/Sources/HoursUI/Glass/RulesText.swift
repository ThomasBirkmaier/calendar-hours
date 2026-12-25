import HoursScreen
import SwiftUI

/// The rules by which the app counts, one below the other, each with its sign.
struct RulesText: View {
    private typealias Design = GlassDesign.Panel

    /// The rules.
    let page: RulesPage
    @Environment(\.textScale)
    private var scale

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(page.lines) { line in
                HStack(spacing: Design.sign) {
                    RuleSign(sign: line.sign)
                    Text(verbatim: line.text)
                        .lettering(HomeDesign.Size.small, .regular, .ink)
                        .lineLimit(nil)
                        .lineSpacing(Design.leading * scale)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(minHeight: Design.row)
            }
        }
        .padding(.vertical, Design.air)
        .padding(.leading, Design.left)
        .padding(.trailing, Design.right)
    }
}
