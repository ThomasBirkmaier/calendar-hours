import Testing

@testable import HoursScreen

/// The place of the notices and of the sentences of the settings.
struct RoomNotesTests {
    static let sizes = [
        Size(width: 375, height: 647), Size(width: 402, height: 778),
        Size(width: 440, height: 860), Size(width: 900, height: 1_600),
    ]

    @Test(arguments: sizes)
    func `the sentences of the settings have all the space above the lines`(size: Size) {
        let room = Room(size: size)
        let text = room.sentences
        #expect(text.top == 6 && text.left == 20 && text.right == size.width - 20)
        #expect(abs(room.settings.month.top - room.settings.month.height - text.bottom - 8) < 1e-6)
    }

    @Test(arguments: sizes)
    func `notices stand between the buttons and make room for the one that says done`(size: Size) {
        let room = Room(size: size)
        let rest = room.notices(Pose())
        #expect(rest.height == 48 && rest.bottom == size.height - 9)
        #expect(rest.left == 16 + 48 + 12 && rest.right == size.width - 16 - 48 - 12)
        #expect(room.notices(Pose(events: 1)) == rest && room.notices(Pose(opening: 1)) == rest)
        #expect(room.noticesWithoutAccess == rest)
        let settings = room.notices(Pose(settings: 1))
        #expect(settings.left == rest.left && settings.right == size.width - 16 - 84 - 12)
        #expect(settings.top == rest.top && settings.width >= 187)
    }
}
