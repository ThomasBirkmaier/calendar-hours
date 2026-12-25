import Testing

@testable import HoursUI

@MainActor
@Suite("A held button", .timeLimit(.minutes(1)))
struct HeldRunTests {
    private let clock = WaitClock()
    private let run: HeldRun

    init() {
        run = HeldRun(clock: clock)
    }

    @Test
    func `a short touch counts no step and stays a tap`() async throws {
        let touch = Task { await run.run() }
        try await clock.go(on: .milliseconds(390))
        touch.cancel()
        await touch.value
        #expect(run.steps == 0 && !run.hasRun)
    }

    @Test
    func `a held one steps on until the finger leaves`() async throws {
        let touch = Task { await run.run() }
        try await clock.go(on: .milliseconds(400))
        #expect(run.steps == 1)
        for step in 2...4 {
            try await clock.go(on: .milliseconds(90))
            #expect(run.steps == step)
        }
        touch.cancel()
        await touch.value
        // The end of the touch is no tap, and the next touch begins anew.
        #expect(run.steps == 4 && run.hasRun)
        run.end()
        #expect(run.steps == 0 && run.hasRun)
        run.rest()
        #expect(!run.hasRun)
    }

    @Test
    func `a figure that changes otherwise ends the run although the finger stays`() async throws {
        let touch = Task { await run.run() }
        try await clock.go(on: .milliseconds(400))
        #expect(run.steps == 1)
        run.end()
        try await clock.go(on: .milliseconds(90))
        await touch.value
        #expect(run.steps == 0 && run.hasRun)
    }
}
