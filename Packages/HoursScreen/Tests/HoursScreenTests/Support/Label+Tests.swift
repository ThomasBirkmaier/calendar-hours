@testable import HoursScreen

extension Label {
    /// The space that its text takes in a wide font, or nil when no form fits.
    ///
    /// A digit is up to 8.4 points wide at the size of 13, and a letter 9 on average.
    var drawn: Box? {
        let widths = texts.map { text in
            text.reduce(0) { $0 + ($1.isNumber ? 8.4 : $1.isLetter ? 9 : 4) } * style.size / 13
        }
        guard let width = widths.first(where: { $0 <= room.width }) else { return nil }
        let left = side == .leading ? room.left : room.middle - width / 2
        return Box(left: left, top: room.top, width: width, height: room.height)
    }
}
