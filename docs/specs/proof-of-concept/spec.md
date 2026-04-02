# Feature Specification: MVP0 — Proof of Concept

**Created**: 2026-04-02  
**Status**: Done

## User Scenarios & Testing

### User Story 1 - Play/Pause Media with Hand Gesture (Priority: P1)

As a user watching a video or listening to music, I want to open my hand in front of the camera to pause playback, and close it (fist) to resume, so I can control media without touching my keyboard.

**Why this priority**: This is the single core interaction that proves the entire pipeline works end-to-end — camera capture, hand detection, gesture classification, and system command execution.

**Independent Test**: Open any media player (YouTube in browser, Spotify, Apple Music), start playback, and verify that showing an open palm pauses it and making a fist resumes it.

**Acceptance Scenarios**:

1. **Scenario**: Pause playing media
   - **Given** media is currently playing and Handy is active
   - **When** the user shows an open palm to the camera and holds it for ~0.5s
   - **Then** media playback pauses

2. **Scenario**: Resume paused media
   - **Given** media is currently paused and Handy is active
   - **When** the user shows a closed fist to the camera and holds it for ~0.5s
   - **Then** media playback resumes

3. **Scenario**: No hand in frame
   - **Given** Handy is active
   - **When** no hand is visible to the camera
   - **Then** nothing happens, no commands are sent

4. **Scenario**: Low confidence detection
   - **Given** Handy is active
   - **When** a hand is partially visible or gesture is ambiguous
   - **Then** no action is triggered (fail safe)

---

### User Story 2 - Menubar Activation Toggle (Priority: P2)

As a user, I want to toggle Handy on/off from the macOS menubar so I can control when gesture recognition is active.

**Why this priority**: Without an easy way to enable/disable, the camera runs constantly and gestures fire unintentionally. Essential for usability but secondary to proving the gesture pipeline works.

**Independent Test**: Click the menubar icon and verify the camera starts/stops, and a visual indicator shows the current state.

**Acceptance Scenarios**:

1. **Scenario**: Activate Handy
   - **Given** Handy is installed and running but inactive
   - **When** the user clicks the menubar icon and selects "Start"
   - **Then** the camera activates and gesture detection begins

2. **Scenario**: Deactivate Handy
   - **Given** Handy is active and detecting gestures
   - **When** the user clicks the menubar icon and selects "Stop"
   - **Then** the camera stops and no gestures are processed

3. **Scenario**: Visual status indicator
   - **Given** Handy is running
   - **When** the user looks at the menubar
   - **Then** the icon clearly indicates whether detection is active or inactive

---

### User Story 3 - Camera Preview with Detection Overlay (Priority: P2)

As a developer/user, I want to see a live camera preview window that shows the hand skeleton overlay, detected gesture name, confidence score, and FPS, so I can verify what Handy is seeing and debug detection issues.

**Why this priority**: Same level as the menubar toggle — this is essential for development and tuning. Without visual feedback on what Vision is detecting, debugging gesture classification is guesswork. Also useful for end users to verify their hand is in frame and being tracked.

**Independent Test**: Toggle the preview window from the menubar, verify it shows the live camera feed with hand landmarks drawn on top, gesture label, confidence percentage, and processing FPS.

**Acceptance Scenarios**:

1. **Scenario**: Open preview window
   - **Given** Handy is active and detecting gestures
   - **When** the user selects "Show Preview" from the menubar
   - **Then** a floating window appears showing the live camera feed

2. **Scenario**: Hand skeleton overlay
   - **Given** the preview window is open and a hand is in frame
   - **When** Vision detects hand landmarks
   - **Then** the 21 landmark points are drawn on the camera feed as dots, connected by lines forming the hand skeleton (fingers, palm)

3. **Scenario**: Gesture and confidence display
   - **Given** the preview window is open and a hand is detected
   - **When** the gesture classifier produces a result
   - **Then** the detected gesture name (e.g., "Open Palm", "Fist", "No Gesture") and confidence score (e.g., "87%") are displayed as a text overlay on the preview

4. **Scenario**: FPS counter
   - **Given** the preview window is open
   - **When** frames are being processed
   - **Then** the current processing FPS is displayed (e.g., "28 fps")

5. **Scenario**: No hand in frame
   - **Given** the preview window is open and no hand is visible
   - **When** Vision finds no hand landmarks
   - **Then** the preview shows the raw camera feed with a "No hand detected" label

6. **Scenario**: Close preview window
   - **Given** the preview window is open
   - **When** the user closes the window or selects "Hide Preview" from the menubar
   - **Then** the window closes but detection continues running (preview is independent of the gesture pipeline)

---

### Edge Cases

- What happens when multiple hands are in frame? → Use the first (highest confidence) hand only.
- What happens when camera permission is denied? → Show a clear prompt directing user to System Settings > Privacy > Camera.
- What happens when no camera is available (e.g., clamshell mode with no external cam)? → Show an error state in the menubar, disable activation.
- What happens during rapid open/close gestures? → Debounce: require gesture to be held for ~0.5s before triggering.
- What happens if a media app doesn't respond to media keys? → Out of scope for MVP0; system media key events are the best we can do.
- What happens if the preview window is open but detection is stopped? → Preview shows raw camera feed with "Detection paused" label; no skeleton or gesture info.
- What about preview window performance impact? → Preview rendering should add minimal overhead (<5% CPU) since it reuses the same frames already being captured for detection.

## Requirements

### Functional Requirements

- **FR-001**: System MUST capture video frames from the Mac's built-in or connected camera using AVFoundation.
- **FR-002**: System MUST detect hand presence and extract 21 landmark points using Vision framework's `VNDetectHumanHandPoseRequest`.
- **FR-003**: System MUST classify hand state as "open palm" or "closed fist" based on finger extension analysis.
- **FR-004**: System MUST send a media play/pause key event (`NX_KEYTYPE_PLAY`) when the appropriate gesture is detected.
- **FR-005**: System MUST debounce gesture detection — require a gesture to be stable for ~500ms before triggering an action.
- **FR-006**: System MUST run as a menubar app with start/stop toggle.
- **FR-007**: System MUST request and handle camera permissions gracefully.
- **FR-008**: System MUST NOT trigger actions when detection confidence is below a threshold (e.g., 0.7).
- **FR-009**: System MUST provide a toggleable floating preview window showing the live camera feed.
- **FR-010**: System MUST render the 21 hand landmark points and skeletal connections as an overlay on the camera preview.
- **FR-011**: System MUST display the current detected gesture name, confidence score, and processing FPS on the preview overlay.
- **FR-012**: The preview window MUST be independent of the gesture pipeline — opening/closing it does not affect detection or action execution.

### Key Entities

- **HandPose**: Represents the current state of a detected hand — landmark positions, classification (open/fist), confidence score.
- **GestureEvent**: A confirmed gesture after debounce — type, timestamp, triggering the mapped action.

## Success Criteria

### Measurable Outcomes

- **SC-001**: Open palm gesture correctly triggers pause >=90% of the time in good lighting conditions.
- **SC-002**: Closed fist gesture correctly triggers play >=90% of the time in good lighting conditions.
- **SC-003**: False positive rate <5% — gestures should not trigger when the user is not intentionally gesturing.
- **SC-004**: Latency from gesture to action is <200ms (perceived as instant).
- **SC-005**: CPU usage stays below 15% during active detection (20% with preview window open).
- **SC-006**: Preview window renders at >=15 fps with skeleton overlay, showing no perceptible lag from the live camera feed.
- **SC-007**: Landmark overlay positions match the actual hand position in the camera feed with no visible drift.
