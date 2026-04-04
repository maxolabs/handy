import AppKit
import Foundation
import os.log

/// Sends system media commands to control playback.
/// Uses the private MediaRemote framework via dynamic loading — the most reliable
/// way to send media commands without Accessibility permission hassles.
final class MediaController {
    private let logger = Logger(subsystem: "com.handy", category: "MediaController")

    // MediaRemote function type: MRMediaRemoteSendCommand(command, options) -> Bool
    private typealias MRMediaRemoteSendCommandType = @convention(c) (UInt32, AnyObject?) -> Bool
    private let sendCommand: MRMediaRemoteSendCommandType?

    init() {
        // Dynamically load MediaRemote.framework
        let bundle = CFBundleCreate(kCFAllocatorDefault,
            NSURL(fileURLWithPath: "/System/Library/PrivateFrameworks/MediaRemote.framework"))

        if let bundle,
           let ptr = CFBundleGetFunctionPointerForName(bundle, "MRMediaRemoteSendCommand" as CFString) {
            sendCommand = unsafeBitCast(ptr, to: MRMediaRemoteSendCommandType.self)
            logger.info("MediaRemote framework loaded successfully")
        } else {
            sendCommand = nil
            logger.error("Failed to load MediaRemote framework — media control won't work")
        }
    }

    func play() {
        send(command: .play)
    }

    func pause() {
        send(command: .pause)
    }

    func togglePlayPause() {
        send(command: .togglePlayPause)
    }

    func nextTrack() {
        send(command: .nextTrack)
    }

    func previousTrack() {
        send(command: .previousTrack)
    }

    func volumeUp() {
        sendVolumeKey(up: true)
    }

    func volumeDown() {
        sendVolumeKey(up: false)
    }

    /// Volume keys use regular key events, not MediaRemote commands.
    private func sendVolumeKey(up: Bool) {
        let script = "set volume output volume ((output volume of (get volume settings)) \(up ? "+" : "-") 6.25)"
        var error: NSDictionary?
        NSAppleScript(source: script)?.executeAndReturnError(&error)
        if let error {
            logger.error("Volume AppleScript failed: \(error)")
        } else {
            logger.info("Volume \(up ? "up" : "down")")
        }
    }

    private func send(command: MediaCommand) {
        guard let sendCommand else {
            logger.error("MediaRemote not available")
            return
        }

        let success = sendCommand(command.rawValue, nil)
        logger.info("Sent \(command.name) — success: \(success)")
    }
}

// MRMediaRemoteCommand values
private enum MediaCommand: UInt32 {
    case play = 0
    case pause = 1
    case togglePlayPause = 2
    case stop = 3
    case nextTrack = 4
    case previousTrack = 5

    var name: String {
        switch self {
        case .play: "play"
        case .pause: "pause"
        case .togglePlayPause: "togglePlayPause"
        case .stop: "stop"
        case .nextTrack: "nextTrack"
        case .previousTrack: "previousTrack"
        }
    }
}
