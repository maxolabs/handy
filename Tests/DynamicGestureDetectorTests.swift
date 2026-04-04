import XCTest
@testable import Handy

final class GestureTrajectoryTests: XCTestCase {
    func testBufferAndAgeOut() {
        let trajectory = GestureTrajectory(capacity: 10, maxAge: 0.3)

        trajectory.append(CGPoint(x: 0.1, y: 0.5))
        XCTAssertEqual(trajectory.count, 1)

        trajectory.append(CGPoint(x: 0.2, y: 0.5))
        XCTAssertEqual(trajectory.count, 2)

        // Wait for entries to age out
        Thread.sleep(forTimeInterval: 0.4)
        trajectory.append(CGPoint(x: 0.5, y: 0.5))

        // Old entries should be evicted
        XCTAssertEqual(trajectory.count, 1)
    }

    func testCapacityLimit() {
        let trajectory = GestureTrajectory(capacity: 3, maxAge: 5.0)

        trajectory.append(CGPoint(x: 0.1, y: 0.5))
        trajectory.append(CGPoint(x: 0.2, y: 0.5))
        trajectory.append(CGPoint(x: 0.3, y: 0.5))
        trajectory.append(CGPoint(x: 0.4, y: 0.5))

        XCTAssertEqual(trajectory.count, 3)
    }

    func testHorizontalDisplacement() {
        let trajectory = GestureTrajectory(capacity: 10, maxAge: 5.0)

        trajectory.append(CGPoint(x: 0.2, y: 0.5))
        trajectory.append(CGPoint(x: 0.5, y: 0.5))
        trajectory.append(CGPoint(x: 0.8, y: 0.5))

        XCTAssertEqual(trajectory.horizontalDisplacement, 0.6, accuracy: 0.01)
    }

    func testClear() {
        let trajectory = GestureTrajectory()

        trajectory.append(CGPoint(x: 0.5, y: 0.5))
        trajectory.append(CGPoint(x: 0.6, y: 0.5))
        trajectory.clear()

        XCTAssertTrue(trajectory.isEmpty)
        XCTAssertEqual(trajectory.count, 0)
    }
}

final class DynamicGestureDetectorTests: XCTestCase {
    func testSwipeRightDetected() {
        let detector = DynamicGestureDetector()
        let trajectory = GestureTrajectory(capacity: 30, maxAge: 2.0)

        // Simulate a rightward swipe over ~0.2 seconds
        for i in 0..<10 {
            trajectory.append(CGPoint(x: 0.2 + Double(i) * 0.05, y: 0.5))
            Thread.sleep(forTimeInterval: 0.02)
        }

        let event = detector.detect(trajectory: trajectory)
        XCTAssertNotNil(event)
        XCTAssertEqual(event?.gesture, .swipeRight)
    }

    func testSwipeLeftDetected() {
        let detector = DynamicGestureDetector()
        let trajectory = GestureTrajectory(capacity: 30, maxAge: 2.0)

        // Simulate a leftward swipe
        for i in 0..<10 {
            trajectory.append(CGPoint(x: 0.8 - Double(i) * 0.05, y: 0.5))
            Thread.sleep(forTimeInterval: 0.02)
        }

        let event = detector.detect(trajectory: trajectory)
        XCTAssertNotNil(event)
        XCTAssertEqual(event?.gesture, .swipeLeft)
    }

    func testNoSwipeOnSmallMovement() {
        let detector = DynamicGestureDetector()
        let trajectory = GestureTrajectory(capacity: 30, maxAge: 2.0)

        // Small movement — should not trigger
        for i in 0..<5 {
            trajectory.append(CGPoint(x: 0.5 + Double(i) * 0.01, y: 0.5))
            Thread.sleep(forTimeInterval: 0.02)
        }

        let event = detector.detect(trajectory: trajectory)
        XCTAssertNil(event)
    }

    func testNoSwipeOnDiagonalMovement() {
        let detector = DynamicGestureDetector()
        let trajectory = GestureTrajectory(capacity: 30, maxAge: 2.0)

        // Diagonal movement — horizontal not dominant enough
        for i in 0..<10 {
            trajectory.append(CGPoint(x: 0.2 + Double(i) * 0.04, y: 0.2 + Double(i) * 0.04))
            Thread.sleep(forTimeInterval: 0.02)
        }

        let event = detector.detect(trajectory: trajectory)
        XCTAssertNil(event)
    }
}
