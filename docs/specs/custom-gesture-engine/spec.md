# Feature Specification: MVP3 — Custom Gesture Engine

**Created**: 2026-04-02  
**Status**: Draft

## User Scenarios & Testing

### User Story 1 - Record a Custom Static Gesture (Priority: P1)

As a user, I want to record a custom hand pose and name it, so I can teach Handy new gestures beyond the built-in set.

**Why this priority**: Recording is the foundation of the custom engine — without it, nothing else in this MVP works.

**Independent Test**: Open the gesture recorder, hold a hand pose, save it with a name, and verify it appears in the gesture library.

**Acceptance Scenarios**:

1. **Scenario**: Record a new gesture
   - **Given** the user opens the gesture recorder from settings
   - **When** they hold a hand pose and click "Record"
   - **Then** the system captures multiple samples (3-5 seconds) of the pose and saves it with the user-provided name

2. **Scenario**: Preview recorded gesture
   - **Given** the user has recorded a gesture
   - **When** they select it in the gesture library
   - **Then** they see a visual representation of the recorded pose and can test it in real-time (live camera feed showing match confidence)

3. **Scenario**: Delete a custom gesture
   - **Given** the user has custom gestures saved
   - **When** they select one and click "Delete"
   - **Then** the gesture and all its mappings are removed

---

### User Story 2 - Map Custom Gesture to Action (Priority: P1)

As a user, I want to assign a macOS action to any gesture (built-in or custom), so I can control my Mac the way I want.

**Why this priority**: Mapping is the other half of the core loop — recording without mapping is useless.

**Independent Test**: Map a custom gesture to a keyboard shortcut (e.g., Cmd+Space for Spotlight), perform the gesture, and verify Spotlight opens.

**Acceptance Scenarios**:

1. **Scenario**: Map gesture to keyboard shortcut
   - **Given** the user selects a gesture in the action mapper
   - **When** they choose "Keyboard Shortcut" and press a key combination
   - **Then** performing that gesture sends that keyboard shortcut

2. **Scenario**: Map gesture to system action
   - **Given** the user selects a gesture
   - **When** they choose from a list of system actions (Mission Control, Notification Center, Screenshot, etc.)
   - **Then** performing that gesture triggers that system action

3. **Scenario**: Map gesture to shell command or AppleScript
   - **Given** the user selects a gesture
   - **When** they enter a shell command or AppleScript snippet
   - **Then** performing that gesture executes that command

4. **Scenario**: Map gesture to application launch
   - **Given** the user selects a gesture
   - **When** they choose an application from the picker
   - **Then** performing that gesture launches (or focuses) that application

---

### User Story 3 - Record a Custom Dynamic Gesture (Priority: P2)

As a user, I want to record custom movement patterns (not just static poses), so I can use swipes, circles, or any motion as triggers.

**Why this priority**: Dynamic gestures significantly expand what Handy can do, but they are harder to record and classify reliably. Static custom gestures should work first.

**Independent Test**: Record a circular hand motion, map it to an action, perform the motion, and verify the action triggers.

**Acceptance Scenarios**:

1. **Scenario**: Record a movement pattern
   - **Given** the user opens the gesture recorder and selects "Movement"
   - **When** they perform a hand movement pattern and click "Stop"
   - **Then** the system captures the trajectory and saves it as a named gesture

2. **Scenario**: Tolerance in dynamic gesture matching
   - **Given** a circular gesture is recorded
   - **When** the user performs a roughly circular motion (not pixel-perfect)
   - **Then** the system matches it within a configurable tolerance

---

### User Story 4 - Import/Export Gesture Profiles (Priority: P3)

As a user, I want to export my gesture configuration (custom gestures + mappings) and import profiles from others, so I can share setups and switch between profiles for different activities.

**Why this priority**: Nice-to-have for sharing and context switching, but not critical for the custom engine to be useful.

**Independent Test**: Export a profile, delete local config, import the profile, and verify all gestures and mappings are restored.

**Acceptance Scenarios**:

1. **Scenario**: Export profile
   - **Given** the user has custom gestures and mappings configured
   - **When** they click "Export Profile" in settings
   - **Then** a `.handy` file is saved containing all custom gestures and their action mappings

2. **Scenario**: Import profile
   - **Given** the user has a `.handy` profile file
   - **When** they click "Import Profile" and select the file
   - **Then** all gestures and mappings from the file are loaded (with option to merge or replace)

---

### Edge Cases

- What if a custom gesture is too similar to a built-in one? → Warn the user during recording; show similarity score. Allow override if intentional.
- What if a custom gesture is too similar to another custom gesture? → Warn and suggest adjusting; don't allow two gestures that can't be reliably distinguished.
- What if the recorded samples are poor quality (hand partially visible)? → Validate samples during recording; discard low-confidence frames and ask for re-recording if insufficient good frames.
- What if a shell command mapped to a gesture is destructive? → Show the command in settings, but no sandboxing (user responsibility, same as any automation tool).
- What if dynamic gesture recording is too short or too long? → Enforce min 0.5s and max 3s duration.

## Requirements

### Functional Requirements

- **FR-001**: System MUST provide a gesture recording UI that captures hand landmark data over multiple frames.
- **FR-002**: System MUST store custom gestures as landmark templates (static) or trajectory templates (dynamic).
- **FR-003**: System MUST match live hand data against custom gesture templates using a distance metric (e.g., cosine similarity for static, DTW for dynamic).
- **FR-004**: System MUST support at least 4 action types: keyboard shortcut, system action, shell command/AppleScript, application launch.
- **FR-005**: System MUST allow remapping of built-in gestures (override default actions).
- **FR-006**: System MUST warn when a new custom gesture has high similarity to an existing one.
- **FR-007**: System MUST support import/export of gesture profiles in a portable format.
- **FR-008**: System MUST persist all custom gestures and mappings across app restarts.
- **FR-009**: System MUST support gesture recording validation — discard poor samples and provide quality feedback.

### Key Entities

- **GestureTemplate**: Stored representation of a gesture — landmark snapshot (static) or trajectory sequence (dynamic), plus metadata (name, creation date, sample count).
- **ActionDefinition**: What a gesture does — type (keyboard, system, script, app), payload (key combo, action ID, script text, app bundle ID).
- **GestureProfile**: A named collection of gesture templates + action mappings, exportable as a file.
- **GestureMatcher**: Classification engine that compares live hand data against all registered templates and returns the best match with confidence.

## Success Criteria

### Measurable Outcomes

- **SC-001**: A user with no prior experience can record a custom gesture and map it to an action within 2 minutes.
- **SC-002**: Custom static gestures are recognized >=80% of the time after recording with >=3 good samples.
- **SC-003**: Custom dynamic gestures are recognized >=70% of the time (lower threshold due to inherent variability).
- **SC-004**: The system correctly rejects gestures that don't match any template >=90% of the time (low false positive rate).
- **SC-005**: Gesture profiles can be exported and imported without data loss.
- **SC-006**: System performance does not degrade with up to 20 custom gestures registered.
