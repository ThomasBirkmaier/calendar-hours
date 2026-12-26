import HoursCore
import Testing

@testable import HoursScreen

/// The places of a cause beside the figure of the week in a wide window and of the word below it,
/// with letters of 9.
struct WideCausePlaceTests {
    private static let windows = [
        Size(width: 680, height: 600), Size(width: 760, height: 700),
        Size(width: 860, height: 600), Size(width: 1_040, height: 600),
        Size(width: 1_120, height: 720), Size(width: 2_560, height: 1_400),
    ]

    private var scenario = Scenario()

    /// Returns the place of the note at rest in a window, or on the way there.
    private func place(
        in window: Size,
        open: Place.Open? = nil,
        page: Double = 1,
        onSite: Double = 1,
    ) -> NotePlace? {
        let room = Room.window(window)
        let pose = Pose.resting(open, in: room.arrangement).with(.page, page).with(.onSite, onSite)
        let note = scenario.week().note
        return scenario.weekPicture().drawing(pose, in: room, note, width: Ruler.width(of:_:)).note
    }

    @Test(arguments: windows, [0, 1.0])
    mutating func `a cause ends at the right end of the leaf, beside the figure of the week`(
        window: Size,
        onSite: Double,
    ) throws {
        scenario.removeCalendar(Scenario.vacation)
        scenario.removeCalendar(Scenario.holidays)
        let place = try #require(place(in: window, onSite: onSite))
        let (text, word) = (try #require(place.texts.first), try #require(place.word))
        let room = Room.window(window)
        let pose = Pose.resting(in: room.arrangement).with(.onSite, onSite)
        let (heights, columns) = (room.heights(pose), room.columns(pose))

        // Its first line stands on that of the words above the days on site.
        #expect(text.place.spot == Spot(left: columns.right, top: heights.headline))
        #expect(text.place.side == .trailing && text.place.tone == .soft)
        #expect(text.width == 250 && place.line == 0 && place.texts.count == 1)
        #expect(columns.right - text.width >= columns.left + heights.figureSize * 2.127)
        #expect(word.frame.right == columns.right && word.frame.width == 72)
        // The numbers of the times are 13 high.
        #expect(word.frame.bottom <= room.rows(of: 5, pose).top - 13 - 9)
        #expect([text.place.opacity, word.place.opacity] == [1, 1])
    }

    @Test
    mutating func `every cause has room beside the figure, and the framed word is below it`() throws
    {
        let window = Size(width: 1_120, height: 720)
        for role in [Scenario.commute, Scenario.vacation, Scenario.holidays, Scenario.work] {
            scenario.removeCalendar(role)
            guard case .cause(let cause) = scenario.week().note else {
                Issue.record("a cause without \(role)")
                continue
            }
            #expect(cause.title.count * 9 <= 250)
            let place = try #require(place(in: window))
            let headline = try #require(place.texts.first?.place.spot.top)
            let word = try #require(place.word)
            #expect(abs(word.frame.top - headline - 12.675) < 1e-9)
            #expect(abs(word.frame.height - 25) < 1e-9)
            #expect(word.box == word.frame.grown(by: 4, atEnds: 10))
        }
    }

    @Test
    mutating func `on the way to the column the cause goes before it comes below the line`() {
        scenario.removeCalendar(Scenario.vacation)
        let window = Size(width: 860, height: 600)
        let ways = [1, 0.8, 0.6, 0.3, 0.1, 0].map { place(in: window, page: $0) }
        let opacities = ways.map { $0?.word?.place.opacity ?? 0 }
        #expect(zip(opacities, [1, 0.5, 0, 0, 0.375, 1]).allSatisfy { abs($0 - $1) < 1e-9 })
        #expect(
            ways.map { $0?.texts.first?.place.side } == [
                .trailing, .trailing, nil, nil, .leading, .leading,
            ]
        )
        // A window that gets narrow at once has no room beside the figure.
        #expect(place(in: Size(width: 400, height: 600), page: 1) == nil)
    }

    @Test(arguments: [Place.Open.hours(.month), .attendance(.week), .others(.week)])
    mutating func `a cause stays whatever is open`(open: Place.Open) {
        scenario.removeCalendar(Scenario.vacation)
        let window = Size(width: 1_120, height: 720)
        #expect(place(in: window, open: open) == place(in: window))
    }

    @Test
    func `the words of a week without events give their place below the line away`() {
        let window = Size(width: 860, height: 600)
        #expect(scenario.week().note != nil && place(in: window, page: 0) != nil)
        #expect(place(in: window) == nil)
    }
}
