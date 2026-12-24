import HoursCore
import Testing

@testable import HoursScreen

/// That no two texts of the strip can meet, whatever the font.
struct LabelRoomTests {
    private static let zooms = [0.0, 0.2, 0.4, 0.6, 1, 2.2, 3.8, 5]

    @Test(arguments: zooms, [1_300.0, 1_345.4, 1_352.5])
    func `no label has a part of the room of another one`(zoom: Double, week: Double) {
        let day = Weeks.thursday(of: Int(week))
        let pose = Pose.resting(.hours(.year), on: day).with(.week, week).with(.zoom, zoom)
        let picture = StripPicture([:], today: Day(14, 10, 2_026), formats: .british)
        let scale = StripScale(pose, telling: day)
        let labels = (picture.marks(on: scale) + picture.runner(on: scale).months.map(\.name))
            .compactMap(\.label)
        #expect(!labels.isEmpty)
        for (index, one) in labels.enumerated() {
            #expect(one.room.width > 0 && !one.texts.isEmpty)
            for other in labels.dropFirst(index + 1) {
                #expect(one.room.overlap(with: other.room) < 0.001)
            }
        }
    }
}
