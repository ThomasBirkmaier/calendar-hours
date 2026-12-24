import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct ScrollTests {
    private static let opens: [Place.Open?] = [nil, .hours(.month), .hours(.year)]

    @Test(arguments: [-6_000.0, -900, -40, 0, 300, 2_500, 8_000], opens)
    func `a flick rests on a week that lies in the direction of the finger`(
        speed: Double,
        open: Place.Open?,
    ) {
        var screen = Screen.on()
        if let open { screen.take(.tap(open), at: start - 9) }
        let first = screen.pose(at: start).week
        var view = FakeScrollView()
        let places = view.flick(&screen, by: speed / 60, speed: speed)
        let last = screen.pose(at: view.moment).week
        #expect(last == last.rounded())
        #expect(last == Double(Weeks.number(of: screen.place.day)))
        #expect(screen.restsFrom <= view.moment)
        let direction = screen.place.unit == .year ? -1.0 : 1
        #expect((last - first) * speed * direction >= 0)
        // After the finger has left, the strip never turns back on its way.
        let steps = zip(places, places.dropFirst()).map { ($1 - $0) * (last - places[0]) }
        #expect(steps.allSatisfy { $0 >= -1e-9 })
    }

    @Test(arguments: [-8_000.0, -1_500, 1_500, 8_000])
    func `the figures tell of the week under the cursor in every frame of a flick`(speed: Double) {
        var screen = Screen.on()
        screen.scroll(.touched(0), at: start)
        var passed: Set<Int> = []
        for step in 1...200 {
            let moment = start + Double(step) * frame
            screen.scroll(.moved(Double(step) * frame * speed), at: moment)
            #expect(screen.tellsOfWeekUnderCursor(at: moment))
            passed.insert(Weeks.number(of: screen.day(at: moment)))
        }
        #expect(passed.count > 40)
    }

    @Test
    func `an offset that nobody scrolled to moves nothing`() {
        var screen = Screen.on()
        let before = screen
        for offset in [0.0, 56, 1_000_000, -300] { screen.scroll(.moved(offset), at: start) }
        screen.scroll(.rested, at: start)
        #expect(screen == before)
        #expect(screen.landing(near: 777, at: start) == 777)
    }

    @Test
    func `the scroll view can go back to its middle after every flick, so the strip has no end`() {
        var screen = Screen.on()
        var view = FakeScrollView()
        let first = screen.pose(at: view.moment).week
        for _ in 0..<60 { _ = view.flick(&screen, by: 300, speed: 8_000) }
        #expect(screen.pose(at: view.moment).week - first > 4_000)
        #expect(view.offset == FakeScrollView.middle)
    }

    @Test
    func `the strip follows the finger while the zoom still runs`() {
        var screen = Screen.on()
        screen.take(.tap(.hours(.month)), at: start)
        screen.scroll(.touched(0), at: start)
        for step in 1...60 {
            let moment = start + Double(step) * frame
            let (before, width) = (screen.pose(at: moment).week, screen.scale(at: moment).width)
            screen.scroll(.moved(Double(step) * 5), at: moment)
            #expect(abs((screen.pose(at: moment).week - before) * width - 5) < 1e-6)
        }
    }

    @Test
    func `a touch that stops the strip is no tap, the next one is`() {
        var screen = Screen.on()
        var view = FakeScrollView()
        _ = view.flick(&screen, by: 100, speed: 4_000, until: 0.3)
        screen.scroll(.touched(view.offset), at: view.moment)
        #expect(screen.tappedWeek(at: 300, view.moment) == nil)
        screen.scroll(.rested, at: view.moment)
        let later = view.moment + 3
        screen.scroll(.touched(0), at: later)
        #expect(screen.tappedWeek(at: 220, later) == Weeks.number(of: screen.place.day))
        #expect(screen.tappedWeek(at: 220 + 56, later) == Weeks.number(of: screen.place.day) + 1)
    }

    @Test(arguments: [440.0, 1_280, 2_560])
    func `a tap beside a year means no week`(width: Double) {
        var screen = Screen.on()
        screen.room = Room(size: CGSize(width: width, height: 860))
        let weeks = Weeks.touching(screen.place.period(.year))
        #expect(screen.tappedWeek(at: 4, start) != nil)
        screen.take(.tap(.hours(.year)), at: start - 9)
        #expect(screen.tappedWeek(at: 4, start) == nil)
        #expect(screen.tappedWeek(at: width - 4, start) == nil)
        let ends = [weeks.lowerBound, weeks.upperBound]
        let points = ends.map { screen.scale(at: start).middle(of: $0) }
        #expect(points.map { screen.tappedWeek(at: $0, start) } == ends)
    }

    /// A mouse sends no touch before its click, so nothing but the time tells the two apart.
    @Test
    func `a click counts again soon after a strip that was stopped has come to rest`() {
        var screen = Screen.on()
        for offset in [0.0, 60] {
            screen.scroll(.touched(offset), at: start)
            screen.scroll(.moved(offset + 60), at: start)
        }
        #expect(screen.tappedWeek(at: 220, start + 1) == nil)
        screen.scroll(.rested, at: start + 1)
        let week = Weeks.number(of: screen.place.day)
        #expect(screen.tappedWeek(at: 220, start + 1.1) == nil)
        #expect(screen.tappedWeek(at: 220, start + 1.5) == week)
        // A second end of the same movement changes nothing.
        screen.scroll(.rested, at: start + 9)
        #expect(screen.tappedWeek(at: 220, start + 9) == week)
    }

    @Test
    func `a click counts again after a step that has taken the strip out of the hand`() {
        var screen = Screen.on()
        screen.scroll(.touched(0), at: start)
        screen.scroll(.touched(0), at: start)
        screen.take(.today, at: start + 1)
        #expect(screen.tappedWeek(at: 220, start + 1) == Weeks.number(of: screen.today))
    }

    @Test
    func `a strip that a step has sent off is stopped by a touch and rests there`() {
        var screen = Screen.on()
        let first = Weeks.number(of: screen.today)
        screen.take(.visit(week: first - 40), at: start)
        let touch = start + 0.2
        let seen = screen.pose(at: touch).week
        screen.scroll(.touched(0), at: touch)
        #expect(screen.pose(at: touch + 5).week == seen)
        #expect(screen.tappedWeek(at: 220, touch) == nil)
        screen.scroll(.rested, at: touch)
        #expect(screen.rests(soonAfter: touch))
        #expect(screen.pose(at: screen.restsFrom).week == seen.rounded())
        #expect(Int(seen) > first - 40 && Int(seen) < first)
    }

    @Test
    func `a touch is a tap as soon as the strip seems to rest`() {
        for after in stride(from: 0.02, through: 0.8, by: 0.02) {
            var screen = Screen.on()
            screen.take(.visit(week: Weeks.number(of: screen.today) + 1), at: start)
            let touch = start + after
            let speed = screen.motion.speed(of: .week, at: touch)
            screen.scroll(.touched(0), at: touch)
            #expect((screen.tappedWeek(at: 220, touch) == nil) == (speed > 0.6))
        }
    }

    @Test(arguments: [-900.0, -150, -30, 30, 150, 900])
    func `in a year the cursor stays under the finger and inside the year`(way: Double) {
        var screen = Screen.on()
        screen.take(.tap(.hours(.year)), at: start - 9)
        let cursor = screen.scale(at: start).cursor
        screen.scroll(.touched(0), at: start)
        screen.scroll(.moved(-way), at: start)
        let place = screen.scale(at: start).cursor
        let edges = 20.0...420
        #expect(edges.contains(place) && screen.place.period(.year).days.contains(screen.place.day))
        if edges.contains(cursor + way) { #expect(abs(place - cursor - way) < 0.001) }
    }

    @Test
    func `a strip that is stopped just beyond a year goes back into it only with the finger`() {
        var screen = Screen.on()
        let last = Weeks.touching(screen.place.period(.year)).upperBound
        screen.take(.visit(week: last + 6), at: start - 9)
        screen.take(.visit(week: last), at: start)
        let touch = start + 0.34
        let seen = screen.pose(at: touch).week
        #expect(seen > Double(last) + 0.2 && seen < Double(last) + 0.5)
        screen.take(.tap(.hours(.year)), at: touch)
        screen.scroll(.touched(0), at: touch)
        screen.scroll(.moved(1), at: touch)
        #expect(screen.pose(at: touch).week == seen)
        screen.scroll(.moved(-40), at: touch)
        #expect(screen.pose(at: touch).week < Double(last))
        screen.scroll(.moved(99), at: touch)
        #expect(screen.pose(at: touch).week == Double(last))
    }

    @Test
    func `a day that was chosen stays until the strip reaches another week`() {
        var screen = Screen.on()
        screen.take(.day(Day(12, 10, 2_026)), at: start - 9)
        screen.scroll(.touched(0), at: start)
        screen.scroll(.moved(20), at: start)
        #expect(screen.place.showsDay && screen.day(at: start) == Day(12, 10, 2_026))
        screen.scroll(.moved(40), at: start)
        #expect(!screen.place.showsDay && screen.day(at: start) == Day(22, 10, 2_026))
    }
}
