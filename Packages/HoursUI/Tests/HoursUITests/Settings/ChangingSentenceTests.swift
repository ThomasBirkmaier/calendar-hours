import AppKit
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The sentences that change with the days on site", .timeLimit(.minutes(1)))
struct ChangingSentenceTests {
    /// The paper that a sentence is drawn on.
    private struct Page: ViewModifier {
        /// How wide the list for large text is, or nil for the settings.
        let list: Double?
        /// Whether what moves does so at once, so that it is seen.
        let isAtOnce: Bool

        func body(content: Content) -> some View {
            content
                .frame(width: list.map { CGFloat($0) }, alignment: .leading)
                .padding(6)
                .frame(width: 400, height: 90, alignment: .topLeading)
                .background(.white)
                .environment(\.isList, list != nil)
                .environment(\.palette, TonePalette(.light, .standard))
                .transaction { $0.disablesAnimations = isAtOnce }
        }
    }

    private static let area = CGRect(x: 0, y: 0, width: 400, height: 90)
    private let test: TestSession

    init() async throws {
        test = try TestSession()
        await test.follow()
        test.finish(.tap(.settings(nil)))
    }

    /// Fails, because nobody taps while something is drawn.
    private static func isNotTapped(_ step: Step) {
        Issue.record("Nobody has asked for \(step).")
    }

    /// Returns the sentence about the commute, after its calendar has got its role or lost it.
    private func sentence(_ isCounted: Bool) async throws -> SettingsSentence {
        if test.session.screen.place.countsDaysOnSite != isCounted {
            try await test.countDaysOnSite(isCounted)
            test.rest()
        }
        return try #require(test.page?.sentences.first { $0.id == .calendars(.commute) })
    }

    /// Returns a sentence as the settings show it, or on two lines as the list for large text does.
    private func view(
        of sentence: SettingsSentence,
        isResting: Bool = false,
        list: Double? = nil,
        isAtOnce: Bool = true,
    ) -> some View {
        ChangingSentence(sentence: sentence, isResting: isResting, take: Self.isNotTapped)
            .modifier(Page(list: list, isAtOnce: isAtOnce))
    }

    /// Returns the same sentence with a word that has its own frame.
    private func usual(
        _ sentence: SettingsSentence,
        isResting: Bool = false,
        list: Double? = nil,
    ) -> some View {
        SentenceView(
            sentence: sentence,
            isResting: isResting,
            take: Self.isNotTapped,
            place: nil,
        )
        .modifier(Page(list: list, isAtOnce: true))
    }

    private func width(of sentence: SettingsSentence) -> Double {
        Drawing.width(
            of: SentenceView(
                sentence: sentence,
                isResting: false,
                take: Self.isNotTapped,
                place: nil,
            )
        )
    }

    private func host<Shown: View>(_ view: Shown) -> NSHostingView<Shown> {
        let host = NSHostingView(rootView: view)
        host.frame = Self.area
        return host
    }

