# Implementation Plan: MVP3 — Custom Gesture Engine

**Date**: 2026-04-02  
**Status**: Draft  
**Spec**: [spec.md](spec.md)

## Summary

Let users teach Handy new gestures and map them to arbitrary macOS actions. Includes a gesture recorder, a flexible action mapper (keyboard shortcuts, system actions, scripts, app launch), dynamic gesture recording via DTW matching, and profile import/export.

## Technical Context

**Language/Version**: Swift 5.9+
**Primary Dependencies**: Vision, AVFoundation, AppKit, SwiftUI, CoreGraphics, Accelerate (for DTW), UniformTypeIdentifiers
**Storage**: JSON files in Application Support for gesture templates and profiles; UserDefaults for active profile reference
**Testing**: XCTest
**Target Platform**: macOS 14+ (Sonoma)
**Project Type**: Single macOS app (extends MVP2)
**Performance Goals**: Matching against 20 templates in <50ms per frame, recorder captures at camera frame rate
**Constraints**: Must not degrade existing gesture recognition; shell command execution is user's responsibility for safety
**Scale/Scope**: Up to 20 custom gestures, 4 action types, import/export profiles

## Project Structure

### Documentation (this feature)

```text
specs/custom-gesture-engine/
├── plan.md              # This file
└── spec.md              # Feature specification
```

### Source Code (extends MVP2 structure)

```text
Handy/
├── ... (existing MVP0-2 files)
├── Gesture/
│   ├── ... (existing)
│   ├── GestureTemplate.swift          # NEW: model for stored gesture (landmarks or trajectory)
│   ├── GestureMatcher.swift           # NEW: compare live data against templates (cosine similarity, DTW)
│   ├── GestureRecorder.swift          # NEW: capture and validate gesture samples
│   └── GestureSimilarityChecker.swift # NEW: warn when custom gestures are too similar
├── Action/
│   ├── ... (existing)
│   ├── ActionDefinition.swift         # NEW: model for action (type + payload)
│   ├── KeyboardAction.swift           # NEW: send arbitrary key combos via CGEvent
│   ├── SystemAction.swift             # NEW: trigger Mission Control, Notification Center, etc.
│   ├── ScriptAction.swift             # NEW: execute shell commands or AppleScript
│   └── AppLaunchAction.swift          # NEW: open/focus applications by bundle ID
├── Storage/
│   ├── GestureStore.swift             # NEW: persistence layer for templates + mappings
│   └── ProfileManager.swift           # NEW: import/export .handy profile files
├── Pipeline/
│   └── GesturePipeline.swift          # Extended: integrate custom gesture matching
└── UI/
    ├── ... (existing)
    ├── GestureRecorderView.swift      # NEW: live camera preview + record button + sample quality feedback
    ├── GestureLibraryView.swift       # NEW: list of all gestures (built-in + custom) with edit/delete
    ├── ActionMappingView.swift        # NEW: pick action type + configure payload for a gesture
    ├── ProfileManagerView.swift       # NEW: import/export/switch profiles
    └── GestureTestView.swift          # NEW: live camera with match confidence overlay for testing

Tests/
├── ... (existing tests)
├── GestureMatcherTests.swift          # Cosine similarity and DTW matching tests
├── GestureRecorderTests.swift         # Sample validation tests
├── GestureStoreTests.swift            # Persistence round-trip tests
├── ProfileManagerTests.swift          # Import/export tests
└── GestureSimilarityCheckerTests.swift # Similarity warning threshold tests
```

## Phase 1: Setup

**Purpose**: Prepare storage layer and data models

- [ ] T001 Design JSON schema for gesture templates (static: landmark positions, dynamic: trajectory points)
- [ ] T002 Design JSON schema for action definitions (type enum + polymorphic payload)
- [ ] T003 Design JSON schema for profiles (collection of templates + mappings)
- [ ] T004 Create Application Support directory structure for Handy data

---

## Phase 2: Foundational (Storage + Matching Engine)

**Purpose**: Persistence and the core classification engine for custom gestures

**⚠️ CRITICAL**: The matcher must work reliably before any UI makes sense

- [ ] T005 Implement GestureTemplate.swift — Codable model with landmark snapshot (static) or trajectory sequence (dynamic)
- [ ] T006 Implement ActionDefinition.swift — Codable model with action type enum and associated payload
- [ ] T007 Implement GestureStore.swift — CRUD operations for templates and mappings, JSON file persistence
- [ ] T008 Implement GestureMatcher.swift — cosine similarity for static gestures (compare normalized landmark vectors)
- [ ] T009 Implement DTW (Dynamic Time Warping) in GestureMatcher for dynamic gesture matching
- [ ] T010 Implement GestureSimilarityChecker.swift — compare new template against existing, warn if distance below threshold
- [ ] T011 Unit test: GestureMatcher correctly matches similar poses and rejects dissimilar ones
- [ ] T012 Unit test: DTW correctly matches similar trajectories with timing variation
- [ ] T013 Unit test: GestureStore round-trip (save → load → compare)

**Checkpoint**: Can store gestures and match live data against them programmatically

---

## Phase 3: User Story 1 — Record Custom Static Gestures (Priority: P1)

**Goal**: Record a hand pose, name it, and have it recognized in the live pipeline

**Independent Test**: Record a "rock on" gesture (index + pinky extended), verify it's detected in live feed

### Tests for User Story 1

- [ ] T014 [US1] Unit test: GestureRecorder captures N samples and averages landmarks
- [ ] T015 [US1] Unit test: Low-confidence frames are discarded during recording

### Implementation for User Story 1

