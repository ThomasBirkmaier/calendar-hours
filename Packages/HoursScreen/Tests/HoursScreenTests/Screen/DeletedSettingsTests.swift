import HoursCore
import Testing

@testable import HoursScreen

/// What happens to the open settings when everything that they show is deleted.
struct DeletedSettingsTests {
    private static let questions = [nil, .calendars(.work), .goal] as [Place.Question?]

    private var scenario = Scenario()
    private var screen = Screen.on()

    /// Whether what the screen shows is gone after a deletion on another device.
    private var isGone: Bool {
        var settings = scenario.settings
        settings.deleteAll(at: start)
        return scenario.shown(on: screen, at: start).isGone(from: settings)
    }

    @Test(arguments: [440.0, 1_120], questions)
    mutating func `they close with their question, above the figures and beside them`(
        width: Double,
        question: Place.Question?,
    ) {
        screen.adapt(to: .window(width), at: start)
        screen.take(.tap(.hours(.month)), at: start)
        screen.take(.tap(.settings(question)), at: start)
        #expect(screen.place.hasSettings)
        screen.closeSettings(at: start)
        #expect(!screen.place.hasSettings)
        #expect(screen.place.open == .hours(.month))
    }

    @Test
    mutating func `nothing opens when they are closed`() {
        screen.take(.tap(.hours(.month)), at: start)
        let last = screen
        screen.closeSettings(at: start)
        #expect(screen == last)
    }

    @Test
    mutating func `what is shown is gone once a calendar had a role`() {
        screen.take(.tap(.settings(nil)), at: start)
        #expect(isGone)
        #expect(!scenario.shown(on: screen, at: start).isGone(from: scenario.settings))
        scenario.settings = SettingsDocument()
        scenario.assign(nil, to: Scenario.work)
        #expect(isGone)
    }

    @Test
    mutating func `the answers of a first start are not gone, and nothing else is`() throws {
        try scenario.setTarget(36)
        scenario.settings.deleteAll(at: start)
        #expect(!isGone)
        screen.take(.tap(.settings(nil)), at: start)
        #expect(scenario.shown(on: screen, at: start).isProposal && !isGone)
    }
}
