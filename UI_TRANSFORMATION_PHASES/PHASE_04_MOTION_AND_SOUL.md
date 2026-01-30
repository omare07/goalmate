# Phase 04: Motion and Soul

In 2026, UI is not static. Motion is the primary way we communicate hierarchy and state changes.

## Instruction Set

### 1. Fluid Page Transitions

Use the `animations` package (Open Container pattern).

- **Bento to Detail**: When tapping a Bento card (e.g., a Note), it should "grow" and morph into the Full Note view.
- **Back Gesture**: Implement a "Springy" back gesture where the page scales down before popping.

### 2. Micro-Interactions

Add life to small actions:

- **Checkbox Toggle**: Instead of a simple check, use a Rive or CustomPaint animation that "inks" the task as complete.
- **Button Feedback**: Haptic feedback paired with a scale animation (`0.95x`).
- **Loading States**: Use "Shimmer" effects that move with the device's accelerometer (Parallax Shimmer).

### 3. Depth Motion (Parallax)

- Apply a slight parallax effect to background glass layers as the user scrolls.
- Cards should have a "tilt" effect based on scroll velocity.

### 4. Implementation Checklist

- [/] Add `animations` and `rive` to `pubspec.yaml`.
- [/] Implement `Hero` animations for all Bento-to-Detail transitions.
- [/] Create a `HapticButton` wrapper that combines `HapticFeedback.lightImpact()` with scale animations.
- [/] Add a shimmer layering system to all loading states.

---

[Back: Phase 3](file:///c:/Users/Administrator/Downloads/goalmate/UI_TRANSFORMATION_PHASES/PHASE_03_DASHBOARD_RECONSTRUCTION.md) | [Home: Vision 2026](file:///c:/Users/Administrator/Downloads/goalmate/UI_TRANSFORMATION_PHASES/GOALMATE_2026_VISION.md)
