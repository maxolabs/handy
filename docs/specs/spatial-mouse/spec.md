# Feature Specification: MVP2 — Spatial Mouse

**Created**: 2026-04-02  
**Status**: Draft

## User Scenarios & Testing

### User Story 1 - Cursor Control with Hand Position (Priority: P1)

As a user, I want to move the mouse cursor by moving my hand in front of the camera, so I can navigate my screen without touching the trackpad or mouse.

**Why this priority**: Cursor control is the foundational interaction — without it, clicking, scrolling, and everything else is meaningless.

**Independent Test**: Activate spatial mouse mode, move hand around in front of the camera, and verify the cursor tracks the hand position smoothly and responsively.

**Acceptance Scenarios**:

1. **Scenario**: Cursor follows hand position
   - **Given** Handy is in spatial mouse mode
   - **When** the user moves their hand in front of the camera
   - **Then** the cursor moves proportionally on screen, mapping the camera's field of view to the display

2. **Scenario**: Smooth cursor movement
   - **Given** Handy is in spatial mouse mode
   - **When** the user moves their hand steadily
   - **Then** the cursor moves smoothly without jitter (position smoothing applied)

3. **Scenario**: Cursor stays still when hand is still
   - **Given** Handy is in spatial mouse mode
   - **When** the user holds their hand steady
   - **Then** the cursor remains stationary (minor natural tremor is filtered out)

---

### User Story 2 - Click with Pinch Gesture (Priority: P1)

As a user, I want to pinch my thumb and index finger together to click, so I can interact with UI elements on screen.

**Why this priority**: Clicking is inseparable from cursor control — a cursor without clicking is useless. Same priority as cursor movement.

**Independent Test**: Move cursor over a button, perform a pinch gesture, and verify the click registers.

**Acceptance Scenarios**:

1. **Scenario**: Left click via pinch
   - **Given** the cursor is positioned over an interactive element
   - **When** the user pinches thumb and index finger together
   - **Then** a left mouse click is performed at the cursor position

2. **Scenario**: Click release on pinch release
   - **Given** the user is holding a pinch
   - **When** they release the pinch (spread thumb and index apart)
   - **Then** the mouse button is released (enabling drag operations)

3. **Scenario**: Double click via double pinch
   - **Given** the cursor is positioned over an element
   - **When** the user performs two quick pinches in succession (<400ms apart)
   - **Then** a double-click is performed

---

### User Story 3 - Mode Switching Between Gesture Remote and Spatial Mouse (Priority: P2)

As a user, I want to switch between "gesture remote" mode (MVP1) and "spatial mouse" mode, so I can use the right interaction style for what I'm doing.

**Why this priority**: Both modes are valuable but serve different purposes. Users need a way to switch between them without going to settings.

**Independent Test**: Perform the mode-switch gesture and verify the system transitions between remote and mouse modes.

**Acceptance Scenarios**:

1. **Scenario**: Switch to spatial mouse mode
   - **Given** Handy is in gesture remote mode
   - **When** the user performs a peace sign (V gesture) and holds for 1 second
   - **Then** the system switches to spatial mouse mode with a visual confirmation

2. **Scenario**: Switch to gesture remote mode
   - **Given** Handy is in spatial mouse mode
   - **When** the user performs a peace sign (V gesture) and holds for 1 second
   - **Then** the system switches to gesture remote mode with a visual confirmation

---

### User Story 4 - Scroll with Hand Gesture (Priority: P3)

As a user, I want to scroll pages by moving my hand up/down while in a scroll gesture, so I can browse content hands-free.

**Why this priority**: Scrolling is the third most common mouse interaction after moving and clicking, but it requires a dedicated gesture state which adds complexity.

**Independent Test**: Navigate to a long webpage, enter scroll mode, and verify the page scrolls in response to hand movement.

**Acceptance Scenarios**:

1. **Scenario**: Scroll down
   - **Given** Handy is in spatial mouse mode
   - **When** the user holds two fingers up (index + middle) and moves hand downward
   - **Then** the content scrolls down proportionally to hand movement

2. **Scenario**: Scroll up
   - **Given** Handy is in spatial mouse mode
   - **When** the user holds two fingers up and moves hand upward
   - **Then** the content scrolls up proportionally to hand movement

---

### Edge Cases

- What happens at screen edges? → Cursor clamps to screen bounds; consider a dead zone at camera edges.
- What happens with multiple monitors? → MVP2 targets primary display only. Multi-monitor support is future work.
- What about cursor acceleration? → Provide sensitivity settings; default to 1:1 mapping with configurable multiplier.
- What about hand tremor causing jitter? → Apply exponential moving average smoothing to landmark positions.
- What if pinch is accidental (fingers brush together)? → Require pinch to be held for ~100ms before registering as a click.

## Requirements

### Functional Requirements

- **FR-001**: System MUST map hand position in camera space to cursor position on screen using a configurable coordinate transform.
- **FR-002**: System MUST apply position smoothing (exponential moving average or similar) to eliminate jitter from hand tremor.
- **FR-003**: System MUST detect pinch gesture (thumb-index distance below threshold) for click events.
- **FR-004**: System MUST support click-and-drag by tracking pinch hold state.
- **FR-005**: System MUST provide a mode-switching mechanism between gesture remote and spatial mouse modes.
- **FR-006**: System MUST offer sensitivity/speed configuration for cursor mapping.
- **FR-007**: System MUST support scroll gesture using two-finger pose with vertical hand movement.
- **FR-008**: System MUST generate CGEvent mouse events (move, click, scroll) for system-wide cursor control.

### Key Entities

- **CursorMapper**: Transforms hand coordinates (normalized 0-1 from Vision) to screen pixel coordinates with smoothing and sensitivity applied.
- **PinchDetector**: Monitors thumb-index finger distance and state (open/pinching/holding/releasing) for click events.
- **InteractionMode**: Enum representing current mode (gestureRemote, spatialMouse) with transition logic.
- **SmoothingFilter**: Configurable position filter (EMA, Kalman, or similar) applied to hand landmarks before cursor mapping.

## Success Criteria

### Measurable Outcomes

- **SC-001**: Cursor tracks hand movement with <50ms perceived latency.
- **SC-002**: Cursor jitter when hand is held still is <3 pixels.
- **SC-003**: Pinch click accuracy (clicking intended target) is >=80% for targets >=44x44 pixels.
- **SC-004**: Users can successfully click a standard macOS button within 3 attempts on first use.
- **SC-005**: Mode switching is correctly recognized >=95% of the time.
- **SC-006**: CPU usage stays below 20% during continuous spatial mouse operation.
