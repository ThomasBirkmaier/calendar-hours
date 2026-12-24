import HoursScreen
import SwiftUI

/// Why there is no figure, and why the app asks for the calendars.
struct AccessText: View {
    /// What is wrong.
    let cause: CauseText
    @Environment(\.palette)
    private var palette
    @Environment(\.textScale)
    private var scale

    var body: some View {
        typealias Title = AccessDesign.Title
        typealias Detail = AccessDesign.Detail
        return VStack(alignment: .leading, spacing: Detail.head) {
            Text(verbatim: cause.title)
                .font(.system(size: Title.size * scale, weight: .semibold))
                .tracking(Title.size * Title.tracking * scale)
                .foregroundStyle(palette.color(of: .ink))
                .modifier(LineHeight(size: Title.size * scale, line: Title.line))
                .accessibilityAddTraits(.isHeader)
            if let detail = cause.detail {
                Text(verbatim: detail)
                    .font(.system(size: Detail.size * scale))
                    .foregroundStyle(palette.color(of: .soft))
                    .modifier(LineHeight(size: Detail.size * scale, line: Detail.line))
                    .frame(maxWidth: Detail.widest * scale, alignment: .leading)
            }
        }
        .padding(.top, Title.head)
    }
}
