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
        let form = FramePicture(scale: StripScale(.resting(.hours(.month)))).frame.form
        #expect(form == .frame(Mark.Frame(box: box ?? .zero, radius: 12, width: 0.333)))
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
        // Its foot leaves the names of the months, and halfway its line has begun to go.
        #expect(frames.last?.box?.bottom == 598)
        #expect(abs(frame(pose.with(.zoom, 0.5)).opacity - 0.9) < 1e-6)
    }

    @Test
    func `straight on the way to a year its frame opens around the week and never closes`() {
        let pose = Pose.resting(.hours(.year)).with(.passing, 1)
        let frames = (0...500).map { frame(pose.with(.zoom, Double($0) / 100)) }
        let widths = frames.compactMap(\.box?.width)
        #expect(widths.count == 501 && frames.first?.opacity == 0 && frames.last?.opacity == 1)
        for (one, next) in zip(frames, frames.dropFirst()) {
            #expect(one.opacity <= next.opacity && next.opacity - one.opacity < 0.03)
        }
        // It is that of the year from the first moment on, and at the end just as without a way.
        let middle = frame(pose.with(.zoom, 1)).box ?? .zero
        let scale = StripScale(pose.with(.zoom, 1))
        let year = scale.place(of: pose.lastWeek) - scale.place(of: pose.firstWeek)
        #expect(abs(middle.width - 0.2 * year - scale.width - 2 * 2.667) < 1e-6)
        #expect(frames.last?.box == frame(pose.with(.passing, 0)).box)
    }

    @Test
    func `a frame that has gone from a year to a month comes to rest without a leap`() {
        let month = Pose.resting(.hours(.month))
        // A way ends when it is as near as this to its goal.
        let ends = [0.0005, 0].map { frame(month.with(.passing, $0)).box ?? .zero }
        #expect(ends[1].width < 200)
        #expect(abs(ends[0].left - ends[1].left) < 0.05)
        #expect(abs(ends[0].right - ends[1].right) < 0.05)
        let middle = frame(month.with(.passing, 0.5)).box ?? .zero
        #expect(middle.width > 500)
    }

    @Test(arguments: [Place.Open.hours(.month), .attendance(.month)])
    func `frame and fading edges go evenly over every length of time`(open: Place.Open) {
        let pose = Pose.resting(open)
        let pictures = (0...1_000)
            .map { FramePicture(scale: StripScale(pose.with(.zoom, Double($0) / 200))) }
        for (one, next) in zip(pictures, pictures.dropFirst()) {
            let (frame, following) = (one.frame, next.frame)
            for edge in [\Box.left, \.right, \.bottom] {
                let way =
                    (following.frame?[keyPath: edge] ?? 0) - (frame.frame?[keyPath: edge] ?? 0)
                #expect(abs(way) < 2.5)
            }
            #expect(abs(following.opacity - frame.opacity) < 0.02)
            // A fade that is no longer there has the width 0. The left one goes with the letters of
            // the weekdays, which the first week of a year takes along.
            let widths = [one, next].map { $0.fades.map { $0.fade?.width ?? 0 } }
            for index in 0..<2 {
                let (width, other) = (widths[0].dropFirst(index), widths[1].dropFirst(index))
                #expect(abs((width.first ?? 0) - (other.first ?? 0)) < 0.7)
            }
        }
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

    @Test(
        arguments: [375.0, 402, 440, 1_280],
        [Place.Open.attendance(.week), .attendance(.month)],
    )
    func `nothing of the strip runs over the letters of the weekdays on the way to a year`(
        width: Double,
        open: Place.Open,
    ) throws {
        let start = Pose.resting(open).with(.passing, open == .attendance(.week) ? 1 : 0)
        let zooms = stride(from: start.zoom, through: 5, by: 0.05)
        for zoom in zooms {
            let scale = StripScale(start.with(.zoom, zoom), width: width)
            let letter = try #require(WeekdayLabels(scale: scale).marks.first?.label?.room)
            // The widest letter takes 11 points.
            let ends = try #require(FramePicture(scale: scale).fades.first?.ends)
            #expect(ends[0] > letter.middle + 5.5)
        }
        // The year itself is seen as a whole.
        let scale = StripScale(.resting(.attendance(.year)), width: width)
        let first = scale.middle(of: Int(scale.pose.firstWeek)) - scale.width / 2
        #expect((FramePicture(scale: scale).fades.first?.ends[1] ?? 0) <= first + 1e-9)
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
        #expect(days == [[0, 31, 18.6, 31], [414, 440, 440, 414]])
        // A year ends before it comes to the edges.
        #expect(fades(.resting(.hours(.year))).isEmpty)
    }
}
