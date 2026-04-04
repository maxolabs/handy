import SwiftUI

struct MenubarView: View {
    @ObservedObject var pipeline: GesturePipeline
    @State private var previewWindowController: PreviewWindowController?
    @State private var settingsWindow: NSWindow?

    private let feedbackOverlay = FeedbackOverlayController()

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // Status
            HStack(spacing: 6) {
                Circle()
                    .fill(pipeline.isRunning ? .green : .gray)
                    .frame(width: 8, height: 8)
                Text(pipeline.isRunning ? "Active" : "Inactive")
                    .font(.headline)
            }
            .padding(.horizontal, 4)

            if let error = pipeline.error {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .padding(.horizontal, 4)
            }

            if pipeline.isRunning, let classification = pipeline.currentClassification {
                HStack {
                    Text(classification.gesture.rawValue)
                        .font(.caption)
                    Spacer()
                    Text("\(Int(classification.confidence * 100))%")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 4)
            }

            Divider()

            // Toggle detection
            Button(pipeline.isRunning ? "Stop Detection" : "Start Detection") {
                if pipeline.isRunning {
                    pipeline.stop()
                } else {
                    pipeline.start()
                    pipeline.onGestureConfirmed = { [feedbackOverlay] event in
                        DispatchQueue.main.async {
                            feedbackOverlay.show(gesture: event.gesture)
                        }
                    }
                }
            }
            .keyboardShortcut("d")

            // Preview window
            Button(previewWindowController != nil ? "Hide Preview" : "Show Preview") {
                togglePreview()
            }
            .keyboardShortcut("p")
            .disabled(!pipeline.isRunning)

            Divider()

            Button("Gesture Guide...") {
                openSettings()
            }

            Divider()

            Button("Quit Handy") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
        .padding(8)
        .frame(width: 200)
    }

    private func togglePreview() {
        if let controller = previewWindowController {
            controller.close()
            previewWindowController = nil
        } else {
            let controller = PreviewWindowController(pipeline: pipeline)
            controller.showWindow(nil)
            previewWindowController = controller
        }
    }

    private func openSettings() {
        if let existing = settingsWindow, existing.isVisible {
            existing.makeKeyAndOrderFront(nil)
            return
        }

        let settingsView = SettingsView()
        let hostingView = NSHostingView(rootView: settingsView)

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 300, height: 350),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = "Handy Settings"
        window.contentView = hostingView
        window.center()
        window.makeKeyAndOrderFront(nil)
        window.isReleasedWhenClosed = false

        settingsWindow = window

        // Bring app to front for the settings window
        NSApp.activate(ignoringOtherApps: true)
    }
}
