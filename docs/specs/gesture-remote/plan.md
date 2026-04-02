# Implementation Plan: MVP1 — Gesture Remote

**Date**: 2026-04-02  
**Status**: Draft  
**Spec**: [spec.md](spec.md)

## Summary

Expand from 2 gestures to 5, adding swipe left/right (next/previous track) and thumbs up/down (volume control). Introduce dynamic gesture detection (temporal tracking), visual feedback overlay, and a gesture guide in settings.

## Technical Context

**Language/Version**: Swift 5.9+
**Primary Dependencies**: Vision, AVFoundation, AppKit, SwiftUI, MediaPlayer, CoreGraphics
**Storage**: UserDefaults or plist for gesture-to-action mappings
**Testing**: XCTest
**Target Platform**: macOS 14+ (Sonoma)
**Project Type**: Single macOS app (extends MVP0)
**Performance Goals**: <200ms gesture-to-action, dynamic gestures detected within 300ms of completion, overlay within 100ms
**Constraints**: Must not break MVP0 functionality; gesture transitions must not cause false triggers
**Scale/Scope**: 1 user, 5 gestures, 5 actions

## Project Structure

### Documentation (this feature)

```text
specs/gesture-remote/
├── plan.md              # This file
└── spec.md              # Feature specification
```

### Source Code (extends MVP0 structure)

```text
Handy/
├── ... (existing MVP0 files)
├── Gesture/
│   ├── GestureClassifier.swift      # Extended: add thumbs up/down classification
│   ├── DynamicGestureDetector.swift  # NEW: swipe detection from trajectory buffer
│   ├── GestureTrajectory.swift       # NEW: ring buffer of recent hand positions
│   └── GestureEvent.swift           # Extended: new gesture types
├── Action/
│   ├── MediaController.swift        # Extended: next/prev track, volume up/down
│   └── ActionMapper.swift           # NEW: configurable gesture → action mapping
├── Pipeline/
│   └── GesturePipeline.swift        # Extended: route static vs dynamic classification
└── UI/
    ├── MenubarView.swift            # Extended: link to settings
    ├── FeedbackOverlay.swift        # NEW: transparent window showing gesture confirmation
    ├── GestureGuideView.swift       # NEW: visual reference of all gestures
    └── SettingsView.swift           # NEW: settings window with gesture guide

Tests/
├── ... (existing MVP0 tests)
├── DynamicGestureDetectorTests.swift # Swipe detection with mock trajectories
├── ActionMapperTests.swift           # Mapping configuration tests
└── GestureTrajectoryTests.swift      # Ring buffer behavior tests
```

## Phase 1: Setup

**Purpose**: Prepare for MVP1 additions

- [ ] T001 Review MVP0 codebase, identify extension points
- [ ] T002 Add new files to project per structure above
- [ ] T003 Refactor GestureClassifier if needed to support multiple static gestures cleanly

---

## Phase 2: Foundational (Dynamic Gesture Infrastructure)

**Purpose**: Build the trajectory tracking system that enables swipe detection

**⚠️ CRITICAL**: Swipe gestures require temporal tracking that doesn't exist in MVP0

- [ ] T004 Implement GestureTrajectory.swift — ring buffer storing last N frames of hand center position + timestamps
- [ ] T005 Implement DynamicGestureDetector.swift — analyze trajectory for directional swipes (velocity + distance thresholds)
- [ ] T006 Implement ActionMapper.swift — configurable mapping from gesture type to action, stored in UserDefaults
- [ ] T007 Extend GesturePipeline to feed landmarks into both static classifier and trajectory buffer
- [ ] T008 Unit test: GestureTrajectory correctly buffers and ages out old positions

**Checkpoint**: Infrastructure ready for both static and dynamic gesture classification

---

## Phase 3: User Story 1 — Media Playback Control (Priority: P1)

**Goal**: 5 gestures controlling play/pause, next, previous, volume up, volume down

**Independent Test**: Play a Spotify playlist, use all 5 gestures to control playback and volume

### Tests for User Story 1

