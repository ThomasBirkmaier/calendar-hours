import CoreGraphics
import HoursCore
import HoursDevice
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("What has to be said in the place of the way back to today")
struct NoticesViewTests {
    private static let width = 300
    private static let height = 60

    /// Draws notices in the middle of an area that is higher than their box.
    private static func drawing(_ notices: [Notice]) -> Drawing {
        let view = NoticesView(notices: notices) { Issue.record("Nobody has asked for \($0).") }
        return Drawing(of: view, on: .white, width: width, height: height)
    }

    /// Returns the rows in which something dark is painted.
    private static func rows(_ notices: [Notice]) -> [Int] {
        let drawing = drawing(notices)
        return (0..<height).filter { drawing.contents(of: $0).contains { $0 < 150 } }
    }

    /// Returns the upper edges of the first two notices that are drawn.
    private static func tops(_ notices: [Notice]) throws -> [Int] {
        let rows = rows(notices)
        let first = try #require(rows.first)
        // Both begin with a capital, and no letter of the first one goes so far below the other.
        return [first, try #require(rows.first { $0 > first + 13 })]
    }

    /// Draws the page without access as it is once it has come.
    private static func drawing(_ page: NoAccessPage, foot: CGRect?) -> Drawing {
        let view = NoAccessView(
            page: page,
            notices: page.notices,
            foot: foot,
            sizes: .screen,
        ) { tap in
            Issue.record("Nobody has asked for \(tap).")
        }
        return Drawing(of: view.content, on: .white, width: 440, height: 860)
    }

    /// Returns whether anything is painted between the buttons at the foot of the screen.
    private static func isPainted(_ test: TestSession) -> Bool {
        let screen = test.session.screen
        let view = PictureView(session: test.session) { Issue.record("Nobody asked for \($0).") }
        let drawing = Drawing(of: view, on: .white, width: 440, height: 860)
        return drawing.isPainted(in: CGRect(screen.room.notices(screen.pose(at: test.clock.now))))
    }

    @Test
    func `the lines stand around the middle, and closer together when there are three`() throws {
        let one = try #require(Self.rows([.notStored]).first)
        let two = try Self.tops([.notStored, .updateNeeded])
        let three = try Self.tops([.notStored, .updateNeeded, .holidaysOpen])
        #expect(two[1] - two[0] == 17 && three[1] - three[0] == 16)
        #expect(abs(one - two[0] - 8) <= 1)
        #expect(abs(one - three[0] - 19) <= 1, "The line around the question needs 6 more")
        #expect(Self.rows([]).isEmpty)
    }

    @Test(arguments: [[Notice.updateNeeded], [.notStored, .updateNeeded]])
    func `the line around a question does not cross the text above it`(above: [Notice]) throws {
        let drawing = Self.drawing(above + [.holidaysOpen])
        // Here the line is seen, but the text above it, which goes below its foot, is shorter.
        let besideText = Self.width / 2 - 68
        let line = try #require(
            (0..<Self.height).first { drawing.brightness(besideText, $0) < 255 }
        )
        let middle = Self.width / 2 - 60..<Self.width / 2 + 60
        #expect(middle.allSatisfy { drawing.brightness($0, line + 1) == 255 })
    }

    @Test
    func `a question has a line around it and the others have none`() {
        let text = Self.drawing([.updateNeeded])
        let question = Self.drawing([.holidaysOpen])
        // The hairline runs three points above and below the line of text, which is 16 high.
        let (head, foot) = (30 - 8 - 3, 30 + 8 + 2)
        let middle = Self.width / 2
        for row in [head, foot] {
            #expect((row - 1...row + 1).contains { question.brightness(middle, $0) < 250 })
            #expect((row - 1...row + 1).allSatisfy { text.brightness(middle, $0) == 255 })
        }
    }

    @Test
    func `the notices are between the buttons of the week of today`() async throws {
        let test = try TestSession { settings in
            let holiday = EventTitle("Public holiday")
            settings.select(holiday, in: .holidays, isSelected: false, at: .now)
        }
        await test.follow()
        #expect(try test.figures().notices == [.holidaysOpen])
        #expect(Self.isPainted(test))
        test.finish(.tap(.settings(nil)))
        #expect(!Self.isPainted(test))
    }

    @Test
    func `without access they have the same place, or follow the button in a list`() throws {
        let later = try SettingsDocument.later()
        let page = try #require(TestSession(access: .denied) { $0 = later }.session.missingAccess)
        let quiet = try #require(TestSession(access: .denied).session.missingAccess)
        #expect(page.notices == [.updateNeeded] && quiet.notices.isEmpty)
        let place = CGRect(x: 60, y: 860 - 9 - 48, width: 320, height: 48)
        #expect(Self.drawing(page, foot: place).isPainted(in: place))
        #expect(!Self.drawing(quiet, foot: place).isPainted(in: place))
        let list = Self.drawing(page, foot: nil)
        #expect(!list.isPainted(in: place))
        #expect(list.foot > Self.drawing(quiet, foot: nil).foot)
    }
}
