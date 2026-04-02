import Vision
import CoreMedia
import os.log

/// Runs Vision hand pose detection on camera frames.
final class HandDetector {
    private let logger = Logger(subsystem: "com.handy", category: "HandDetector")

    /// Process a sample buffer and return the best detected hand pose, if any.
    func detect(in sampleBuffer: CMSampleBuffer) -> HandPose? {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return nil }

        let request = VNDetectHumanHandPoseRequest()
        request.maximumHandCount = 1

        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .up, options: [:])

        do {
            try handler.perform([request])
        } catch {
            logger.error("Hand detection failed: \(error.localizedDescription)")
            return nil
        }

        guard let observation = request.results?.first else { return nil }

        return HandPose.from(observation: observation)
    }
}
