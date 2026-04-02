# Feature Specification: MVP1 — Gesture Remote

**Created**: 2026-04-02  
**Status**: Draft

## User Scenarios & Testing

### User Story 1 - Media Playback Control (Priority: P1)

As a user watching videos or listening to music (especially while cooking), I want to use distinct hand gestures to play/pause, skip forward, skip backward, and control volume, so I can fully control media without touching my Mac.

**Why this priority**: Media control is the primary practical use case. Building on MVP0's play/pause, this adds the remaining controls needed for a complete hands-free media experience.

**Independent Test**: Play a video on YouTube or a playlist on Spotify, and verify each gesture triggers the correct media action.

**Acceptance Scenarios**:

1. **Scenario**: Skip to next track/video
   - **Given** media is playing and Handy is active
   - **When** the user swipes their hand to the right
   - **Then** the next track/video plays

2. **Scenario**: Go to previous track/video
   - **Given** media is playing and Handy is active
   - **When** the user swipes their hand to the left
   - **Then** the previous track/video plays

3. **Scenario**: Volume up
   - **Given** Handy is active
   - **When** the user shows a thumbs up gesture
   - **Then** system volume increases by one step

4. **Scenario**: Volume down
   - **Given** Handy is active
   - **When** the user shows a thumbs down gesture
   - **Then** system volume decreases by one step

5. **Scenario**: Play/pause (carried from MVP0)
   - **Given** Handy is active
   - **When** the user shows an open palm
   - **Then** media toggles between play and pause

---

### User Story 2 - Visual Gesture Feedback (Priority: P2)

As a user, I want to see a small on-screen overlay confirming which gesture was detected, so I know my gesture was recognized before the action fires.

**Why this priority**: Without feedback, the user doesn't know if a gesture was detected, is being processed, or was missed. This is critical for usability but not for core functionality.

**Independent Test**: Perform any gesture and verify a brief, non-intrusive overlay appears showing the recognized gesture name/icon.

**Acceptance Scenarios**:

1. **Scenario**: Gesture confirmation overlay
   - **Given** Handy is active and a gesture is performed
   - **When** the gesture is classified with high confidence
   - **Then** a small overlay appears near the top of the screen showing the gesture icon/name for ~1 second

2. **Scenario**: No overlay on low confidence
   - **Given** Handy is active
   - **When** a hand is detected but gesture confidence is low
   - **Then** no overlay appears

---

### User Story 3 - Gesture Guide in Settings (Priority: P3)

As a new user, I want to see a reference of all available gestures and their mapped actions in the app settings, so I can learn the gesture vocabulary.

**Why this priority**: Important for discoverability, but users can learn gestures from documentation initially.

**Independent Test**: Open the menubar settings and verify a visual guide shows each gesture with its corresponding action.

**Acceptance Scenarios**:

1. **Scenario**: View gesture guide
   - **Given** the user opens Handy settings from the menubar
   - **When** they navigate to the gesture guide section
   - **Then** they see illustrations/descriptions of each gesture and its mapped action

---

### Edge Cases

- What happens when a swipe is too slow or too fast? → Define velocity thresholds; too slow is ignored, too fast is capped.
- What happens when thumbs up/down is at an angle? → Allow ~30 degree tolerance from vertical.
- What happens when the user does a gesture not in the vocabulary? → Ignore it, no action triggered.
- What happens during a video call (camera in use by another app)? → Detect camera conflict, show warning in menubar, gracefully degrade.

## Requirements

### Functional Requirements

- **FR-001**: System MUST recognize at least 5 distinct gestures: open palm (toggle play/pause), swipe right (next), swipe left (previous), thumbs up (volume up), thumbs down (volume down).
- **FR-002**: System MUST track hand movement over multiple frames to detect dynamic gestures (swipes).
- **FR-003**: System MUST distinguish between static gestures (poses) and dynamic gestures (movements) using different classification strategies.
- **FR-004**: System MUST display a brief visual overlay when a gesture is confirmed.
- **FR-005**: System MUST include a gesture guide accessible from the menubar settings.
- **FR-006**: System MUST handle gesture conflicts — if a hand transitions through multiple gesture shapes during a swipe, only the swipe should register.
- **FR-007**: System MUST support configurable gesture-to-action mappings (stored in UserDefaults or a plist).

### Key Entities

- **Gesture**: Extended from MVP0 — now includes type (static/dynamic), associated landmarks/trajectory, confidence.
- **GestureTrajectory**: A buffer of recent hand positions (last N frames) used for dynamic gesture detection.
- **ActionMapping**: Configuration entity linking a gesture type to a macOS action.
- **FeedbackOverlay**: Transient UI element showing gesture confirmation.

## Success Criteria

### Measurable Outcomes

- **SC-001**: Each of the 5 gestures is correctly recognized >=85% of the time in normal indoor lighting.
- **SC-002**: Gesture misclassification rate (detecting gesture A as gesture B) is <5%.
- **SC-003**: Dynamic gestures (swipes) are detected within 300ms of completion.
- **SC-004**: Visual feedback overlay appears within 100ms of gesture confirmation.
- **SC-005**: The system correctly handles gesture transitions without false triggers (e.g., hand passing through "open palm" shape during a swipe does not trigger play/pause).