    /// Returns what stands there after sentences that follow each other in a window, each while the
    /// one before it still fades.
    private func settled(
        after sentences: [SettingsSentence],
        list: Double?,
    ) async throws -> Drawing {
        let host = host(view(of: try #require(sentences.first), list: list, isAtOnce: false))
        let window = NSWindow()
        window.isReleasedWhenClosed = false
        window.contentView?.addSubview(host)
        for sentence in sentences {
            host.rootView = view(of: sentence, list: list, isAtOnce: false)
            host.layoutSubtreeIfNeeded()
            try await Task.sleep(for: .seconds(0.03))
        }
        try await Task.sleep(for: .seconds(0.7))
        host.removeFromSuperview()
        return try Drawing(of: host, on: .white)
    }

    @Test(arguments: [false, true], [false, true])
    func `it looks like every other sentence`(isCounted: Bool, isList: Bool) async throws {
        let sentence = try await sentence(isCounted)
        let list = isList ? 160.0 : nil
        for isResting in [false, true] {
            let view = view(of: sentence, isResting: isResting, list: list)
            let drawing = try Drawing(of: host(view), on: .white)
            let other = host(usual(sentence, isResting: isResting, list: list))
            let usual = try Drawing(of: other, on: .white)
            #expect(drawing.contents(of: Self.area) == usual.contents(of: Self.area))
            // In the list the word stands below the rest.
            #expect(isList ? usual.foot > 42 : usual.foot < 42, "\(usual.foot)")
        }
    }

    @Test(arguments: [false, true])
    func `it has its frame from the first moment on`(isCounted: Bool) async throws {
        let sentence = try await sentence(isCounted)
        let drawing = try Drawing(of: host(view(of: sentence, isAtOnce: false)), on: .white)
        let usual = try Drawing(of: host(usual(sentence)), on: .white)
        #expect(drawing.contents(of: Self.area) == usual.contents(of: Self.area))
    }

    @Test
    func `the frame goes to the next word`() async throws {
        let (last, next) = (try await sentence(true), try await sentence(false))
        let host = host(view(of: last))
        let before = try Drawing(of: host, on: .white)
        host.rootView = view(of: next)
        let after = try Drawing(of: host, on: .white)
        let fresh = try Drawing(of: self.host(view(of: next)), on: .white)
        #expect(after.contents(of: Self.area) == fresh.contents(of: Self.area))
        #expect(after.contents(of: Self.area) != before.contents(of: Self.area))
    }

    @Test
    func `the frame is around the word that comes last, also one that comes back`() async throws {
        let (first, second) = (try await sentence(true), try await sentence(false))
        // In a list of this width only one of them needs a second line. So the other one, which
        // still fades, moves in their middle and tells its place once more.
        let between = (width(of: first) + width(of: second)).half
        for list in [nil, between] {
            for (last, other) in [(first, second), (second, first)] {
                let still = try await settled(after: [last], list: list)
                for ways in [[other, last], [last, other, last]] {
                    let moved = try await settled(after: ways, list: list)
                    let isAlike = moved.contents(of: Self.area) == still.contents(of: Self.area)
                    #expect(isAlike, "\(ways.compactMap(\.words.first?.text)), \(list ?? 0)")
                }
            }
        }
    }

    @Test
    func `the quiet word is as light as the words around it until its question is open`()
        async throws
    {
        let quiet = try #require(try await sentence(false).words.first)
        #expect(quiet.isQuiet && !quiet.isMissing)
        #expect(FramedWordStyle.Look(of: quiet, isResting: false) == .quiet)
        #expect(FramedWordStyle.Look(of: quiet, isResting: true) == .resting)
        _ = try test.ask(.calendars(.commute))
        let open = try #require(try await sentence(false).words.first)
        #expect(FramedWordStyle.Look(of: open, isResting: false) == .open)
        #expect(try #require(try await sentence(true).words.first).isQuiet == false)
    }

    @Test
    func `only the letters of the quiet word get wider as its question opens`() async throws {
        for isCounted in [false, true] {
            let closed = width(of: try await sentence(isCounted))
            _ = try test.ask(.calendars(.commute))
            let open = width(of: try await sentence(isCounted))
            #expect(isCounted ? open == closed : open > closed + 1)
            test.finish(.tap(.settings(.calendars(.commute))))
        }
    }

    @Test
    func `the place of the last sentence closes and opens again`() throws {
        let slot = { (isThere: Bool) in
            VStack(spacing: 0) {
                SentenceSlot(isThere: isThere) { Color.black.frame(height: 20) }
                Color.black.frame(height: 4)
            }
            .frame(width: Self.area.width, height: Self.area.height, alignment: .top)
            .transaction { $0.disablesAnimations = true }
        }
        let host = host(slot(true))
        #expect(try Drawing(of: host, on: .white).foot == 24)
        host.rootView = slot(false)
        #expect(try Drawing(of: host, on: .white).foot == 4)
        host.rootView = slot(true)
        #expect(try Drawing(of: host, on: .white).foot == 24)
    }

    @Test
    func `on its way the place has the room of the sentence that has gone`() throws {
        let slot = { (isThere: Bool, part: Double) in
            VStack(spacing: 0) {
                Unfolded(part: part, height: nil) {
                    KeptRoom(isThere: isThere) { Color.black.frame(height: 20) }
                }
                Color.black.frame(height: 4)
            }
            .frame(width: Self.area.width, height: Self.area.height, alignment: .top)
        }
        let host = host(slot(true, 1))
        #expect(try Drawing(of: host, on: .white).foot == 24)
        for part in [1, 0.5, 0.25] {
            host.rootView = slot(false, part)
            let drawing = try Drawing(of: host, on: .white)
            #expect(drawing.foot == Int(20 * part) + 4 && drawing.brightness(200, 1) > 250)
        }
    }
}
