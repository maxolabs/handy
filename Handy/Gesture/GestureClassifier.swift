import CoreGraphics
import Vision

enum GestureType: String, CaseIterable {
    case openPalm = "Open Palm"
    case fist = "Fist"
    case thumbsUp = "Thumbs Up"
    case thumbsDown = "Thumbs Down"
    case swipeLeft = "Swipe Left"
    case swipeRight = "Swipe Right"
    case unknown = "Unknown"

    var isStatic: Bool {
        switch self {
        case .openPalm, .fist, .thumbsUp, .thumbsDown: true
        case .swipeLeft, .swipeRight, .unknown: false
        }
    }

    var icon: String {
        switch self {
        case .openPalm: "hand.raised.fill"
        case .fist: "hand.raised"
        case .thumbsUp: "hand.thumbsup.fill"
        case .thumbsDown: "hand.thumbsdown.fill"
        case .swipeLeft: "arrow.left"
        case .swipeRight: "arrow.right"
        case .unknown: "questionmark.circle"
        }
    }

    var actionDescription: String {
        switch self {
        case .openPalm: "Pause"
        case .fist: "Play"
        case .thumbsUp: "Volume Up"
        case .thumbsDown: "Volume Down"
        case .swipeRight: "Next Track"
        case .swipeLeft: "Previous Track"
        case .unknown: "—"
        }
    }
}

struct ClassificationResult {
    let gesture: GestureType
    let confidence: Float
}

/// Classifies hand poses into gestures based on finger extension analysis.
///
/// A finger is considered extended when its tip is significantly farther from the wrist
/// than its MCP joint (knuckle). For a fist, all fingers are curled so tips are close to
/// or behind the MCP joints.
final class GestureClassifier {
    private let extensionThreshold: CGFloat = 0.08

    func classify(_ pose: HandPose) -> ClassificationResult {
        // Check thumbs up/down first — they're more specific (1 finger extended in a particular orientation)
        if let thumbResult = classifyThumb(pose) {
            return thumbResult
        }

        let extended = countExtendedFingers(pose)

        if extended >= 4 {
            return ClassificationResult(gesture: .openPalm, confidence: min(1.0, Float(extended) / 5.0))
        } else if extended <= 1 {
            return ClassificationResult(gesture: .fist, confidence: min(1.0, Float(5 - extended) / 5.0))
        } else {
            return ClassificationResult(gesture: .unknown, confidence: 0.3)
        }
    }

    /// Detect thumbs up / thumbs down: thumb extended, all other fingers curled.
    /// Thumb direction determined by comparing thumb tip Y to thumb CMC Y.
    private func classifyThumb(_ pose: HandPose) -> ClassificationResult? {
        guard let thumbTip = pose.thumbTip,
              let thumbCMC = pose.thumbCMC,
              let wrist = pose.wrist else { return nil }

        // All four fingers must be curled
        let fingers: [(tip: CGPoint?, mcp: CGPoint?)] = [
            (pose.indexTip, pose.indexMCP),
            (pose.middleTip, pose.middleMCP),
            (pose.ringTip, pose.ringMCP),
            (pose.littleTip, pose.littleMCP),
        ]

        var curledCount = 0
        for finger in fingers {
            guard let tip = finger.tip, let mcp = finger.mcp else { continue }
            let tipDist = distance(tip, wrist)
            let mcpDist = distance(mcp, wrist)
            if tipDist <= mcpDist + extensionThreshold {
                curledCount += 1
            }
        }

        guard curledCount >= 3 else { return nil }

        // Thumb must be clearly extended
        let thumbExtension = distance(thumbTip, thumbCMC)
        guard thumbExtension > 0.1 else { return nil }

        // Vision coordinates: Y increases upward
        let verticalDelta = thumbTip.y - thumbCMC.y
        let horizontalDelta = abs(thumbTip.x - thumbCMC.x)

        // Thumb must be mostly vertical (not horizontal/sideways)
        guard abs(verticalDelta) > horizontalDelta * 0.6 else { return nil }

        let confidence: Float = min(1.0, Float(thumbExtension) * 5.0)

        if verticalDelta > 0.03 {
            return ClassificationResult(gesture: .thumbsUp, confidence: confidence)
        } else if verticalDelta < -0.03 {
            return ClassificationResult(gesture: .thumbsDown, confidence: confidence)
        }

        return nil
    }

    /// Count how many fingers are extended by comparing tip-to-wrist vs MCP-to-wrist distances.
    private func countExtendedFingers(_ pose: HandPose) -> Int {
        guard let wrist = pose.wrist else { return 0 }

        let fingers: [(tip: CGPoint?, mcp: CGPoint?)] = [
            (pose.indexTip, pose.indexMCP),
            (pose.middleTip, pose.middleMCP),
            (pose.ringTip, pose.ringMCP),
            (pose.littleTip, pose.littleMCP),
        ]

        var count = 0
        for finger in fingers {
            guard let tip = finger.tip, let mcp = finger.mcp else { continue }
            let tipDist = distance(tip, wrist)
            let mcpDist = distance(mcp, wrist)
            if tipDist > mcpDist + extensionThreshold {
                count += 1
            }
        }

        // Thumb: compare tip-to-index MCP distance (thumb extends laterally, not vertically)
        if let thumbTip = pose.thumbTip, let indexMCP = pose.indexMCP, let thumbCMC = pose.thumbCMC {
            let tipDist = distance(thumbTip, thumbCMC)
            let threshold = distance(indexMCP, thumbCMC) * 0.8
            if tipDist > threshold {
                count += 1
            }
        }

        return count
    }

    private func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat {
        hypot(a.x - b.x, a.y - b.y)
    }
}
