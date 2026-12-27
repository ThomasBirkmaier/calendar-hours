import HoursCore
import Testing

@testable import HoursScreen

/// The places of the notices in the toolbar of a window, which is 52 high.
struct ToolbarNoticesTests {
    @Test(arguments: [400.0, 860, 1_120])
    func `notices end 6 before the button of the toolbar in every arrangement`(width: Double) {
        let room = Room.window(width)
        let place = room.notices(.resting(in: room.arrangement))
        #expect(place.top == -52 && place.bottom == 0)
        #expect(place.right == width - 12 - 36 - 6)
        // They stay while something is open, and without access they stand there as well.
        #expect(room.notices(.resting(.attendance(.week), in: room.arrangement)) == place)
        #expect(room.noticesWithoutAccess == place)
    }

    @Test
    func `a narrow window shows short words and speaks all of them`() {
        let (narrow, wide) = (Room.window(499), Room.window(500))
        for notice in [Notice.notStored, .updateNeeded, .holidaysOpen] {
            #expect(wide.wordsInToolbar(of: notice) == notice.words)
            let words = narrow.wordsInToolbar(of: notice)
            #expect(words.text.count <= 10 && words.text.count < notice.words.text.count)
            #expect(words.spoken == notice.words.spoken)
            #expect(words.tap == notice.words.tap)
        }
    }

    @Test
    func `their rows stand close together around the middle of the toolbar`() {
        let room = Room.window(1_120)
        let heights = { (notices: [Notice]) in room.rows(of: notices).map(\.height) }
        #expect(heights([]).isEmpty)
        #expect(heights([.notStored]) == [17])
        #expect(heights([.notStored, .updateNeeded]) == [17, 17])
        #expect(heights([.notStored, .updateNeeded, .holidaysOpen]) == [15, 15, 19])
        #expect(heights([.updateNeeded, .holidaysOpen]) == [17, 19])
        #expect(heights([.holidaysOpen]) == [23])

        for count in 1...3 {
            let rows = room.rows(
                of: Array([.notStored, .updateNeeded, .holidaysOpen].prefix(count))
            )
            #expect(zip(rows, rows.dropFirst()).allSatisfy { $0.bottom == $1.top })
            #expect(rows.map(\.top).reduce(0, min) + rows.map(\.bottom).reduce(-52, max) == -52)
            #expect(rows.allSatisfy { $0.right == room.notices(.resting()).right })
        }
    }
}
