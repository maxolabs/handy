# Implementation Plan: MVP0 — Proof of Concept

**Date**: 2026-04-02  
**Status**: Done  
**Spec**: [spec.md](spec.md)

## Summary

Prove the full pipeline works end-to-end: camera capture → hand detection → open/closed classification → media play/pause. Runs as a minimal menubar app with start/stop toggle.

## Technical Context

**Language/Version**: Swift 5.9+
**Primary Dependencies**: Vision, AVFoundation, AppKit, SwiftUI, MediaPlayer
**Storage**: N/A (no persistence needed for MVP0)
**Testing**: XCTest
**Target Platform**: macOS 14+ (Sonoma)
**Project Type**: Single macOS app
**Performance Goals**: <200ms gesture-to-action latency, <15% CPU during active detection
**Constraints**: Camera + Accessibility permissions required
**Scale/Scope**: 1 user, 2 gestures, 1 action

## Project Structure

### Documentation (this feature)

```text
specs/proof-of-concept/
├── plan.md              # This file
└── spec.md              # Feature specification
```

### Source Code (repository root)

```text
Handy/
├── App/
│   ├── HandyApp.swift           # @main entry point, menubar setup
│   └── AppDelegate.swift        # NSApplicationDelegate, status item management
├── Camera/
│   ├── CameraManager.swift      # AVFoundation capture session
│   └── CameraPermission.swift   # Permission request/check logic
├── Detection/
│   ├── HandDetector.swift       # Vision VNDetectHumanHandPoseRequest wrapper
│   └── HandPose.swift           # Model: 21 landmarks + confidence
├── Gesture/
│   ├── GestureClassifier.swift  # Open palm vs closed fist classification
│   └── GestureEvent.swift       # Model: confirmed gesture after debounce
├── Action/
│   └── MediaController.swift    # Send media key events (play/pause)
├── Pipeline/
│   └── GesturePipeline.swift    # Orchestrates: camera → detection → classification → action
└── UI/
    ├── MenubarView.swift        # SwiftUI menubar popover (start/stop, preview toggle, status)
    └── PreviewWindow/
        ├── PreviewWindowController.swift  # NSWindowController for floating preview
        ├── CameraPreviewView.swift        # NSView rendering camera frames + skeleton overlay
        └── HandSkeletonRenderer.swift     # Draws 21 landmarks + connections on camera frame

Tests/
├── HandPoseTests.swift          # Unit tests for landmark parsing
├── GestureClassifierTests.swift # Unit tests for open/fist classification
└── PipelineTests.swift          # Integration test with mock hand data
```

**Structure Decision**: Single macOS app with clear module boundaries. Each pipeline stage is a separate directory. No packages or frameworks yet — keep it simple for MVP0.

## Phase 1: Setup

**Purpose**: Project initialization and basic structure

- [ ] T001 Create Xcode project (macOS App, SwiftUI lifecycle, menubar-only)
- [ ] T002 Set up project directory structure per plan
- [ ] T003 Configure Info.plist: camera usage description, LSUIElement=YES (no dock icon)
- [ ] T004 Add entitlements: camera access

---

## Phase 2: Foundational (Camera + Hand Detection)

**Purpose**: Get frames from the camera and detect hand landmarks — this is the raw data source for everything.

**⚠️ CRITICAL**: No gesture work can begin until hand landmarks are flowing.

- [ ] T005 Implement CameraPermission.swift — request/check camera authorization
- [ ] T006 Implement CameraManager.swift — AVCaptureSession setup, frame output via delegate
- [ ] T007 Implement HandPose model — struct with 21 landmark points (from VNHumanHandPoseObservation)
- [ ] T008 Implement HandDetector.swift — run VNDetectHumanHandPoseRequest on each frame, output HandPose
- [ ] T009 Unit test: HandPose correctly parses mock VNRecognizedPoints

**Checkpoint**: Camera feed active, hand landmarks logged to console per frame

---

## Phase 3: User Story 1 — Play/Pause with Hand Gesture (Priority: P1)

**Goal**: Detect open palm and closed fist, trigger media play/pause

**Independent Test**: Play a YouTube video, show open palm → video pauses

### Tests for User Story 1

- [ ] T010 [US1] Unit test: GestureClassifier correctly identifies open palm from landmark positions
- [ ] T011 [US1] Unit test: GestureClassifier correctly identifies closed fist from landmark positions
- [ ] T012 [US1] Unit test: Debounce logic requires gesture stable for 500ms before firing

### Implementation for User Story 1

