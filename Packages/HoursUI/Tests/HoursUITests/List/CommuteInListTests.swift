import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The time with the commute in the list for large text")
struct CommuteInListTests {
    /// Fails, because nobody taps while a list is drawn.
    private static func isNotTapped(_ tap: Tap) {
        Issue.record("Nobody has asked for \(tap).")
    }

    /// Returns the list as it is now, without its buttons of glass.
    private static func drawing(of test: TestSession) throws -> Drawing {
        let list = HomeList(
            figures: try test.figures(),
            unit: test.session.screen.place.unit,
            strip: test.session.strip,
            formats: test.session.formats,
            take: isNotTapped,
        )
        return Drawing(of: list.content, on: .white, width: 390, height: 1_200)
    }

    /// Returns whether a line of its own says something in a drawing, at the edge of all texts.
    private static func says(_ words: some View, in drawing: Drawing) -> Bool {
        let line = words.padding(.leading, ListDesign.side)
        let size = Drawing.size(of: line.fixedSize())
        let (width, height) = (drawing.width, Int(size.height))
        let alone = Drawing(of: line.fixedSize(), on: .white, width: width, height: height)
        return (0...drawing.height - height)
            .contains { top in
                (0..<height).allSatisfy { alone.contents(of: $0) == drawing.contents(of: top + $0) }
            }
    }

    @Test(arguments: Period.Unit.allCases)
    func `open hours tell it in a line of its own`(unit: Period.Unit) async throws {
        let test = try TestSession()
        await test.follow()
        test.finish(.tap(.hours(unit)))
        let page = try test.figures()
        let words =
            switch unit {
            case .week: page.week.hours.withCommute
            case .month: page.month.hours.withCommute
            case .year: page.year.hours.withCommute
            }
        let line = Text(verbatim: try #require(words))
            .listText(unit == .week ? .body : .footnote, .regular, .soft)
        #expect(Self.says(line, in: try Self.drawing(of: test)))
        test.finish(.back)
        #expect(!Self.says(line, in: try Self.drawing(of: test)))
    }

    @Test
    func `without a commute the list says nothing of it`() async throws {
        // Next week has no events yet. Its name, its dates, its hours and five days are nine lines.
        let (test, bare) = (try TestSession(), try TestSession { $0.countDaysOnSite(false) })
        var feet: [[Int]] = []
        for each in [test, bare] {
            await each.follow()
            each.finish(.move(1))
            each.finish(.tap(.hours(.week)))
            #expect(try each.figures().week.hours.withCommute == nil)
            let lines = try Self.drawing(of: each).feet(from: 0, to: 60)
            feet.append(Array(lines.prefix(9)))
        }
        #expect(feet[0] == feet[1] && feet[0].count == 9)
    }
}
