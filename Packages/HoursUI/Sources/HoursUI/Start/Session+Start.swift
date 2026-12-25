public import Foundation
import HoursCore
import HoursDevice
import WidgetKit

extension Session {
    /// The seconds from the start of a day to its noon.
    private static let noon = 43_200.0

    /// Creates a session whose day is that of a clock.
    private convenience init(
        source: any CalendarSource,
        settings: SettingsStore,
        meter: StripMeter?,
        time: @escaping @Sendable () -> Date,
    ) {
        let today = DayClock(timeZone: .current).day(of: time())
        let week = Period(.week, containing: today)
        let model = HoursModel(source: source, settings: settings, period: week, now: time)
        self.init(
            model: model,
            settings: settings,
            locale: .current,
            now: { .now },
            meter: meter,
        )
    }

    /// Creates the session of a start of the app.
    ///
    /// - Parameter bundle: The app, whose `Info.plist` says whether the build takes options.
    /// - Returns: The session, which reads nothing before `follow` runs.
    public static func start(_ bundle: Bundle = .main) -> Session {
        let options = StartOptions(
            ProcessInfo.processInfo.arguments,
            permit: bundle.object(forInfoDictionaryKey: "TakesStartOptions") as? String,
            today: DayClock(timeZone: .current).day(of: .now),
        )
        let meter = options.measures ? StripMeter() : nil
        guard let day = options.inventedDay else { return onDevice(meter: meter) }
        return invented(
            on: day,
            access: options.access,
            settings: options.settings,
            meter: meter,
        )
    }

    /// Creates the session with the calendars and the settings of the device.
    private static func onDevice(meter: StripMeter?) -> Session {
        let settings = SettingsStore(
            device: UserDefaults.shared,
            account: NSUbiquitousKeyValueStore.default,
        )
        let session = Session(
            source: EventKitSource.shared,
            settings: settings,
            meter: meter,
        ) { .now }
        session.renewWidgets = { WidgetCenter.shared.reloadAllTimelines() }
        return session
    }

    /// Creates a session with invented calendars in which it stays noon of a day.
    static func invented(
        on today: Day,
        access: CalendarAccess,
        settings: InventedSettings,
        meter: StripMeter?,
    ) -> Session {
        let store = SettingsStore(
            device: inventedStorage(settings, today: today),
            account: InventedStorage(),
        )
        let time = DayClock(timeZone: .current).start(of: today) + noon
        let source = InventedSource(today: today, access: access, work: settings.work)
        return Session(source: source, settings: store, meter: meter) { time }
    }

    /// Returns the storage with the invented settings.
    ///
    /// Should they not be allowed, it stays empty: those of the user must never take their place.
    private static func inventedStorage(_ settings: InventedSettings, today: Day) -> InventedStorage
    {
        do {
            return try InventedStorage(settings.document(today: today))
        } catch {
            report(error)
            return InventedStorage()
        }
    }
}
