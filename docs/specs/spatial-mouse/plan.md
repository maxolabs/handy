# Implementation Plan: MVP2 — Spatial Mouse

**Date**: 2026-04-02  
**Status**: Draft  
**Spec**: [spec.md](spec.md)

## Summary

Turn the hand into a mouse: map hand position to cursor coordinates, pinch to click, two-finger pose for scroll. Add mode switching between gesture remote (MVP1) and spatial mouse.

## Technical Context

**Language/Version**: Swift 5.9+
**Primary Dependencies**: Vision, AVFoundation, AppKit, SwiftUI, CoreGraphics, Quartz (CGEvent)
**Storage**: UserDefaults for sensitivity settings and default mode preference
**Testing**: XCTest
**Target Platform**: macOS 14+ (Sonoma)
**Project Type**: Single macOS app (extends MVP1)
**Performance Goals**: <50ms cursor tracking latency, <3px jitter when hand is still, 60fps cursor updates
**Constraints**: CGEvent requires Accessibility permission; primary display only for MVP2
**Scale/Scope**: 1 user, cursor control + click + scroll + mode switching

## Project Structure

### Documentation (this feature)

```text
specs/spatial-mouse/
├── plan.md              # This file
└── spec.md              # Feature specification
```

### Source Code (extends MVP1 structure)

```text
Handy/
├── ... (existing MVP0 + MVP1 files)
├── Detection/
│   └── ... (existing)
├── Gesture/
│   ├── ... (existing)
│   ├── PinchDetector.swift          # NEW: thumb-index distance tracking, click state machine
│   └── ScrollGestureDetector.swift  # NEW: two-finger pose + vertical movement
├── Cursor/
│   ├── CursorMapper.swift           # NEW: hand coords → screen coords with sensitivity
│   ├── SmoothingFilter.swift        # NEW: EMA/Kalman filter for position smoothing
│   └── CursorController.swift       # NEW: CGEvent mouse move/click/scroll generation
├── Pipeline/
│   ├── GesturePipeline.swift        # Extended: route to correct mode handler
│   └── InteractionMode.swift        # NEW: enum + mode switching logic
└── UI/
    ├── ... (existing)
    └── SensitivitySettingsView.swift # NEW: cursor speed/smoothing configuration

Tests/
├── ... (existing tests)
├── CursorMapperTests.swift          # Coordinate transform tests
├── SmoothingFilterTests.swift       # Filter convergence and jitter tests
├── PinchDetectorTests.swift         # Click state machine tests
└── InteractionModeTests.swift       # Mode switching tests
```

## Phase 1: Setup

**Purpose**: Prepare for spatial mouse additions

- [ ] T001 Review MVP1 pipeline architecture for mode-switching integration points
- [ ] T002 Add Accessibility permission entitlement and usage description
- [ ] T003 Create new files per structure above

---

## Phase 2: Foundational (Coordinate Mapping + Smoothing)

**Purpose**: The math layer that translates hand position to cursor position smoothly

**⚠️ CRITICAL**: Cursor control quality depends entirely on good smoothing and coordinate mapping

- [ ] T004 Implement SmoothingFilter.swift — exponential moving average with configurable alpha; explore Kalman filter if EMA is insufficient
- [ ] T005 Implement CursorMapper.swift — transform Vision normalized coords (0-1) to screen pixel coords, with sensitivity multiplier and dead zone at edges
- [ ] T006 Implement CursorController.swift — generate CGEvent mouse move events from screen coordinates
- [ ] T007 Implement InteractionMode.swift — enum (gestureRemote, spatialMouse) with current mode state
- [ ] T008 Unit test: SmoothingFilter converges and eliminates high-frequency noise
- [ ] T009 Unit test: CursorMapper correctly maps normalized coords to screen bounds

**Checkpoint**: Coordinate pipeline ready — hand position can be translated to smooth screen coordinates

---

## Phase 3: User Story 1 — Cursor Control (Priority: P1)

**Goal**: Hand position controls the mouse cursor smoothly

**Independent Test**: Activate spatial mouse mode, move hand, verify cursor tracks proportionally

### Tests for User Story 1

- [ ] T010 [US1] Unit test: Cursor stays within screen bounds regardless of hand position
- [ ] T011 [US1] Unit test: Cursor jitter < 3px when feeding constant position with minor noise

### Implementation for User Story 1

- [ ] T012 [US1] Extract wrist or palm center from HandPose as the tracking point
- [ ] T013 [US1] Wire hand tracking point → SmoothingFilter → CursorMapper → CursorController in pipeline
- [ ] T014 [US1] Implement adaptive frame rate — higher processing rate during spatial mouse mode
- [ ] T015 [US1] Add screen edge clamping and dead zone handling

