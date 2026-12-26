import CoreGraphics
import HoursCore
import SwiftUI
import Testing

@testable import HoursScreen
@testable import HoursUI

@MainActor
@Suite("What the week says below its line")
struct WeekNoteTests {
    private let test: TestSession

    init() async throws {
        test = try TestSession()
        await test.follow()
    }

    /// Returns the first letters of a text, 11 high.
    private static func box(of anchor: TextAnchor) -> CGRect {
        let before =
            switch anchor.side {
            case .leading: 0.0
            case .center: 10.0
            case .trailing: 20.0
            }
        let left = anchor.spot.left - before
        return CGRect(x: left, y: anchor.spot.top - 11, width: 20, height: 11)
    }

    /// Draws the note of the week under the cursor.
    private func drawing() throws -> Drawing {
        let (note, place) = (try test.figures().week.note, try test.drawing().note)
        let board = Board { WeekNoteText(note: note, place: place) }
        return Drawing(of: board, on: .white, width: 440, height: 860)
    }

    /// Goes back to the last week that says something of a kind, and at most a year.
    private func goBack(to isWanted: (WeekPage.Note) -> Bool) throws {
        for _ in 0..<54 {
            if let note = try test.figures().week.note, isWanted(note) { return }
            test.finish(.move(-1))
        }
        Issue.record("No week says that.")
    }

    @Test
    func `a line names its reasons in their order and then how many it leaves out`() throws {
        let days = Day.wednesday.advanced(by: -300)...Day.wednesday
        let records = try #require(test.session.facts.records(of: days).content)
        let reasons = WeekPage.DaysOff.all(in: records)
        let titles = reasons.map(\.reason.title)
        let note = WeekPage.Note.daysOff(WeekPage.DaysOffLine.all(reasons, test.session.formats))
        #expect(Set(titles).count > 1)
        #expect(note.texts(in: 0) == titles)
        #expect(note.texts(in: 1) == titles.dropLast() + ["+1"])
    }

    @Test
    func `the reason for a day off stands at its place until the week opens`() throws {
        try goBack { if case .daysOff = $0 { true } else { false } }
        let place = try #require(try test.drawing().note?.texts.first?.place)
        #expect(try drawing().isPainted(in: Self.box(of: place)))
        test.finish(.tap(.hours(.week)))
        #expect(try !drawing().isPainted(from: 0, to: 440))
    }

    @Test
    func `the words of an empty week go with it into the open week`() throws {
        test.finish(.move(1))
        let rest = try #require(try test.drawing().note?.texts.first?.place)
        #expect(try drawing().isPainted(in: Self.box(of: rest)))
        test.finish(.tap(.hours(.week)))
        let open = try #require(try test.drawing().note?.texts.first?.place)
        #expect(open.spot != rest.spot)
        #expect(try drawing().isPainted(in: Self.box(of: open)))
    }

    @Test
    func `a cause gets a little smaller before it is cut`() {
        let commute = CalendarDescription(title: "Commute", account: "Cloud")
        let cause = CauseText(.missingCalendars([commute: .commute]))
        let anchor = TextAnchor(
            spot: Spot(left: 0, top: 40),
            side: .leading,
            style: TextStyle(size: 30, weight: .regular),
            tone: .ink,
            opacity: 1,
        )
        let text = Text(verbatim: cause.title).modifier(AnchorLettering(anchor: anchor))
        let width = Drawing.width(of: text)
        // Only the last letter goes below the foot, so nothing does once the text is cut.
        let isWhole = { (part: Double) in
            let room = NotePlace.Text(place: anchor, width: width * part)
            let place = NotePlace(line: 0, texts: [room], word: nil)
            let row = CauseRow(note: .cause(cause), place: place) { tap in
                Issue.record("Nobody has asked for \(tap).")
            }
            let drawing = Drawing(of: row, on: .white, width: 440, height: 80)
            return drawing.isPainted(in: CGRect(x: 0, y: 42, width: width, height: 5))
        }
        #expect(isWhole(1.01) && isWhole(0.93) && !isWhole(0.6))
    }

    @Test
    func `a text is seen as far as its place says`() throws {
        test.finish(.tap(.hours(.week)))
        let row = try #require(try test.drawing().rows.last)
        let tones = [0, 0.4, 1]
            .map { opacity in
                let place = TextAnchor(
                    spot: row.hours.spot,
                    side: row.hours.side,
                    style: row.hours.style,
                    tone: row.hours.tone,
                    opacity: opacity,
                )
                let board = Board { AnchoredText(text: "7.5", anchor: place, width: nil) }
                return Drawing(of: board, on: .white, width: 440, height: 860)
                    .contents(of: Self.box(of: place))
                    .min() ?? 0
            }
        #expect(tones[0] == 255)
        #expect(tones[0] > tones[1] && tones[1] > tones[2])
    }
}
