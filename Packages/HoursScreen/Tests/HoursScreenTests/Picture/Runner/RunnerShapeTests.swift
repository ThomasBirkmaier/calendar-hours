import HoursCore
import Testing

@testable import HoursScreen

struct RunnerShapeTests {
    private func shape(_ pose: Pose, width: Double = 440) -> RunnerShape {
        RunnerShape(on: StripScale(pose, width: width))
    }

    @Test(arguments: [
        (Place.Open?.none, 440.0, [64, 26, 16]), (.hours(.month), 440, [41, 26, 8]),
        (.hours(.year), 440, [26, 5, 8]), (.attendance(.week), 440, [64, 26, 16]),
        (.attendance(.month), 440, [41, 5, 8]), (.attendance(.year), 440, [26, 5, 8]),
        (nil, 390, [56, 26, 16]), (.hours(.month), 390, [37, 26, 8]),
        (.hours(.year), 390, [24, 5, 8]),
    ])
    func `the glass covers the week that is read and the figure below it`(
        open: Place.Open?,
        width: Double,
        expected: [Double],
    ) {
        let shape = shape(.resting(open), width: width)
        #expect(shape.box == shape.rest && shape.box.top == 354.5)
        #expect([shape.box.width.rounded(), shape.box.bottom - 570, shape.radius] == expected)
    }

    @Test
    func `the glass stays on the screen with the cursor in its middle`() {
        for width in [375.0, 390, 402, 440, 1_024] {
            for week in stride(from: 0.0, through: 52, by: 0.5) {
                let pose = Pose(week: week, zoom: 5, lastWeek: 52)
                let (shape, scale) = (shape(pose, width: width), StripScale(pose, width: width))
                #expect(shape.box.left >= 2 - 1e-6 && shape.box.right <= width - 2 + 1e-6)
                #expect(abs(shape.box.middle - scale.cursor) < 1e-6)
                #expect(shape.box.width >= 2 * scale.width && shape.radius <= shape.box.width / 2)
            }
        }
        // It ends on the frame of the year.
        let last = Pose(week: 52, zoom: 5, lastWeek: 52)
        let frame = FramePicture(scale: StripScale(last, width: 390)).frame.frame
        #expect(abs((frame?.right ?? 0) - shape(last, width: 390).box.right) < 1e-6)
    }

    @Test(arguments: [0.0, 1], [0.0, 0.5, 1, 1.13])
    func `the glass stays on the screen under a finger as well, also while it swings`(
        share: Double,
        grasp: Double,
    ) {
        for width in [320.0, 375, 390, 393, 402, 420, 440, 1_024] {
            for week in stride(from: 0.0, through: 52, by: 0.5) {
                let pose = Pose(week: week, zoom: 5, share: share, lastWeek: 52)
                let held = pose.with(.grasp, grasp)
                let (shape, scale) = (shape(held, width: width), StripScale(held, width: width))
                #expect(shape.box.left >= 0 && shape.box.right <= width)
                // It keeps clear of the edge, unless its own week alone reaches there.
                let isLeast = shape.rest.width <= 2 * scale.width + 1e-6
                #expect(isLeast || shape.box.right <= width - 2 + 1e-6)
                #expect(abs(shape.box.middle - scale.cursor) < 1e-6)
                // That of the system grows by itself, from its own box to the one that is seen.
                let growth = grasp * (0.4 + 0.022 * shape.rest.width)
                #expect(abs(shape.rest.left - shape.box.left - growth) < 1e-6)
                #expect(shape.rest.width >= 2 * scale.width - 1e-6)
                #expect(shape.box.width >= self.shape(pose, width: width).box.width - 1e-6)
            }
        }
    }

    @Test
    func `the view gets the rims and the corners of the glass`() {
        let scale = StripScale(.resting(.hours(.month)), width: 440)
        let runner = Scenario().picture.runner(on: scale)
        #expect(runner.rim == 7 && runner.radius == 8)
    }

    @Test
    func `the rims never take more than the whole glass`() {
        for width in stride(from: 0.0, through: 400, by: 10) {
            for zoom in [0, 1, 3.8, 5] {
                let pose = Pose(week: 52, zoom: zoom, lastWeek: 52).with(.grasp, 1.13)
                let shape = shape(pose, width: width)
                #expect(shape.rim > 0 && 2 * shape.rim <= shape.box.width)
            }
        }
    }

    // How much wider it gets on each side was measured in pictures of a phone 440 wide.
    @Test
    func `a finger lets the glass grow as that of the system does`() {
        for (open, side) in [(nil, 1.83), (Place.Open.hours(.month), 1.33), (.hours(.year), 1)] {
            let pose = Pose.resting(open)
            let shapes = [0, 0.5, 1].map { shape(pose.with(.grasp, $0), width: 440) }
            #expect(shapes.allSatisfy { $0.rest == shapes[0].box })
            let sides = shapes.map { shapes[0].box.left - $0.box.left }
            #expect(sides[0] == 0 && abs(sides[1] - side / 2) < 0.05)
            #expect(abs(sides[2] - side) < 0.1)
            #expect(shapes.map { shapes[0].box.top - $0.box.top } == [0, 3.5, 7])
            #expect(shapes.map { $0.box.bottom - shapes[0].box.bottom } == [0, 3.5, 7])
            #expect(shapes.allSatisfy { abs($0.box.middle - shapes[0].box.middle) < 1e-6 })
        }
    }

    @Test
    func `the rims are widest around a single week and under a finger`() {
        for (open, rim) in [(nil, 9.5), (Place.Open.hours(.month), 7), (.hours(.year), 5)] {
            let pose = Pose.resting(open)
            #expect(shape(pose).rim == rim)
            #expect(abs(shape(pose.with(.grasp, 1)).rim - rim - 1.8) < 1e-6)
        }
    }

    @Test(arguments: [0.0, 1])
    func `the glass never jumps on the way from a week to a year`(share: Double) {
        let boxes = (0...500)
            .map { step in
                let pose = Pose.resting().with(.zoom, Double(step) / 100).with(.share, share)
                return shape(pose).box
            }
        for (one, next) in zip(boxes, boxes.dropFirst()) {
            #expect(abs(one.left - next.left) < 2 && abs(one.width - next.width) < 1)
            #expect(abs(one.bottom - next.bottom) < 0.5)
        }
    }

    /// Dates such as "28 May" take up to 46.5 points beside the week that is read.
    @Test(arguments: [375.0, 390, 402, 420, 440, 1_024])
    func `around a single week the glass stays clear of the longest dates beside it`(
        width: Double
    ) {
        let scale = StripScale(.resting(), width: width)
        let date = scale.cursor - scale.width + 46.5 / 2
        #expect(date < RunnerShape(on: scale).box.left)
    }

    @Test
    func `a text says how much of its room lies in the glass`() {
        let shape = shape(.resting())
        let shares = [0.0, 10, 15, 20, 100]
            .map { way in
                let left = shape.box.left - 20 + way
                return shape.share(of: Box(left: left, top: 580, width: 20, height: 16))
            }
        #expect(shares == [0, 0.5, 0.75, 1, 0])
    }

    @Test
    func `the sheet below the glass has its form`() {
        let shape = shape(Pose.resting().with(.grasp, 1))
        #expect(shape.sheet.block == shape.box && shape.sheet.tone == .pane)
        #expect(shape.sheet.corners == Corners(upper: 16, lower: 16))
        #expect(shape.sheet.outline == nil && shape.sheet.opacity == 1)
    }
}
