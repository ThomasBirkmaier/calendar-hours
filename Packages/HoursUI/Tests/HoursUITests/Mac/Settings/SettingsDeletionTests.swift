import HoursCore
import HoursDevice
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The deletion of all settings on a Mac", .timeLimit(.minutes(1)))
struct SettingsDeletionTests {
    private let test: TestSession

    private var session: Session { test.session }
    /// Whether the window with the figures asks, and whether that of the settings does.
    private var asking: [Bool] {
        [false, true]
            .map { isBeside in
                DeletionAlert(session: session, isBeside: isBeside).isAsked.wrappedValue
            }
    }

    init() async throws {
        test = try TestSession()
        await test.follow()
        WideWindow.sheet.open(test)
        session.take(.tap(.settings(nil)))
    }

    @Test
    func `only the window of the settings asks, and an answer ends it for both`() throws {
        #expect(asking == [false, false])
        try test.press(try #require(try test.figures().settingsBeside?.links.last))
        #expect(asking == [false, true])
        DeletionAlert(session: session, isBeside: true).isAsked.wrappedValue = false
        #expect(asking == [false, false] && session.screen.place.beside != nil)
    }

    @Test
    func `after the deletion the settings are closed, and no other window asks again`() throws {
        try test.press(try #require(try test.figures().settingsBeside?.links.last))
        session.deleteSettings()
        #expect(session.screen.place.beside == nil && asking == [false, false])
        #expect(session.desk.store.document.isEmpty)
    }

    @Test
    func `without access the window with the figures asks`() throws {
        let denied = try TestSession(access: .denied)
        try denied.press(try #require(denied.session.missingAccess?.links.last))
        let alert = DeletionAlert(session: denied.session, isBeside: false)
        #expect(alert.isAsked.wrappedValue)
    }
}
