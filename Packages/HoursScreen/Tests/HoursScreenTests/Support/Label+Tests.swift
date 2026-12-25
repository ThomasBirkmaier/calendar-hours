@testable import HoursScreen

extension Label {
    /// Where the foot of its text stands.
    var foot: Double { room.level + style.foot }

    /// The space that its text takes in a wide font, or nil when no form fits.
    var drawn: Box? {
        let widths = texts.map { Ruler.wideWidth(of: $0, style) }
        guard let width = widths.first(where: { $0 <= room.width }) else { return nil }
        let left =
            switch side {
            case .leading: room.left
            case .center: room.middle - width / 2
            case .trailing: room.right - width
            }
        return Box(left: left, top: room.top, width: width, height: room.height)
    }
}
