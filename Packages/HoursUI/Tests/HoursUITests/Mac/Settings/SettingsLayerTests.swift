import CoreGraphics
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The text of the settings behind the figures of a window")
struct SettingsLayerTests {
    /// A window of each kind, from the narrowest to the widest.
    nonisolated private static let sizes = [
        CGSize(width: 440, height: 720), CGSize(width: 756, height: 600),
        CGSize(width: 1_120, height: 720),
    ]
    /// How far the first signs of a sentence stand over the left edge of its column.
    private static let signs = 9.0

    private let test: TestSession

    init() async throws {
        test = try TestSession()
        await test.follow()
    }

    /// Lets the window have a size, and opens the settings.
    private func open(in size: CGSize) {
        let room = Room(size: Size(width: size.width, height: size.height), hasTitleBar: true)
        test.session.adapt(to: room, reducesMotion: false)
        test.rest()
        test.session.take(.tap(.settings(nil)))
    }

    /// Returns where the text stands now, and what is seen of it.
    private func layer(_ size: CGSize) throws -> (SettingsSpace, Drawing) {
        let screen = test.session.screen
        let space = screen.room.settingsSpace(screen.pose(at: test.clock.now))
        let take: (Tap) -> Void = { Issue.record("Nobody has asked for \($0).") }
        let layer = SettingsLayer(
            page: test.page,
            space: space,
            room: screen.room,
            formats: test.session.formats,
            take: take,
        ) { sentence in
            #expect(sentence == nil, "No pointer lies on a sentence.")
        }
        return (space, try Drawing(inWindow: layer, on: .white, size))
    }

    @Test(arguments: sizes)
    func `it stands in its columns and nowhere else`(size: CGSize) throws {
        open(in: size)
        test.rest()
        let (space, drawing) = try layer(size)
        var end = 0.0
        for column in space.columns {
            #expect(drawing.isPainted(in: CGRect(column)))
            let free = CGRect(
                x: end,
                y: 0,
                width: column.left - Self.signs - end,
                height: size.height,
            )
            #expect(!drawing.isPainted(in: free))
            end = column.right + 1
        }
        let right = CGRect(x: end, y: 0, width: size.width - end, height: size.height)
        #expect(!drawing.isPainted(in: right))
        let below = CGRect(
            x: 0,
            y: space.edge,
            width: size.width,
            height: size.height - space.edge,
        )
        #expect(!drawing.isPainted(in: below))
    }

    @Test(arguments: sizes)
    func `on the way it ends where the figures begin`(size: CGSize) throws {
        open(in: size)
        var edges: [Double] = []
        while test.session.restsFrom > test.clock.now {
            let (space, drawing) = try layer(size)
            let top = max(space.edge, 0).rounded(.up)
            let below = CGRect(x: 0, y: top, width: size.width, height: size.height - top)
            #expect(!drawing.isPainted(in: below))
            edges.append(space.edge)
            test.clock.go(on: 0.1)
        }
        #expect(edges.count > 3 && edges == edges.sorted())
    }
}
