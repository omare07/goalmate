# Phase 03: Dashboard Reconstruction

The Dashboard is the soul of GoalMate. In 2026, it is no longer a list of features but a **layered workspace**.

## Instruction Set

### 1. Layered Scaffolding

Move away from a flat `Scaffold`.

- **Background**: Use a subtle gradient or a high-resolution, blurry organic mesh (SVG/Canvas).
- **Foreground**: The main content should exist on a translucent "Glass" sheet that floats 16px above the background.

### 2. The Global Greeting & Stats Bento

Rebuild the header:

- **Greeting**: Use `HeadlineLarge` for "Good Morning".
- **Primary Bento**: A 2x2 card showing the "North Star" metric (e.g., Progress to Daily Goal) using a custom Pint/Canvas radial progress bar.

### 3. Asymmetric Grid Layout

Use `StaggeredGridView` for the main dashboard body:

- **Left Column**: High-priority tasks (Medium Cards).
- **Right Column**: Secondary data like "Recent Notes" or "Water Intake" (Small Cards).
- **Full Width**: High-impact analytics charts (Large Cards).

### 4. Implementation Checklist

- [/] Refactor `lib/features/dashboard/screens/dashboard_screen.dart` to use `CustomScrollView`.
- [/] Replace `AppBar` with a persistent, integrated header in the sliver list.
- [/] Implement the Bento Grid using `flutter_staggered_grid_view`.
- [/] Integrate the `GlassCard` wrapper for every grid item.

---

[Back: Phase 2](file:///c:/Users/Administrator/Downloads/goalmate/UI_TRANSFORMATION_PHASES/PHASE_02_WIDGET_SYSTEM.md) | [Next: Phase 4 - Motion and Soul](file:///c:/Users/Administrator/Downloads/goalmate/UI_TRANSFORMATION_PHASES/PHASE_04_MOTION_AND_SOUL.md)