- [ ] T013 [US1] Implement GestureClassifier.swift — classify hand as open/fist based on finger extension (tip-to-MCP distance ratios)
- [ ] T014 [US1] Implement GestureEvent.swift — model with gesture type, timestamp, confidence
- [ ] T015 [US1] Add debounce logic — gesture must be stable for ~500ms before emitting a GestureEvent
- [ ] T016 [US1] Implement MediaController.swift — send NX_KEYTYPE_PLAY media key via CGEvent
- [ ] T017 [US1] Implement GesturePipeline.swift — wire camera → detector → classifier → debounce → action
- [ ] T018 [US1] Add confidence threshold gate — skip action if confidence < 0.7

**Checkpoint**: Full pipeline working — open palm pauses media, fist resumes

---

## Phase 4: User Story 2 — Menubar Activation Toggle (Priority: P2)

**Goal**: Menubar icon to start/stop gesture detection with clear status indication

**Independent Test**: Click menubar icon, toggle on/off, verify camera starts/stops

### Tests for User Story 2

- [ ] T019 [US2] Unit test: Pipeline start/stop correctly manages camera session

### Implementation for User Story 2

- [ ] T020 [US2] Implement HandyApp.swift — @main entry, MenuBarExtra with SwiftUI
- [ ] T021 [US2] Implement MenubarView.swift — toggle button (Start/Stop), status text, quit button
- [ ] T022 [US2] Wire menubar toggle to GesturePipeline start/stop
- [ ] T023 [US2] Add menubar icon states — distinct icons for active vs inactive
- [ ] T024 [US2] Handle camera permission denied state — show guidance in menubar popover

**Checkpoint**: Menubar app toggles gesture detection on/off

---

## Phase 5: User Story 3 — Camera Preview with Detection Overlay (Priority: P2)

**Goal**: Floating window showing live camera feed with hand skeleton, gesture name, confidence, and FPS

**Independent Test**: Toggle preview from menubar, verify skeleton draws over detected hand, gesture label and confidence update in real time

### Tests for User Story 3

- [ ] T025 [US3] Unit test: HandSkeletonRenderer produces correct point/line positions from HandPose landmarks
- [ ] T026 [US3] Unit test: Preview window open/close does not affect pipeline state

### Implementation for User Story 3

- [ ] T027 [US3] Implement HandSkeletonRenderer.swift — convert 21 Vision landmarks to screen points, draw dots (joints) and lines (bones: finger chains, palm connections)
- [ ] T028 [US3] Implement CameraPreviewView.swift — NSView that renders camera frames (CIImage/CGImage from AVCaptureSession) and composites skeleton overlay on top
- [ ] T029 [US3] Add gesture info HUD overlay — text layer showing detected gesture name (e.g., "Open Palm"), confidence (e.g., "87%"), and processing FPS
- [ ] T030 [US3] Implement PreviewWindowController.swift — floating NSWindow (always on top option, resizable, remembers position), level = .floating
- [ ] T031 [US3] Wire preview to pipeline — CameraManager publishes frames, HandDetector publishes landmarks, GestureClassifier publishes classification; preview subscribes to all three
- [ ] T032 [US3] Add "Show/Hide Preview" toggle to MenubarView
- [ ] T033 [US3] Handle states: no hand detected ("No hand detected" label), detection paused ("Detection paused" label), hand detected (skeleton + info)

**Checkpoint**: Complete MVP0 — menubar app with gesture control and live debug preview

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Stability and edge case handling

- [ ] T034 Handle "no camera available" gracefully (clamshell mode, external cam disconnected)
- [ ] T035 Handle multiple hands — use highest confidence hand only
- [ ] T036 Add basic logging (os_log) for pipeline events (detection, classification, action)
- [ ] T037 Test with various lighting conditions, adjust confidence threshold if needed
- [ ] T038 Memory/CPU profiling — ensure <15% CPU target (<20% with preview open)

---

## Dependencies & Execution Order

### Phase Dependencies

- **Phase 1 (Setup)**: No dependencies — start immediately
- **Phase 2 (Foundation)**: Depends on Phase 1 — BLOCKS all user stories
- **Phase 3 (US1 - Gesture)**: Depends on Phase 2
- **Phase 4 (US2 - Menubar)**: Depends on Phase 2, can partially parallel with Phase 3
- **Phase 5 (US3 - Preview)**: Depends on Phase 2 and Phase 3 (needs landmarks + classification data to display)
- **Phase 6 (Polish)**: Depends on Phase 3, 4, and 5

### Within Each Phase

- Models before services
- Camera before detection
- Detection before classification
- Classification before action mapping
- Tests after implementation (but defined first for clarity)
- Commit after each task or logical group

## Notes

- [US1]/[US2] labels map tasks to user stories
- Accessibility permission (for CGEvent) may need manual approval in System Settings during development
- Camera permission prompt appears on first run — no special handling needed beyond Info.plist description
- LSUIElement=YES makes it a menubar-only app (no dock icon)
