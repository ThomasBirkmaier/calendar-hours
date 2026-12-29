import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The time with the commute on its ways between column, page and sheet and between what is open,
/// in steps of a frame.
struct CommuteWayTests {
    /// Something that a person does.
    enum Act: Sendable {
        case window(Size)
        case phone(Room)
        case tap(Place.Open)
    }

    /// What stands in a window at one moment.
    private struct Frame {
        let width: Double
        let standing: Standing
        let commute: [CommutePlace]
        let heights: Heights
        private let text: Double

        /// Which month or year has its lower edge in the digits that are seen there, or nil.
        ///
        /// A hairline or the frame around the hours lies on this edge.
        private var crossing: String? {
            let edges = [heights.month.bottom, heights.year.bottom]
            return zip(commute.suffix(2), edges)
                .first { place, edge in
                    place.opacity > 0.01 && place.foot - 10 * text...place.foot ~= edge
                }
                .map { place, _ in "an edge in digits of \(place.opacity)" }
        }

        init(_ room: Room, _ pose: Pose) {
            (width, standing) = (room.size.width, Standing(room, pose))
            commute = Period.Unit.allCases.map { room.placeOfCommute(in: $0, pose) }
            heights = room.heights(pose)
            text = room.text
        }

        /// Returns what is wrong with the next frame, or nil.
        func fault(to next: Self) -> String? {
            // A window that gets another size at once does not lead anything anywhere.
            guard width == next.width else { return next.standing.shared ?? next.crossing }
            let steps = zip(commute, next.commute)
                .map { max(abs($0.opacity - $1.opacity), abs($0.besideName - $1.besideName)) }
            let flash = steps.contains { $0 > 0.25 } ? "comes at once" : nil
            let jump = standing.jump(to: next.standing, most: width / 14)
            return next.standing.shared ?? next.crossing ?? jump ?? flash
        }
    }

    private static let training = CalendarID("Training")
    private static let column = Act.window(Size(width: 440, height: 720))
    private static let page = Act.window(Size(width: 860, height: 600))
    private static let sheet = Act.window(Size(width: 1_120, height: 720))
    private static let lowSheet = Act.window(Size(width: 1_120, height: 640))
    private static let phones = [(375.0, 647.0, 1.0), (375, 729, 1.235), (402, 778, 1)]
        .map { Act.phone(Room(size: Size(width: $0, height: $1), text: $2)) }
    private static let ways = [page, sheet, page, column, lowSheet, column]
    /// How long the next act waits: until everything rests, or so short that each way turns round.
    private static let pauses = [0.7, 0.2, 0.11]

    /// Returns the frames after some acts, each 8 ms after the last one, and before and
    /// after them one at rest.
    private func frames(
        in window: Act,
        after open: Place.Open?,
        _ acts: [Act],
        every pause: Double,
        onSite: Double = 1,
    ) -> [Frame] {
        var screen = Screen.on()
        let frame = { (screen: Screen, moment: Date) in
            Frame(screen.room, screen.pose(at: moment).with(.onSite, onSite))
        }
        let act = { (act: Act, screen: inout Screen, moment: Date) in
            switch act {
            case .window(let size): screen.adapt(to: .window(size), at: moment)
            case .phone(let room): screen.adapt(to: room, at: moment)
            case .tap(let open): screen.take(.tap(open), at: moment)
            }
        }
        for first in [window] + (open.map { [.tap($0)] } ?? []) { act(first, &screen, start - 9) }
        var frames = [frame(screen, start)]
        for (index, next) in acts.enumerated() {
            let moment = start + Double(index) * pause
            act(next, &screen, moment)
            let last = index == acts.count - 1 ? 0.9 : pause
            frames += stride(from: 0, to: last, by: 0.008).map { frame(screen, moment + $0) }
        }
        return frames + [frame(screen, start + 60)]
    }

    /// Returns what is wrong in some frames, each with its number.
    private func faults(_ frames: [Frame]) -> [String] {
        zip(frames, frames.dropFirst()).enumerated()
            .compactMap { index, pair in
                pair.0.fault(to: pair.1).map { "\(index): \($0)" }
            }
    }

    @Test(
        arguments: [nil, .hours(.week), .hours(.month), .hours(.year), .attendance(.month)]
            as [Place.Open?],
        pauses,
    )
    func `nothing jumps or passes over something between column, page and sheet`(
        open: Place.Open?,
        pause: Double,
    ) {
        for onSite in pause == 0.2 ? [1.0, 0] : [1] {
            let frames = frames(
                in: Self.column,
                after: open,
                Self.ways,
                every: pause,
                onSite: onSite,
            )
            #expect(faults(frames).isEmpty)
            let last = frames.last?.commute.map(\.opacity)
            let units = Period.Unit.allCases
            #expect(last == units.map { open == .hours($0) ? onSite : 0 })
        }
    }

    @Test(arguments: [column, page, sheet, lowSheet], pauses)
    func `nothing jumps or passes over something while one opens after the other`(
        window: Act,
        pause: Double,
    ) {
        // The settings of a column make one line of the week with its days, as on a phone.
        let isWide = if case .window(let size) = window { size.width > 600 } else { false }
        let opens: [Place.Open] =
            [.hours(.month)] + (isWide ? [.settings(nil), .settings(nil)] : [])
            + [
                .hours(.year), .other(Self.training, .year), .attendance(.year), .hours(.month),
                .hours(.month),
            ]
        #expect(faults(frames(in: window, after: nil, opens.map(Act.tap), every: pause)).isEmpty)
    }

    @Test(arguments: phones, pauses)
    func `on a phone no hairline goes through it while its row gets lower and higher`(
        phone: Act,
        pause: Double,
    ) {
        for unit in [Period.Unit.month, .year] {
            let hours = Place.Open.hours(unit)
            let opens: [Place.Open] = [
                hours, .work(unit), hours, .others(unit), hours, .other(Self.training, unit),
                hours, hours,
            ]
            #expect(
                faults(frames(in: phone, after: nil, opens.map(Act.tap), every: pause)).isEmpty,
                "\(unit)",
            )
        }
    }

    @Test
    func `the strip of a page stands still from the hours of a month to those of a year`() {
        let taps = [Act.tap(.hours(.year)), .tap(.hours(.month))]
        let strips = frames(in: Self.page, after: .hours(.month), taps, every: 0.7)
            .map(\.heights.strip)
        #expect(strips.allSatisfy { abs($0 - strips[0]) < 0.5 })
        #expect(
            abs(strips[0] - frames(in: Self.page, after: nil, [], every: 0)[0].heights.strip - 16)
                < 1e-9
        )
    }

    @Test(arguments: [page, sheet], pauses)
    func `no row moves when days on site and a calendar take the place of each other`(
        window: Act,
        pause: Double,
    ) {
        let opens = [Place.Open.other(Self.training, .month), .attendance(.month)]
        let rest = frames(in: window, after: nil, [], every: 0)[0].heights
        let frames = frames(
            in: window,
            after: opens[1],
            (opens + opens).map(Act.tap),
            every: pause,
        )
        #expect(frames.allSatisfy { $0.heights.month == rest.month })
        #expect(frames.allSatisfy { $0.heights.strip == rest.strip })
    }
}
