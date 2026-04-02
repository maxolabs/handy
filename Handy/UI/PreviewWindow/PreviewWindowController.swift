import AppKit
import SwiftUI

/// Manages the floating preview window that shows camera feed + detection overlay.
final class PreviewWindowController: NSWindowController {
    convenience init(pipeline: GesturePipeline) {
        let previewView = CameraPreviewView(pipeline: pipeline)
        let hostingView = NSHostingView(rootView: previewView)

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 480, height: 400),
            styleMask: [.titled, .closable, .resizable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "Handy Preview"
        window.contentView = hostingView
        window.level = .floating
        window.isReleasedWhenClosed = false
        window.center()
        window.setFrameAutosaveName("HandyPreview")

        self.init(window: window)
    }
}
