import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The light on the picture while the settings of a window are read.
struct SettingsLightTests {
    private static let vacation = Place.Question.calendars(.vacation)
    /// A moment at which every light has come or gone.
    private static let later = start + 5

    /// Returns a window with the settings, and perhaps a question of them, open.
    private func window(_ question: Place.Question? = nil, _ width: Double = 1_120) -> Screen {
        var screen = Screen.on()
        screen.adapt(to: .window(width), at: start)
        screen.take(.tap(.settings(question)), at: start)
        return screen
    }

    /// Returns what is seen of the parts of the picture once the light rests.
    private func levels(_ pointed: Place.Question?, on screen: Screen) -> [Light.Part: Double] {
        var light = SettingsLight()
        light.read(pointed, on: screen, at: start)
        let seen = light.light(at: Self.later)
        return Dictionary(uniqueKeysWithValues: Light.Part.allCases.map { ($0, seen[$0]) })
    }

    @Test
    func `everything is lit until a sentence is read, and once no sentence is`() {
        var light = SettingsLight()
        light.read(nil, on: window(), at: start)
        #expect(light == SettingsLight() && light.light(at: start) == .full)
        light.read(Self.vacation, on: window(), at: start)
        #expect(light.light(at: start) == .full && light.restsFrom(at: start) < start + 1.5)
        #expect(light.light(at: start + 0.2) != .full && light.light(at: Self.later) != .full)
        light.read(nil, on: window(), at: Self.later)
        #expect(light.light(at: Self.later + 5) == .full)
        #expect(light.restsFrom(at: Self.later + 5) == .distantPast)
    }

    @Test(arguments: [
        (Place.Question.calendars(.work), [Light.Part.hours, .names, .site, .home, .scale]),
        (.calendars(.vacation), [.daysOff, .scale]), (.calendars(.holidays), [.daysOff, .scale]),
        (.titles(.holidays), [.daysOff, .scale]), (.titles(.sickness), [.daysOff, .scale]),
        (.calendars(.commute), [.commute, .site, .rates, .rateOfMonth]),
        (.targets, [.target, .scale]), (.goal, [.goal, .rateOfMonth]),
    ])
    func `what a sentence is about stays lit, and its open question lets the rest go further`(
        question: Place.Question,
        lit: [Light.Part],
    ) {
        let (pointed, asked) = (
            levels(question, on: window()), levels(nil, on: window(question)),
        )
        for part in Light.Part.allCases {
            let isNeeded = part == .names || part == .scale
            #expect(pointed[part] == (lit.contains(part) ? 1 : 0.42))
            #expect(asked[part] == (lit.contains(part) ? 1 : isNeeded ? 0.42 : 0.27))
        }
        // The one that is open counts, wherever the pointer is.
        #expect(levels(.goal, on: window(question)) == asked)
    }

    @Test
    func `nothing steps back for what the picture does not show, on a phone and after them`() {
        var phone = Screen.on()
        phone.take(.tap(.settings(Self.vacation)), at: start)
        var closed = window()
        closed.take(.back, at: start)
        for (question, screen) in [
            (Place.Question.others, window()), (.others, window(.others)),
            (Self.vacation, phone), (Self.vacation, closed),
        ] {
            #expect(levels(question, on: screen).values.allSatisfy { $0 == 1 })
        }
    }

    @Test
    func `an answer lights everything for a while, but only while something is read`() {
        var light = SettingsLight()
        light.answer(at: start)
        #expect(light == SettingsLight())
        let screen = window(.targets)
        light.read(nil, on: screen, at: start)
        light.answer(at: Self.later)
        #expect(light.light(at: Self.later)[.hours] == 0.27)
        #expect(light.light(at: Self.later + 1.5)[.hours] > 0.99)
        #expect(light.restsFrom(at: Self.later) > Self.later + 1.6)
        #expect(light.light(at: Self.later + 5)[.hours] == 0.27)
        // Another answer meanwhile begins the time anew.
        light.answer(at: Self.later + 10)
        light.answer(at: Self.later + 11)
        #expect(light.light(at: Self.later + 12.5)[.hours] > 0.99)
        // The same question again changes nothing, and none ends it.
        let before = light
        light.read(.goal, on: screen, at: Self.later + 12)
        #expect(light == before)
        light.read(nil, on: window(), at: Self.later + 12.5)
        #expect(light.light(at: Self.later + 20) == .full)
    }

    @Test
    func `the days off of a sentence come with it, and give way to those of the next one`() {
        var light = SettingsLight()
        light.read(Self.vacation, on: window(), at: start)
        #expect(light.light(at: start).daysOff.isEmpty)
        #expect(light.light(at: Self.later).daysOff == [.vacation: 1])
        light.answer(at: Self.later)
        #expect(light.light(at: Self.later + 1).daysOff == [.vacation: 1])
        light.read(.titles(.sickness), on: window(), at: Self.later)
        let between = light.light(at: Self.later + 0.1).daysOff
        #expect(Set(between.keys) == [.vacation, .sickness])
        #expect(abs(between.values.reduce(0, +) - 1) < 1e-9)
        light.read(.calendars(.holidays), on: window(), at: Self.later + 5)
        #expect(light.light(at: Self.later + 10).daysOff == [.holiday: 1])
        light.read(.goal, on: window(), at: Self.later + 10)
        #expect(light.light(at: Self.later + 15).daysOff.isEmpty)
    }

    @Test
    func `for more contrast nothing steps back far`() {
        var light = SettingsLight()
        light.read(nil, on: window(Self.vacation), at: start)
        let seen = light.light(at: Self.later).withMoreContrast()
        #expect(abs(seen[.hours] - 0.708) < 1e-9 && abs(seen[.names] - 0.768) < 1e-9)
        #expect(seen[.daysOff] == 1 && seen.daysOff == [.vacation: 1])
        #expect(Light.full.withMoreContrast() == .full)
    }
}
