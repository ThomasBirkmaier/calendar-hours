import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What a pointer shows on the strip.
struct PointerLabelTests {
    private static let windows = [
        Size(width: 400, height: 600), Size(width: 440, height: 944),
        Size(width: 760, height: 700), Size(width: 860, height: 600),
        Size(width: 1_120, height: 720), Size(width: 2_560, height: 1_400),
    ]
    private static let opens: [Place.Open?] = [
        nil, .hours(.month), .hours(.year), .attendance(.week), .attendance(.month),
        .attendance(.year), .other(CalendarID("Training"), .week),
    ]
    private static let reason = "Day of a Reason with a Long Name"

    /// Ordinary days in all of 2026 with a target, a holiday and another calendar.
    private static let known = Result {
        var scenario = Scenario()
        scenario.calendars.append("Training")
        scenario.addOrdinaryDays(Day(29, 12, 2_025)...Day(31, 12, 2_026))
        scenario.select(reason, in: .holidays)
        scenario.addAllDay(
            reason,
            on: Day(19, 10, 2_026)...Day(19, 10, 2_026),
            in: Scenario.holidays,
        )
        for day in [Day(6, 10, 2_026), Day(27, 10, 2_026)] {
            scenario.add("Run", on: day, at(18)..<at(19, 30), in: "Training")
        }
        try scenario.setTarget(36)
        return scenario.picture
    }

    private let picture: StripPicture

    init() throws { picture = try Self.known.get() }

    private func screen(_ window: Size, _ open: Place.Open?) -> Screen {
        var screen = Screen.on()
        screen.adapt(to: .window(window), at: start - 9)
        if let open { screen.take(.tap(open), at: start - 9) }
        return screen
    }

    /// Returns the picture in which something is read for long.
    private func picture(_ read: Pointed?) -> StripPicture {
        var pointer = PointerReading()
        pointer.read(read, at: start - 9)
        return picture.read(by: pointer, at: start)
    }

    /// Returns the label of what is read.
    private func label(_ read: Pointed?, _ scale: StripScale) -> [Mark] {
        picture(read).label(on: scale, width: Ruler.wideWidth)
    }

    /// Returns what the label says, with one space between its words.
    private func text(_ label: [Mark]) -> String {
        label.compactMap { $0.label?.texts.first }.joined(separator: " ")
    }

    @Test(arguments: windows, opens)
    func `it stands clear of the glass and of the window over whatever a pointer can read`(
        window: Size,
        open: Place.Open?,
    ) throws {
        let screen = screen(window, open)
        let scale = screen.scale(at: start)
        let glass = RunnerShape(on: scale).box
        var texts = Set<String>()
        for left in stride(from: 1.0, to: window.width, by: 23) {
            let spot = Spot(left: left, top: scale.level(of: .tuesday))
            guard let read = screen.pointed(at: spot, start) else { continue }
            let marks = label(read, scale)
            // Of a day that has not been read yet there is nothing to say.
            guard !picture.texts.forms(of: read, with: nil).isEmpty else {
                #expect(marks.isEmpty)
                continue
            }
            let box = try #require(marks.first?.block)
            texts.insert(text(marks))
            #expect(marks.first?.tone == .open && marks.allSatisfy { $0.opacity == 1 })
            // Its edges lie between the pixels.
            #expect(abs(box.top - scale.frame.top - 5) <= 0.5 && abs(box.height - 18) <= 0.5)
            #expect(box.left >= 7.5 && box.right <= window.width - 7.5)
            #expect(box.right <= glass.left - 5.5 || box.left >= glass.right + 5.5)
            // Its words stand one after the other inside of it, each with its whole width.
            var end = box.left + 5.5
            for label in marks.compactMap(\.label) {
                let width = Ruler.wideWidth(of: label.texts[0], label.style)
                #expect(label.room.left >= end && label.room.width > width)
                end = label.room.left + width + 3.5
            }
            #expect(end <= box.right - 2)
            // It has the middle of its week where nothing is in the way.
            let middle = scale.middle(of: read.week)
            let isFree =
                box.left > 8.5 && box.right < window.width - 8.5
                && (box.right < glass.left - 6.5 || box.left > glass.right + 6.5)
            #expect(!isFree || abs(box.middle - middle) <= 0.5)
        }
        #expect(texts.count > 2)
    }

