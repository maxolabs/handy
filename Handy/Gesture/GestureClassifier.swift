import CoreGraphics
import Vision

enum GestureType: String {
    case openPalm = "Open Palm"
    case fist = "Fist"
    case unknown = "Unknown"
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
        let extended = countExtendedFingers(pose)

        if extended >= 4 {
            return ClassificationResult(gesture: .openPalm, confidence: min(1.0, Float(extended) / 5.0))
        } else if extended <= 1 {
            return ClassificationResult(gesture: .fist, confidence: min(1.0, Float(5 - extended) / 5.0))
        } else {
            return ClassificationResult(gesture: .unknown, confidence: 0.3)
        }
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
