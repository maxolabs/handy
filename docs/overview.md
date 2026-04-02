# Handy

**Hand gesture recognition for macOS — control your Mac without touching it.**

## Core Idea

Handy captures hand gestures and movements through the Mac's built-in camera and translates them into system commands and actions. Point, swipe, pinch, or wave to control media playback, navigate presentations, move the cursor, or trigger custom shortcuts — all hands-free.

## Why

The simplest motivation: it's a cool idea. But practically, there are real moments where your hands are busy (cooking, eating, working out) and you still want to control what's on screen — skip a video, pause music, scroll a recipe.

## How It Works

```
Camera Feed
  → Hand Detection (Apple Vision framework)
    → 21 Landmark Points per Hand (fingers, palm, wrist)
      → Gesture Classifier (static poses + dynamic movements)
        → Action Mapper (gesture → macOS command)
          → System Execution (media keys, shortcuts, cursor, AppleScript)
```

### Key Concepts

- **Landmark stream**: The Vision framework returns 21 hand joint positions per frame. These positions are the raw data for everything else.
- **Static gestures**: Classified from a single frame — finger positions relative to each other (e.g., thumbs up, open palm, fist, peace sign).
- **Dynamic gestures**: Classified from a sequence of frames — hand movement over time (e.g., swipe left, swipe right, circular motion).
- **Activation model**: To avoid false positives, Handy uses an activation gesture (e.g., open palm held briefly) before entering "listening" mode. This prevents random hand movements from triggering commands.
- **Action mapping**: A configurable layer that maps recognized gestures to macOS actions. Users can customize which gesture triggers which command.

## Technology

- **Language**: Swift
- **Platform**: macOS (menubar app)
- **Hand Detection**: Apple Vision framework (`VNDetectHumanHandPoseRequest`)
- **Camera**: AVFoundation for webcam capture
- **System Control**: CGEvent / NSEvent for keyboard simulation, MediaPlayer framework for media, NSAppleScript for advanced automation
- **UI**: SwiftUI for settings/configuration, AppKit for menubar integration

## MVP Roadmap

| MVP | Name | Goal |
|-----|------|------|
| MVP0 | Proof of Concept | Detect open/closed hand → play/pause media. One gesture, one action. |
| MVP1 | Gesture Remote | 4-5 static gestures → media controls and basic navigation |
| MVP2 | Spatial Mouse | Hand position controls cursor, pinch to click |
| MVP3 | Custom Gesture Engine | User-defined gestures mapped to arbitrary commands |

Each MVP builds on the previous one, and each has its own spec and plan in `docs/specs/`:

- `proof-of-concept/` — MVP0
- `gesture-remote/` — MVP1
- `spatial-mouse/` — MVP2
- `custom-gesture-engine/` — MVP3

## Architecture Principles

1. **Pipeline separation**: Each stage (capture → detection → classification → mapping → execution) is independent and testable.
2. **Low latency**: Target <100ms from gesture to action. The pipeline must feel instant.
3. **Battery conscious**: Adaptive frame rate — high when hands are detected, low when idle.
4. **Graceful degradation**: If detection confidence is low, do nothing rather than trigger wrong actions.
