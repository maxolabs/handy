import Vision
import CoreGraphics

/// The 21 hand landmarks detected by Vision, with confidence.
struct HandPose {
    /// All recognized landmark points keyed by joint name.
    let landmarks: [VNHumanHandPoseObservation.JointName: CGPoint]
    /// Overall detection confidence (0-1).
    let confidence: Float

    // MARK: - Finger tip accessors

    var thumbTip: CGPoint? { landmarks[.thumbTip] }
    var indexTip: CGPoint? { landmarks[.indexTip] }
    var middleTip: CGPoint? { landmarks[.middleTip] }
    var ringTip: CGPoint? { landmarks[.ringTip] }
    var littleTip: CGPoint? { landmarks[.littleTip] }
    var wrist: CGPoint? { landmarks[.wrist] }

    // MARK: - Finger MCP (knuckle) accessors

    var thumbCMC: CGPoint? { landmarks[.thumbCMC] }
    var indexMCP: CGPoint? { landmarks[.indexMCP] }
    var middleMCP: CGPoint? { landmarks[.middleMCP] }
    var ringMCP: CGPoint? { landmarks[.ringMCP] }
    var littleMCP: CGPoint? { landmarks[.littleMCP] }

    // MARK: - Finger PIP (middle joint) accessors

    var thumbMP: CGPoint? { landmarks[.thumbMP] }
    var indexPIP: CGPoint? { landmarks[.indexPIP] }
    var middlePIP: CGPoint? { landmarks[.middlePIP] }
    var ringPIP: CGPoint? { landmarks[.ringPIP] }
    var littlePIP: CGPoint? { landmarks[.littlePIP] }

    // MARK: - Finger DIP accessors

    var thumbIP: CGPoint? { landmarks[.thumbIP] }
    var indexDIP: CGPoint? { landmarks[.indexDIP] }
    var middleDIP: CGPoint? { landmarks[.middleDIP] }
    var ringDIP: CGPoint? { landmarks[.ringDIP] }
    var littleDIP: CGPoint? { landmarks[.littleDIP] }

    // MARK: - Factory

    static func from(observation: VNHumanHandPoseObservation) -> HandPose? {
        guard let allPoints = try? observation.recognizedPoints(.all) else { return nil }

        var landmarks: [VNHumanHandPoseObservation.JointName: CGPoint] = [:]
        for (joint, point) in allPoints where point.confidence > 0.3 {
            // Vision coordinates: origin bottom-left, normalized 0-1
            landmarks[joint] = point.location
        }

        guard landmarks.count >= 15 else { return nil } // need most landmarks for reliable classification

        return HandPose(landmarks: landmarks, confidence: observation.confidence)
    }
}
