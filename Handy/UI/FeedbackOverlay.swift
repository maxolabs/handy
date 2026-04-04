import SwiftUI
import AppKit

/// Manages a floating, non-interactive overlay that briefly shows which gesture was confirmed.
final class FeedbackOverlayController {
    private var window: NSWindow?
    private var dismissTask: DispatchWorkItem?

    func show(gesture: GestureType) {
        dismissTask?.cancel()

        let view = FeedbackOverlayView(gesture: gesture)
        let hostingView = NSHostingView(rootView: view)
        hostingView.frame = NSRect(x: 0, y: 0, width: 200, height: 70)

        if window == nil {
            let w = NSWindow(
                contentRect: .zero,
                styleMask: .borderless,
                backing: .buffered,
                defer: false
            )
            w.level = .statusBar
            w.backgroundColor = .clear
            w.isOpaque = false
            w.hasShadow = true
            w.ignoresMouseEvents = true
            w.collectionBehavior = [.canJoinAllSpaces, .stationary]
            window = w
        }

        guard let window else { return }

        window.contentView = hostingView

        // Position at top center of screen
        if let screen = NSScreen.main {
            let screenFrame = screen.visibleFrame
            let x = screenFrame.midX - 100
            let y = screenFrame.maxY - 90
            window.setFrame(NSRect(x: x, y: y, width: 200, height: 70), display: true)
        }

        window.alphaValue = 0
        window.orderFrontRegardless()

        // Fade in
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.15
            window.animator().alphaValue = 1.0
        }

        // Dismiss after 1 second
        let task = DispatchWorkItem { [weak self] in
            self?.dismiss()
        }
        dismissTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: task)
    }

    private func dismiss() {
        guard let window else { return }
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.3
            window.animator().alphaValue = 0
        }, completionHandler: {
            window.orderOut(nil)
        })
    }
}

struct FeedbackOverlayView: View {
    let gesture: GestureType

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: gesture.icon)
                .font(.system(size: 24))
            VStack(alignment: .leading, spacing: 2) {
                Text(gesture.rawValue)
                    .font(.system(.body, weight: .semibold))
                Text(gesture.actionDescription)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