- [ ] T009 [US1] Unit test: Thumbs up detected from landmark positions (thumb extended upward, other fingers curled)
- [ ] T010 [US1] Unit test: Thumbs down detected from landmark positions
- [ ] T011 [US1] Unit test: Swipe right detected from trajectory (rightward movement > threshold velocity)
- [ ] T012 [US1] Unit test: Swipe left detected from trajectory
- [ ] T013 [US1] Unit test: Gesture conflict — swipe passing through open palm shape does NOT trigger play/pause

### Implementation for User Story 1

- [ ] T014 [US1] Extend GestureClassifier — add thumbs up/down classification (thumb orientation + finger curl analysis)
- [ ] T015 [US1] Implement swipe detection in DynamicGestureDetector — horizontal movement with velocity > threshold over distance > threshold
- [ ] T016 [US1] Add gesture priority/conflict resolution — dynamic gestures (swipes) take precedence over static during movement
- [ ] T017 [US1] Extend MediaController — add next track (NX_KEYTYPE_NEXT), previous track (NX_KEYTYPE_PREVIOUS), volume up/down key events
- [ ] T018 [US1] Wire all new gestures through ActionMapper → MediaController
- [ ] T019 [US1] Tune velocity/distance thresholds for swipe detection

**Checkpoint**: All 5 gestures working with correct media actions

---

## Phase 4: User Story 2 — Visual Gesture Feedback (Priority: P2)

**Goal**: On-screen overlay showing which gesture was detected

**Independent Test**: Perform any gesture, see a brief overlay confirming what was recognized

### Tests for User Story 2

- [ ] T020 [US2] Unit test: FeedbackOverlay auto-dismisses after configured duration

### Implementation for User Story 2

- [ ] T021 [US2] Implement FeedbackOverlay.swift — transparent borderless NSWindow at top of screen, shows gesture icon + name
- [ ] T022 [US2] Create gesture icons/symbols (SF Symbols or simple SwiftUI shapes) for each of the 5 gestures
- [ ] T023 [US2] Wire GesturePipeline to trigger overlay on confirmed gesture events
- [ ] T024 [US2] Add overlay animation — fade in, hold ~1s, fade out
- [ ] T025 [US2] Only show overlay when confidence exceeds threshold (no overlay on uncertain detections)

**Checkpoint**: Visual feedback working for all gestures

---

## Phase 5: User Story 3 — Gesture Guide (Priority: P3)

**Goal**: In-app reference showing all gestures and their mappings

**Independent Test**: Open settings from menubar, see visual guide of all gestures

### Implementation for User Story 3

- [ ] T026 [US3] Implement SettingsView.swift — SwiftUI window accessible from menubar
- [ ] T027 [US3] Implement GestureGuideView.swift — list of all gestures with illustration + mapped action
- [ ] T028 [US3] Extend MenubarView with "Settings..." and "Gesture Guide" menu items
- [ ] T029 [US3] Populate guide dynamically from ActionMapper configuration

**Checkpoint**: Complete MVP1 — gesture guide accessible and accurate

---

## Phase 6: Polish & Cross-Cutting Concerns

- [ ] T030 Handle camera conflict detection (camera in use by another app)
- [ ] T031 Tune thumbs up/down angle tolerance (~30° from vertical)
- [ ] T032 Add swipe velocity minimum/maximum thresholds to filter accidental and too-fast swipes
- [ ] T033 Performance profiling — ensure added gesture types don't degrade CPU usage significantly
- [ ] T034 End-to-end testing with various hand sizes and lighting conditions

---

## Dependencies & Execution Order

### Phase Dependencies

- **Phase 1 (Setup)**: No dependencies
- **Phase 2 (Foundation)**: Depends on Phase 1, BLOCKS user stories
- **Phase 3 (US1)**: Depends on Phase 2
- **Phase 4 (US2)**: Depends on Phase 3 (needs gesture events to display)
- **Phase 5 (US3)**: Depends on Phase 3 (needs ActionMapper populated)
- **Phase 6 (Polish)**: Depends on all above

### Within Each Phase

- Models/data structures before detection logic
- Detection before action mapping
- Core functionality before UI
- Commit after each task or logical group

## Notes

- MVP0 play/pause must continue working — regression test
- Gesture conflict resolution is critical: swipes naturally pass through static gesture shapes
- Volume control is stepped (one press per gesture), not continuous
- Overlay window must be non-interactive and not steal focus
