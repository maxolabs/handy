import SwiftUI
import Vision

/// Draws the 21 hand landmarks as dots connected by lines forming the hand skeleton.
struct HandSkeletonView: View {
    let pose: HandPose

    /// Skeleton connections: each pair defines a bone (line between two joints).
    private static let connections: [(VNHumanHandPoseObservation.JointName, VNHumanHandPoseObservation.JointName)] = [
        // Thumb
        (.wrist, .thumbCMC), (.thumbCMC, .thumbMP), (.thumbMP, .thumbIP), (.thumbIP, .thumbTip),
        // Index
        (.wrist, .indexMCP), (.indexMCP, .indexPIP), (.indexPIP, .indexDIP), (.indexDIP, .indexTip),
        // Middle
        (.wrist, .middleMCP), (.middleMCP, .middlePIP), (.middlePIP, .middleDIP), (.middleDIP, .middleTip),
        // Ring
        (.wrist, .ringMCP), (.ringMCP, .ringPIP), (.ringPIP, .ringDIP), (.ringDIP, .ringTip),
        // Little
        (.wrist, .littleMCP), (.littleMCP, .littlePIP), (.littlePIP, .littleDIP), (.littleDIP, .littleTip),
        // Palm
        (.indexMCP, .middleMCP), (.middleMCP, .ringMCP), (.ringMCP, .littleMCP),
    ]

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size

            // Draw bones (lines)
            ForEach(Array(Self.connections.enumerated()), id: \.offset) { _, connection in
                if let from = pose.landmarks[connection.0],
                   let to = pose.landmarks[connection.1] {
                    Path { path in
                        path.move(to: screenPoint(from, in: size))
                        path.addLine(to: screenPoint(to, in: size))
                    }
                    .stroke(.green, lineWidth: 2)
                }
            }

            // Draw joints (dots)
            ForEach(Array(pose.landmarks.keys.enumerated()), id: \.offset) { _, joint in
                if let point = pose.landmarks[joint] {
                    let screen = screenPoint(point, in: size)
                    let isTip = [
                        VNHumanHandPoseObservation.JointName.thumbTip,
                        .indexTip, .middleTip, .ringTip, .littleTip
                    ].contains(joint)

                    Circle()
                        .fill(isTip ? .yellow : .green)
                        .frame(width: isTip ? 10 : 6, height: isTip ? 10 : 6)
                        .position(screen)
                }
            }
        }
    }

    /// Convert Vision coordinates (origin bottom-left, 0-1) to view coordinates (origin top-left).
    /// No horizontal mirror needed — the AVCaptureVideoPreviewLayer already mirrors the front camera,
    /// and Vision coordinates match the raw (non-mirrored) image, so using them directly aligns
    /// with the mirrored preview.
    private func screenPoint(_ point: CGPoint, in size: CGSize) -> CGPoint {
        CGPoint(
            x: point.x * size.width,
            y: (1 - point.y) * size.height   // flip vertical (Vision is bottom-up)
        )
    }
}
