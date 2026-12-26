import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The signs beside large text")
struct ListSignsTests {
    private static let side = 120

    /// Returns the box of all that is seen of a view whose signs grow, in the middle of a square.
    private static func box(of sign: some View, grown scale: Double) throws -> CGRect {
        let view =
            sign
            .environment(\.signScale, scale)
            .frame(width: Double(side), height: Double(side))
        let drawing = Drawing(of: view, on: .white, width: side, height: side)
        let places = (0..<side * side).map { ($0 % side, $0 / side) }
            .filter { drawing.isPainted($0, $1) }
        let (lefts, tops) = (places.map(\.0), places.map(\.1))
        let (left, top) = (try #require(lefts.min()), try #require(tops.min()))
        let (right, foot) = (try #require(lefts.max()), try #require(tops.max()))
        return CGRect(x: left, y: top, width: right + 1 - left, height: foot + 1 - top)
    }

    /// Returns whether a sign becomes twice as large on both sides, up to a pixel at each edge.
    private static func grows(_ sign: some View) throws -> Bool {
        let (usual, grown) = (try box(of: sign, grown: 1), try box(of: sign, grown: 2))
        return abs(grown.width - usual.width * 2) <= 3
            && abs(grown.height - usual.height * 2) <= 3 && grown.height > usual.height + 4
    }

    @Test(arguments: [RuleLine.Sign.work, .onSite, .atHome, .dayOff, .target, .today])
    func `the sign of a rule grows`(sign: RuleLine.Sign) throws {
        #expect(try Self.grows(RuleSign(sign: sign)))
    }

    @Test(arguments: [StepSign.more, .earlier, .later, .cross])
    func `the icon of a small button grows`(sign: StepSign) throws {
        #expect(try Self.grows(StepIcon(sign: sign)))
    }

    @Test(arguments: [true, false])
    func `the box of a holiday grows`(isChosen: Bool) throws {
        #expect(try Self.grows(TickBox(isChosen: isChosen)))
    }

    @Test
    func `the ring of a missing calendar grows`() async throws {
        let test = try TestSession { settings in
            let gone = CalendarDescription(title: "Days off", account: "Cloud")
            settings.assign(.vacation, to: gone, at: .distantFuture)
        }
        await test.follow()
        guard case .calendars(let page) = try test.ask(.calendars(.vacation)) else {
            Issue.record("The question for the vacation is not open.")
            return
        }
        // The missing calendar is the first one, and its ring stands before its name.
        let ring = CalendarsView(page: page, explanation: nil) { tap in
            Issue.record("Nobody has asked for \(tap).")
        }
        .frame(width: 300)
        .frame(width: 20, height: 44, alignment: .topLeading)
        .clipped()
        #expect(try Self.grows(ring))
    }

    @Test
    func `the bars of a week grow with their place`() {
        let week = WeekShape(days: [1, 0.5, 0, 1, 1, 0, 0])
        let box = CGRect(x: 0, y: 0, width: WeekShape.width, height: ChoiceDesign.Week.height)
        let twice = CGAffineTransform(scaleX: 2, y: 2)
        let (usual, grown) = (week.path(in: box), week.path(in: box.applying(twice)))
        for left in stride(from: 1.0, to: box.width, by: 2) {
            for top in stride(from: 1.0, to: box.height, by: 2) {
                let spot = CGPoint(x: left, y: top)
                #expect(grown.contains(spot.applying(twice)) == usual.contains(spot))
            }
        }
    }

    @Test(arguments: [(1, 1), (1.2, 1.2), (1.6, 1.6), (3, 1.6)])
    func `signs grow with the text up to a limit`(text: Double, signs: Double) {
        #expect(ListDesign.signs(beside: text) == signs)
    }

    @Test
    func `the list asks for larger signs`() async throws {
        let test = try TestSession()
        await test.follow()
        // On a Mac the texts of the list keep their size, so only the signs can differ.
        let size = CGSize(width: 440, height: 1_600)
        let lists = try [1, 1.6, 3]
            .map { text in
                let list = ListView(session: test.session) { tap in
                    Issue.record("Nobody asks for \(tap).")
                }
                .environment(\.textScale, text)
                return try Drawing(inWindow: list, on: .white, size)
                    .contents(of: CGRect(origin: .zero, size: size))
            }
        #expect(lists[0] != lists[1] && lists[1] == lists[2])
    }

    // The system blurs the texts below the buttons only when something is drawn there.
    @Test
    func `the place of the buttons has a trace of colour that no eye sees`() {
        let edge = ListEdge().environment(\.palette, TonePalette(.dark, .standard))
        let light = Drawing(of: edge, on: .white).brightness(50, 50)
        #expect(250...254 ~= light)
    }
}