    @Test
    func `it says less before it goes to the other side of the glass`() {
        let screen = screen(Size(width: 1_120, height: 720), nil)
        let (scale, week) = (screen.scale(at: start), picture.present - 1)
        let forms = picture.texts.forms(of: .week(week), with: nil)
        let long = "5 – 11 Oct 37.5 / 36 60%"
        #expect(text(label(.week(week), scale)) == long)
        // What fits into rooms so wide.
        func fits(_ widths: Double...) -> [String?] {
            var left = 0.0
            let rooms = widths.map { width in
                defer { left += width }
                return Box(left: left, top: 0, width: width, height: 18)
            }
            let label = PointerLabel(forms, over: 0, in: rooms, .even)
            return [
                label.map { text($0.marks) },
                label.flatMap { $0.marks.first?.block?.left }
                    .map { $0 < widths[0] ? "own" : "other" },
            ]
        }
        #expect(fits(230, 400) == [long, "own"])
        #expect(fits(190, 400) == ["5 – 11 Oct 37.5 / 36", "own"])
        #expect(fits(140, 400) == ["5 – 11 Oct 37.5", "own"])
        #expect(fits(120, 400) == [long, "other"])
        #expect(fits(-20, 90) == [nil, nil])
    }

    @Test(arguments: opens)
    func `the week or the day that is read has its full tone, and nothing else changes`(
        open: Place.Open?
    ) {
        let scale = screen(Size(width: 1_120, height: 720), open).scale(at: start)
        let isGrid = scale.pose.showsDays
        let week = picture.present + 2
        let monday = Weeks.week(week).days.lowerBound
        let read = isGrid ? Pointed.day(monday) : .week(week)
        let (plain, marks) = (picture.marks(on: scale), picture(read).marks(on: scale))
        #expect(plain.count == marks.count && picture(nil).marks(on: scale) == plain)
        let changed = zip(plain, marks).filter { $0 != $1 }.map(\.1)
        #expect(!changed.isEmpty)
        let column = scale.middle(of: week)
        let tones: [Tone] =
            scale.pose.calendar > 0 ? [.soft, .ink] : [.site, .home, .ink, .siteText]
        for mark in changed {
            let box = mark.bounds
            #expect(abs(box.middle - column) < 1 && mark.blend == nil)
            #expect(tones.contains(mark.tone))
            #expect(!isGrid || box.contains(Spot(left: column, top: scale.level(of: .monday))))
        }
        // The line at its target goes with it, where there are lines.
        let isOnlyWork = !isGrid && scale.pose.calendar == 0
        #expect(changed.contains { $0.weight != nil } == isOnlyWork)
        // Its date has the weight of the one that is read.
        let dates = changed.compactMap(\.label)
        #expect(open != nil || dates.map(\.style) == [Design.Label.read])
        #expect(picture(read).runner(on: scale) == picture.runner(on: scale))
    }

    @Test
    func `for a day of the week in the glass it stands on the left of it`() {
        let scale = screen(Size(width: 1_120, height: 720), .attendance(.month)).scale(at: start)
        let marks = label(.day(Day(13, 10, 2_026)), scale)
        #expect(text(marks) == "Tue 13 Oct On site 7.5")
        #expect(abs((marks.first?.block?.right ?? 0) + 6 - RunnerShape(on: scale).box.left) <= 0.5)
    }

    @Test
    func `it comes and goes evenly, and there is none without anything to say`() {
        let scale = screen(Size(width: 1_120, height: 720), nil).scale(at: start)
        #expect(label(nil, scale).isEmpty)
        let grid = screen(Size(width: 1_120, height: 720), .attendance(.week)).scale(at: start)
        #expect(label(.day(Day(17, 10, 2_026)), grid).isEmpty)
        var pointer = PointerReading()
        pointer.read(.week(picture.present - 1), at: start)
        let coming = picture.read(by: pointer, at: start + 0.06)
        let part = pointer.seen(at: start + 0.06).label
        #expect(coming.label(on: scale, width: Ruler.width).allSatisfy { $0.opacity == part })
        #expect(picture.read(by: pointer, at: start).label(on: scale, width: Ruler.width).isEmpty)
    }

    @Test(arguments: [Pointed.week(0), .day(Day(13, 10, 2_026))])
    func `while the strip runs on it changes the side of the glass where nobody sees it`(
        read: Pointed
    ) {
        let size = Size(width: 1_120, height: 720)
        let open: Place.Open? = if case .day = read { .attendance(.week) } else { nil }
        let pose = Pose.resting(open, in: .sheet)
        let week = read.week == 0 ? picture.present : read.week
        let shown = read.week == 0 ? Pointed.week(week) : read
        var last: (left: Double, opacity: Double)?
        for step in -100...100 {
            let now = pose.with(.week, Double(week) + Double(step) / 100)
            let scale = StripScale(
                now,
                telling: Weeks.thursday(of: week),
                in: Room.window(size).stripSpace(now),
                on: .sharpest,
            )
            guard let mark = label(shown, scale).first, let box = mark.block else { continue }
            // A quarter of a week behind the cursor it changes from side to side.
            #expect((mark.opacity == 0) == (step == -25))
            if let last {
                #expect(abs(box.left - last.left) * min(mark.opacity, last.opacity) < 8)
                #expect(abs(mark.opacity - last.opacity) < 0.05)
            }
            last = (box.left, mark.opacity)
        }
        #expect(last?.opacity == 1)
    }
}