- [ ] T016 [US1] Implement GestureRecorder.swift — capture mode that collects landmark snapshots over 3-5 seconds, validates quality, averages into template
- [ ] T017 [US1] Implement GestureRecorderView.swift — live camera preview, "Record" button, progress indicator, sample quality feedback, name input
- [ ] T018 [US1] Implement GestureTestView.swift — live camera with real-time match confidence display for testing recorded gestures
- [ ] T019 [US1] Integrate custom gesture templates into GesturePipeline — check live frames against stored templates alongside built-in classifiers
- [ ] T020 [US1] Implement GestureLibraryView.swift — list all gestures, preview, delete
- [ ] T021 [US1] Add similarity warning during recording — if new gesture too close to existing, show warning

**Checkpoint**: Users can record, test, and delete custom static gestures

---

## Phase 4: User Story 2 — Map Gestures to Actions (Priority: P1)

**Goal**: Assign any macOS action to any gesture

**Independent Test**: Map custom gesture to Cmd+Space, perform gesture, Spotlight opens

### Tests for User Story 2

- [ ] T022 [US2] Unit test: KeyboardAction correctly builds CGEvent with modifier flags
- [ ] T023 [US2] Unit test: ScriptAction executes shell command and returns result
- [ ] T024 [US2] Unit test: AppLaunchAction opens app by bundle ID

### Implementation for User Story 2

- [ ] T025 [US2] Implement KeyboardAction.swift — send arbitrary key combos via CGEvent (key code + modifiers)
- [ ] T026 [US2] Implement SystemAction.swift — trigger system features (Mission Control via key event, Notification Center, Screenshot via shortcuts)
- [ ] T027 [US2] Implement ScriptAction.swift — NSTask for shell commands, NSAppleScript for AppleScript
- [ ] T028 [US2] Implement AppLaunchAction.swift — NSWorkspace.shared.open for app launch/focus
- [ ] T029 [US2] Implement ActionMappingView.swift — action type picker, keyboard shortcut recorder, script editor, app picker
- [ ] T030 [US2] Wire action execution into GesturePipeline — on matched gesture, execute mapped action
- [ ] T031 [US2] Allow remapping built-in gestures (override default media actions)

**Checkpoint**: Full gesture → action pipeline for all 4 action types

---

## Phase 5: User Story 3 — Custom Dynamic Gestures (Priority: P2)

**Goal**: Record movement patterns (swipes, circles, custom motions) as gestures

**Independent Test**: Record a circular motion, map to an action, perform the motion, action triggers

### Tests for User Story 3

- [ ] T032 [US3] Unit test: DTW matches recorded circle with live circle at different speeds
- [ ] T033 [US3] Unit test: Recording enforces 0.5s–3s duration limits

### Implementation for User Story 3

- [ ] T034 [US3] Extend GestureRecorder — "Movement" recording mode that captures trajectory over time
- [ ] T035 [US3] Extend GestureRecorderView — movement mode UI with start/stop, trajectory preview
- [ ] T036 [US3] Normalize dynamic gesture trajectories — resample to fixed number of points, normalize position/scale
- [ ] T037 [US3] Integrate dynamic custom templates into GesturePipeline with sliding window DTW matching
- [ ] T038 [US3] Tune DTW tolerance and matching window size

**Checkpoint**: Custom dynamic gestures recording and matching working

---

## Phase 6: User Story 4 — Import/Export Profiles (Priority: P3)

**Goal**: Export full configuration as a .handy file, import from file

**Independent Test**: Export profile, delete all custom gestures, import profile, everything restored

### Tests for User Story 4

- [ ] T039 [US4] Unit test: ProfileManager export produces valid JSON
- [ ] T040 [US4] Unit test: ProfileManager import restores all templates and mappings

### Implementation for User Story 4

- [ ] T041 [US4] Implement ProfileManager.swift — serialize/deserialize GestureStore contents to/from .handy file (JSON with metadata)
- [ ] T042 [US4] Register .handy UTI (Uniform Type Identifier) for file association
- [ ] T043 [US4] Implement ProfileManagerView.swift — export button, import button (file picker), merge vs replace option
- [ ] T044 [US4] Add profile management to settings (list profiles, switch active)

**Checkpoint**: Complete profile portability

---

## Phase 7: Polish & Cross-Cutting Concerns

- [ ] T045 Performance profiling — matching 20 templates per frame within budget
- [ ] T046 Regression test all MVP0-2 functionality
- [ ] T047 UX polish on recorder — better quality indicators, sample count display
- [ ] T048 Add "Reset to defaults" option for built-in gesture mappings
- [ ] T049 Error handling for script execution failures (show in overlay or notification)

---

## Dependencies & Execution Order

### Phase Dependencies

- **Phase 1 (Setup)**: No dependencies
- **Phase 2 (Foundation)**: Depends on Phase 1, BLOCKS all features
- **Phase 3 (US1 - Record)**: Depends on Phase 2
- **Phase 4 (US2 - Actions)**: Depends on Phase 2, can partially parallel with Phase 3
- **Phase 5 (US3 - Dynamic)**: Depends on Phase 3 (extends recorder)
- **Phase 6 (US4 - Profiles)**: Depends on Phase 2 (needs GestureStore finalized)
- **Phase 7 (Polish)**: Depends on all above

### Within Each Phase

- Data models before business logic
- Matching engine before UI
- Static gestures before dynamic
- Commit after each task or logical group

## Notes

- DTW is compute-intensive — may need Accelerate framework for vectorized distance calculations
- Custom gestures are matched alongside built-in ones — priority: exact built-in match > high-confidence custom match
- Shell command execution has no sandboxing — this is intentional (same trust model as Automator/Shortcuts)
- .handy profile format should be versioned from day one for forward compatibility
