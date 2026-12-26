import HoursCore
import Testing

@testable import HoursScreen

/// The days that a month still needs, beside the frame around its open days on site.
struct MoreDaysTests {
    /// Returns the days that February 2027 needs with 12 as its goal, after some of them.
    private func needed(after days: Int) throws -> RemainingDays {
        var scenario = Scenario()
        scenario.setGoal(60)
        scenario.record(Month(2, of: 2_027), onSite: days, atHome: 0)
        return try #require(scenario.row(.month).onSite?.remaining)
    }

    @Test(arguments: [2, 10, 11])
    func `in a page and on a sheet they never touch the frame`(days: Int) throws {
        let needed = try needed(after: days)
        var texts: Set<String> = []
        for width in stride(from: 664.0, through: 1_200, by: 8) {
            let room = Room.window(width)
            let pose = Pose.resting(.attendance(.month), in: room.arrangement)
            let text = room.space(pose, of: .month)
                .text(of: needed, width: Ruler.width(of:_:))
            let end = room.columns(pose, of: .month).shareEnd
            let left = end - Ruler.width(of: text, TextStyle(size: 13, weight: .regular))
            let frame = try #require(room.frames(pose).first?.block)
            #expect(left - frame.left >= 2.5 && frame.right > end, "\(width)")
            texts.insert(text)
        }
        #expect(texts == ["\(12 - days) more", needed.text])
    }

    @Test
    func `on a phone and in the column they have all of their words`() throws {
        let needed = try needed(after: 10)
        for room in [Room.usual, .window(400)] {
            let texts = [Place.Open?.none, .attendance(.month), .hours(.month)]
                .map { room.space(.resting($0), of: .month) }
                .map { $0.text(of: needed, width: Ruler.width(of:_:)) }
            #expect(texts == ["2 more days", "2 more days", "2 more days"])
        }
    }
}
