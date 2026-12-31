import EventKit
import HoursCore
import Synchronization
import Testing

@testable import HoursDevice

@Suite("Ask for the calendar access")
struct AccessQuestionTests {
    private enum Failure: Error { case interrupted }

    @Test(arguments: [EKAuthorizationStatus.notDetermined, .writeOnly])
    func `[SR-8a9bc32dd819/AK-nmfz] the system asks, and a yes counts`(
        before: EKAuthorizationStatus
    ) async throws {
        let status = Mutex(before)
        let question = AccessQuestion { status.withLock(\.self) }
        #expect(question.access == .undecided)
        try await question.ask {
            status.withLock { $0 = .fullAccess }
            return true
        }
        #expect(question.access == .granted)
    }

    @Test
    func `write-only access is denied after a no, and nobody is asked again`() async throws {
        let question = AccessQuestion { .writeOnly }
        var asked = 0
        for _ in 1...2 {
            try await question.ask {
                asked += 1
                return false
            }
            #expect(question.access == .denied)
        }
        #expect(asked == 1)
    }

    @Test
    func `a question that fails leaves the access undecided`() async {
        let question = AccessQuestion { .writeOnly }
        await #expect(throws: Failure.self) {
            try await question.ask { throw Failure.interrupted }
        }
        #expect(question.access == .undecided)
    }

    @Test(arguments: [EKAuthorizationStatus.fullAccess, .denied, .restricted])
    func `[SR-8a9bc32dd819/AK-myt4] a decided access asks nothing`(status: EKAuthorizationStatus)
        async throws
    {
        var asked = 0
        try await AccessQuestion { status }
            .ask {
                asked += 1
                return true
            }
        #expect(asked == 0)
    }
}
