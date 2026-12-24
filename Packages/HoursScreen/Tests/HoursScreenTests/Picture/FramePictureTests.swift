import HoursCore
import Testing

@testable import HoursScreen

struct FramePictureTests {
    private func frame(_ pose: Pose, width: Double = 440) -> (box: Box?, opacity: Double) {
        let mark = FramePicture(scale: StripScale(pose, width: width)).frame
        return (mark.frame, mark.opacity)
    }

    @Test
    func `a month is framed with all weeks that touch it and the names below them`() {
        let (box, opacity) = frame(.resting(.hours(.month)))
        // The third of five weeks lies in the middle.
        #expect(box?.left == 220 - 2.5 * 38 - 2.667 && box?.right == 220 + 2.5 * 38 + 2.667)
        #expect(box?.top == 350 && box?.bottom == 614 && opacity == 1)
    }

    @Test
    func `a year is framed close to the edges of the screen`() {
        let boxes = [440.0, 390].map { frame(.resting(.hours(.year)), width: $0).box }
        #expect(boxes.map { ($0?.left ?? 0).rounded() } == [14, 8])
        #expect(boxes.map { ($0?.right ?? 0).rounded() } == [426, 388])
    }

    @Test
    func `a single week has no frame, and that of a month closes around it on the way`() {
        #expect(frame(.resting()).opacity == 0)
        let pose = Pose.resting(.hours(.month))
        let frames = (0...50).map { frame(pose.with(.zoom, 1 - Double($0) / 50)) }
        #expect(zip(frames, frames.dropFirst()).allSatisfy { $0.opacity >= $1.opacity })
        let widths = frames.compactMap(\.box?.width)
        #expect(widths.last.map { abs($0 - 56 - 2 * 2.667) < 1e-6 } == true)
        #expect(zip(widths, widths.dropFirst()).allSatisfy { abs($0 - $1) < 12 })
    }

    @Test
    func `the frame goes evenly from one month to the next`() {
        let pose = Pose.resting(.hours(.month))
        let boxes = [0, 0.5, 1].map { frame(pose.with(.month, pose.month + $0)).box }
        let scale = StripScale(pose)
        // November 2026 begins on a Sunday, so its first week is the last one of October.
        let november = Weeks.touching(Period(.month, containing: Day(1, 11, 2_026)))
        #expect(boxes[2]?.left == scale.middle(of: november.lowerBound) - 19 - 2.667)
        #expect(boxes[2]?.right == scale.middle(of: november.upperBound) + 19 + 2.667)
        for edge in [\Box.left, \.right] {
            let places = boxes.compactMap { $0?[keyPath: edge] }
            #expect(abs(places[1] - (places[0] + places[2]) / 2) < 1e-6)
        }
    }

    @Test
    func `the strip fades at both edges, more so behind the letters of the weekdays`() {
        func fades(_ pose: Pose) -> [[Double]] {
            let marks = FramePicture(scale: StripScale(pose)).fades
            #expect(marks.allSatisfy { $0.tone == .open && $0.opacity == 1 })
            #expect(marks.allSatisfy { $0.fade?.top == 351 && $0.fade?.bottom == 569.5 })
            return marks.map { [$0.fade?.left, $0.fade?.right].compactMap(\.self) + $0.ends }
        }
        #expect(fades(.resting()) == [[0, 26, 0, 26], [414, 440, 440, 414]])
        let days = fades(.resting(.attendance(.week)))
        #expect(days == [[0, 31, 31 * 0.6, 31], [414, 440, 440, 414]])
        // A year ends before it comes to the edges.
        #expect(fades(.resting(.hours(.year))).isEmpty)
    }
}
