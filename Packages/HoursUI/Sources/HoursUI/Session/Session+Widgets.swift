import HoursCore
import HoursDevice
import Observation

extension Session {
    /// Everything that the widgets depend on besides the time.
    private struct WidgetBasis: Equatable {
        let changes: Int
        let settings: SettingsDocument
    }

    /// How long the widgets stay as they are after they have been renewed.
    ///
    /// Somebody who holds a plus button changes a target many times in a second.
    private static let pause = Duration.seconds(1)

    /// Renews the widgets now and after each change of a calendar or a setting.
    ///
    /// They look at the calendars themselves, so they need not wait for the figures of the app. A
    /// proposal that nobody has confirmed is no setting yet.
    func followWidgets(on clock: some Clock<Duration>) async {
        let bases = Observations {
            WidgetBasis(changes: self.model.changes, settings: self.desk.store.document)
        }
        for await _ in bases {
            renewWidgets?()
            guard (try? await clock.sleep(for: Self.pause)) != nil else { return }
        }
    }
}
