import SwiftUI
import AVFoundation

/// SwiftUI view showing the live camera feed with hand skeleton overlay and detection info.
struct CameraPreviewView: View {
    @ObservedObject var pipeline: GesturePipeline

    var body: some View {
        ZStack {
            // Camera feed
            CameraLayerView()
                .aspectRatio(4/3, contentMode: .fit)

            // Hand skeleton overlay
            if let pose = pipeline.currentPose {
                HandSkeletonView(pose: pose)
            }

            // HUD overlay
            VStack {
                HStack {
                    Spacer()
                    hudBadge
                }
                Spacer()
                statusBar
            }
            .padding(12)
        }
        .background(.black)
    }

    // MARK: - HUD Elements

    private var hudBadge: some View {
        VStack(alignment: .trailing, spacing: 2) {
            Text(String(format: "%.0f fps", pipeline.fps))
                .font(.system(.caption, design: .monospaced))
        }
        .padding(6)
        .background(.black.opacity(0.6))
        .cornerRadius(6)
        .foregroundStyle(.white)
    }

    private var statusBar: some View {
        HStack {
            if let classification = pipeline.currentClassification {
                Label {
                    Text(classification.gesture.rawValue)
                        .fontWeight(.medium)
                } icon: {
                    Image(systemName: iconForGesture(classification.gesture))
                }

                Spacer()

                Text("\(Int(classification.confidence * 100))%")
                    .font(.system(.body, design: .monospaced))
            } else {
                Text("No hand detected")
                    .foregroundStyle(.secondary)
                Spacer()
            }
        }
        .font(.system(.body))
        .padding(8)
        .background(.black.opacity(0.6))
        .cornerRadius(8)
        .foregroundStyle(.white)
    }

    private func iconForGesture(_ gesture: GestureType) -> String {
        switch gesture {
        case .openPalm: "hand.raised.fill"
        case .fist: "hand.raised"
        case .unknown: "questionmark.circle"
        }
    }
}

// MARK: - Camera layer (AVCaptureVideoPreviewLayer wrapper)

struct CameraLayerView: NSViewRepresentable {
    func makeNSView(context: Context) -> CameraPreviewNSView {
        CameraPreviewNSView()
    }

    func updateNSView(_ nsView: CameraPreviewNSView, context: Context) {}
}

class CameraPreviewNSView: NSView {
    private var previewLayer: AVCaptureVideoPreviewLayer?

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        setupPreviewLayer()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        wantsLayer = true
        setupPreviewLayer()
    }

    private func setupPreviewLayer() {
        // We'll connect to the camera session via a shared reference
        // For now, create a new capture session for preview only
        let session = AVCaptureSession()
        session.sessionPreset = .medium

        if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .unspecified),
           let input = try? AVCaptureDeviceInput(device: device),
           session.canAddInput(input) {
            session.addInput(input)
        }

        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        self.layer?.addSublayer(layer)
        self.previewLayer = layer
        session.startRunning()
    }

    override func layout() {
        super.layout()
        previewLayer?.frame = bounds
    }
}
