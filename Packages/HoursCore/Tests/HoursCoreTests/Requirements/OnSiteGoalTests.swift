import Foundation
import HoursCore
import Testing

@Suite("Set an on-site goal")
struct OnSiteGoalTests {
    private var settings = SettingsDocument()

    init() throws {
        let goal = OnSiteGoal(percent: 60)
        settings.setOnSiteGoal(try #require(goal), at: .now)
        settings.select(EventTitle("Office commute"), in: .commute, isSelected: true, at: .now)
    }

    @Test
    func `[SR-04466dd7c5a1/AK-vf8w] [SR-04466dd7c5a1/AK-sbgb] a goal is kept`() throws {
        #expect(settings.daysOnSite?.goal?.percent == 60)
        #expect(try SettingsDocument(stored: settings.stored()).daysOnSite?.goal?.percent == 60)
    }

    @Test
    mutating func `[SR-04466dd7c5a1/AK-p1nj] a goal can be removed`() {
        settings.removeOnSiteGoal(at: .now)
        #expect(settings.onSiteGoal == nil)
        #expect(settings.daysOnSite == DaysOnSite(goal: nil))
    }

    @Test(arguments: [1, 100])
    func `[SR-04466dd7c5a1/AK-ccwp] the limits are allowed`(percent: Int) {
        #expect(OnSiteGoal(percent: percent)?.percent == percent)
    }

    @Test(arguments: [0, 101])
    mutating func `[SR-04466dd7c5a1/AK-v412] a goal beyond the limits changes nothing`(
        percent: Int
    ) {
        if let goal = OnSiteGoal(percent: percent) {
            settings.setOnSiteGoal(goal, at: .now)
        }
        #expect(settings.onSiteGoal?.percent == 60)
    }

    @Test
    mutating func `[SR-1f4741d87a6b/AK-gz4p] a goal and a target from two devices both apply`()
        throws
    {
        var other = SettingsDocument()
        try other.setTarget(.hours(32), from: .april2027, at: .now)
        let merged = settings.merged(with: other)
        #expect(merged.onSiteGoal?.percent == 60)
        #expect(merged.weeklyTargets.byStartMonth == [.april2027: .hours(32)])
    }
}