**Checkpoint**: Cursor moves smoothly following hand position

---

## Phase 4: User Story 2 — Pinch to Click (Priority: P1)

**Goal**: Pinch thumb and index finger to click; hold for drag; double pinch for double click

**Independent Test**: Move cursor to a button, pinch to click it

### Tests for User Story 2

- [ ] T016 [US2] Unit test: PinchDetector state machine transitions (open → pinching → holding → released)
- [ ] T017 [US2] Unit test: Double pinch detected within 400ms window

### Implementation for User Story 2

- [ ] T018 [US2] Implement PinchDetector.swift — monitor thumb tip to index tip distance, state machine for click lifecycle
- [ ] T019 [US2] Add click debounce — require pinch held for ~100ms before registering
- [ ] T020 [US2] Generate CGEvent mouse down/up for click, maintain down state for drag
- [ ] T021 [US2] Implement double-click detection — two pinches within 400ms window
- [ ] T022 [US2] Ensure cursor position is frozen during pinch (prevent drift while clicking)

**Checkpoint**: Click, drag, and double-click working via pinch gesture

---

## Phase 5: User Story 3 — Mode Switching (Priority: P2)

**Goal**: Peace sign toggles between gesture remote and spatial mouse modes

**Independent Test**: Perform peace sign hold, verify mode switches with visual confirmation

### Tests for User Story 3

- [ ] T023 [US3] Unit test: Mode switch requires peace sign held for 1 second
- [ ] T024 [US3] Unit test: Brief peace sign (<1s) does not trigger mode switch

### Implementation for User Story 3

- [ ] T025 [US3] Add peace sign (V gesture) detection to GestureClassifier
- [ ] T026 [US3] Implement mode switch logic — peace sign held 1s triggers toggle
- [ ] T027 [US3] Extend GesturePipeline to route to correct handler based on current InteractionMode
- [ ] T028 [US3] Show mode switch in FeedbackOverlay (e.g., "Switched to Spatial Mouse" / "Switched to Gesture Remote")
- [ ] T029 [US3] Add current mode indicator in menubar

**Checkpoint**: Seamless switching between gesture remote and spatial mouse modes

---

## Phase 6: User Story 4 — Scroll (Priority: P3)

**Goal**: Two-finger pose + vertical hand movement scrolls content

**Independent Test**: Navigate to a long page, hold two fingers up, move hand up/down to scroll

### Tests for User Story 4

- [ ] T030 [US4] Unit test: ScrollGestureDetector activates only when two-finger pose is detected
- [ ] T031 [US4] Unit test: Scroll direction and speed proportional to hand movement

### Implementation for User Story 4

- [ ] T032 [US4] Implement ScrollGestureDetector.swift — detect index + middle finger extended, others curled
- [ ] T033 [US4] Track vertical hand movement during scroll pose → generate CGEvent scroll wheel events
- [ ] T034 [US4] Add scroll speed scaling (proportional to hand velocity)
- [ ] T035 [US4] Ensure cursor does not move during scroll gesture

**Checkpoint**: Complete scroll functionality

---

## Phase 7: Polish & Cross-Cutting Concerns

- [ ] T036 Implement SensitivitySettingsView.swift — cursor speed and smoothing sliders
- [ ] T037 Persist sensitivity/mode preferences in UserDefaults
- [ ] T038 Profile CPU/memory during continuous spatial mouse use — target <20%
- [ ] T039 Test with different screen resolutions and scaling factors
- [ ] T040 Regression test all MVP0 and MVP1 gestures still work in gesture remote mode

---

## Dependencies & Execution Order

### Phase Dependencies

- **Phase 1 (Setup)**: No dependencies
- **Phase 2 (Foundation)**: Depends on Phase 1, BLOCKS cursor features
- **Phase 3 (US1 - Cursor)**: Depends on Phase 2
- **Phase 4 (US2 - Click)**: Depends on Phase 3 (needs cursor working)
- **Phase 5 (US3 - Mode Switch)**: Depends on Phase 2, can parallel with Phase 3/4
- **Phase 6 (US4 - Scroll)**: Depends on Phase 3
- **Phase 7 (Polish)**: Depends on all above

### Within Each Phase

- Math/filters before UI integration
- Core interaction before edge cases
- Commit after each task or logical group

## Notes

- Accessibility permission is mandatory for CGEvent mouse injection — app must be added in System Settings > Privacy > Accessibility
- Primary display only for MVP2 — multi-monitor is future work
- Smoothing filter alpha will need empirical tuning — start with EMA α=0.3 and adjust
- Pinch distance threshold will vary by hand size — may need calibration step in future
