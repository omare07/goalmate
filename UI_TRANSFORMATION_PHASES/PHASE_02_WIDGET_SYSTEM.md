# Phase 02: The Bento Widget System

Transition from standard list-based layouts to a modular "Bento" system where every component is a self-contained, interactive block.

## Instruction Set

### 1. Bento Card Proportions

Define a set of standard card sizes to maintain a clean grid:

- **Small (Square)**: 1x1 grid unit (e.g., Quick Stats, Mini Controls).
- **Medium (Landscape)**: 2x1 grid unit (e.g., Active Task, Diet Summary).
- **Large (Rectangle)**: 2x2 grid unit (e.g., Analytics Charts, Note Preview).

### 2. Component Refactoring

Transform existing widgets into Bento-compatible formats:

- **TaskCard**: Remove borders and shadows. Use implicit animations (`AnimatedContainer`) for state changes.
- **StatWidget**: Focus on large, bold numbers with minimal labeling.
- **NoteTile**: Use an irregular "torn-edge" or frosted glass preview look.

### 3. Interactive Surfaces

Every Bento card must react to touch:

- **Press State**: Use `GestureDetector` to scale the card to `0.98` on tap.
- **Internal Micro-Stats**: Use small, vibrant progress rings or sparks to show activity within the card.

### 4. Implementation Checklist

- [/] Create `lib/widgets/bento_grid_item.dart`.
- [/] Update `lib/features/dashboard/widgets/daily_summary_card.dart` to use Bento style.
- [/] Update `lib/features/dashboard/widgets/upcoming_tasks_section.dart` to use horizontal Bento scroll.

---

[Back: Phase 1](file:///c:/Users/Administrator/Downloads/goalmate/UI_TRANSFORMATION_PHASES/PHASE_01_VISUAL_IDENTITY.md) | [Next: Phase 3 - Dashboard Reconstruction](file:///c:/Users/Administrator/Downloads/goalmate/UI_TRANSFORMATION_PHASES/PHASE_03_DASHBOARD_RECONSTRUCTION.md)
