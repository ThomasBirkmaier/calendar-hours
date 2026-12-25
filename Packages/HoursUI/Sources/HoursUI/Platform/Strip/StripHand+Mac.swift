#if os(macOS)
    import Foundation
    import HoursCore
    import HoursScreen
    import SwiftUI

    /// Moves the strip on a Mac, as a scroll view does it on an iPhone.
    ///
    /// It reports the same phases and the same offsets, so a hand means the same on both.
    @MainActor
    final class StripHand {
        private let session: Session
        private let scroll: StripScroll
        private let timer: any FrameTimer
        private let clock: any Clock<Duration>
        private var phase = ScrollPhase.idle
        private var speed = HandSpeed()
        private var wait: Task<Void, Never>?

        /// Creates the hand of a strip.
        ///
        /// - Parameters:
        ///   - session: Knows which week is under the cursor.
        ///   - scroll: Tells the session what the hand does.
        ///   - timer: Calls for the pictures while the strip glides.
        ///   - clock: Measures how long a trackpad is silent.
        init(
            _ session: Session,
            moving scroll: StripScroll,
            timer: any FrameTimer,
            clock: any Clock<Duration>,
        ) {
            self.session = session
            self.scroll = scroll
            self.timer = timer
            self.clock = clock
        }

        /// Follows a pressed pointer, which holds the strip as a finger does.
        func follow(_ drag: PointerDrag) {
            switch drag.stage {
            case .begins:
                scroll.follow(.lands(delay: 0, spot: drag.spot))
                takeHold()
                speed = HandSpeed()
                pull(drag)
            case .goesOn: pull(drag)
            case .ends:
                pull(drag)
                scroll.follow(.leaves(tap: nil))
                letGo(speed.push(at: drag.time))
            case .isLost:
                scroll.follow(.leaves(tap: nil))
                letGo(0)
            }
        }

        /// Follows a wheel or two fingers on a trackpad.
        func follow(_ swipe: Swipe) {
            switch swipe {
            case .begins: takeHold()
            case .moves(let way):
                move(by: way)
                waitForSilence()
            case .runsOn(let way):
                // In a year the cursor follows the fingers, and nothing runs on.
                if session.screen.place.unit != .year { move(by: way) }
                waitForSilence()
            case .turns(let weeks): session.go(weeks: weeks)
            }
        }

        private func pull(_ drag: PointerDrag) {
            move(by: drag.way)
            let week = session.screen.pose(at: session.now()).week
            speed.note(scroll.offset, week: week, at: drag.time)
        }

        /// Moves the content by a number of points to the right.
        private func move(by way: Double) {
            scroll.move(to: scroll.offset - way)
        }

        private func takeHold() {
            wait?.cancel()
            timer.stop()
            enter(.interacting)
        }

        /// Lets the strip glide to a whole week.
        ///
        /// - Parameter push: How many points in a second the hand has moved the offset at its end.
        private func letGo(_ push: Double) {
            let start = scroll.offset
            let goal = session.landing.landing(near: start + push * Glide.reach)
            let glide = Glide(from: start, to: goal, push: push)
            enter(.decelerating)
            timer.start { [weak self] seconds in
                guard let self else { return }
                if let offset = glide.offset(after: seconds) {
                    scroll.move(to: offset)
                } else {
                    scroll.move(to: goal)
                    timer.stop()
                    enter(.idle)
                }
            }
        }

        private func enter(_ next: ScrollPhase) {
            let last = phase
            phase = next
            scroll.change(from: last, to: next)
        }

        /// Lets go of the strip once the trackpad has been silent for a moment.
        ///
        /// It does not tell whether momentum comes after the fingers.
        private func waitForSilence() {
            wait?.cancel()
            wait = Task {
                guard (try? await clock.sleep(for: .seconds(SwipeReader.silence))) != nil
                else { return }
                letGo(0)
            }
        }

        deinit {
            wait?.cancel()
        }
    }
#endif
