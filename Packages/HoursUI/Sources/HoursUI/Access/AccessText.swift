import HoursScreen
import SwiftUI

/// Why there is no figure, and why the app asks for the calendars.
struct AccessText: View {
    /// What is wrong.
    let cause: CauseText
    /// How large it stands there.
    let sizes: AccessSizes
    @Environment(\.palette)
    private var palette
    @Environment(\.textScale)
    private var scale

    var body: some View {
        typealias Title = AccessDesign.Title
        typealias Detail = AccessDesign.Detail
        return VStack(alignment: .leading, spacing: Detail.head) {
            Text(verbatim: cause.title)
                .font(.system(size: sizes.title * scale, weight: .semibold))
                .tracking(sizes.title * Title.tracking * scale)
                .foregroundStyle(palette.color(of: .ink))
                .modifier(LineHeight(size: sizes.title * scale, line: Title.line))
                .accessibilityAddTraits(.isHeader)
            if let detail = cause.detail {
                Text(verbatim: detail)
                    .font(.system(size: sizes.detail * scale))
                    .foregroundStyle(palette.color(of: .soft))
                    .modifier(LineHeight(size: sizes.detail * scale, line: Detail.line))
                    .frame(
                        maxWidth: Detail.widest * sizes.detail / AccessSizes.screen.detail,
                        alignment: .leading,
                    )
            }
        }
        .padding(.top, Title.head)
    }
}
