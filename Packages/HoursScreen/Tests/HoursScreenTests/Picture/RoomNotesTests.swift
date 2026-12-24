import Testing

@testable import HoursScreen

/// The rows for a cause or a notice.
struct RoomNotesTests {
    private static let sizes = [
        Size(width: 375, height: 647), Size(width: 402, height: 778),
        Size(width: 440, height: 860), Size(width: 900, height: 1_600),
    ]

    @Test(arguments: sizes, [0.9, 1])
    func `the row stands between the line of the week and the text of the month`(
        size: Size,
        text: Double,
    ) {
        let room = Room(size: size, text: text)
        let (note, rest) = (room.note, room.rest)
        #expect(note.left == 20 && note.right == size.width - 20)
        #expect(abs(note.top - rest.line - 8 * text) < 1e-6)
        #expect(abs(note.height - 44 * text) < 1e-6)
        // Its text and its button are lower than the row and end above the month.
        #expect(note.top + note.height / 2 + 15 * text <= rest.month + 1e-6)
    }

    @Test(arguments: sizes)
    func `in the settings it takes the space that is free below the last sentence`(size: Size) {
        let room = Room(size: size)
        let (all, less) = (room.sentences(aboveNotice: false), room.sentences(aboveNotice: true))
        #expect(all.top == 6 && less.top == 6 && all.left == 20 && less.width == all.width)
        let lines = room.settings.month - room.settings.row
        #expect(abs(lines - all.bottom - 8) < 1e-6)
        let notice = room.settingsNotice
        #expect(abs(notice.top - less.bottom) < 1e-6 && abs(notice.bottom - all.bottom) < 1e-6)
        #expect(notice.height == 44 && notice.left == 20 && notice.width == all.width)
        // Seven sentences with their least height.
        #expect(less.height >= 7 * 37 + 80 - 44 - 6)
    }
}
