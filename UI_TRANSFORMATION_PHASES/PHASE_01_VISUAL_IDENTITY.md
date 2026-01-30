# Phase 01: Visual Identity & Design System

The foundation of the 2026 transformation is a refined Design System that prioritizes depth and legibility.

## Instruction Set

### 1. Color Palette Overhaul

Transform `app_colors.dart` to use high-fidelity HSL-based colors.

- **Add**: `GlassColor` tokens with low alpha (e.g., `Colors.white.withOpacity(0.05)`).
- **Add**: `AccentGradient` for primary actions.
- **Remove**: High-contrast, saturated background colors.

### 2. Typography Standard

Update `app_typography.dart` to reflect 2026 hierarchy:

- **Display Large**: 48px, Bold, -2% letter spacing.
- **Headline Medium**: 24px, Semi-Bold, -1% letter spacing.
- **Body Large**: 17px, Normal, for high readability.
- **Action Label**: Uppercase, 12px, Bold, +5% letter spacing.

### 3. Glassmorphism Utilities

Create a global `GlassCard` widget in `lib/widgets/glass_card.dart`:

```dart
class GlassCard extends StatelessWidget {
  final Widget child;
  const GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface.withOpacity(0.1),
            border: Border.all(
              color: Colors.white.withOpacity(0.1),
              width: 0.5,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
```

### 4. System-Based Adaptive Implementation

Ensure the app responds instantly to system theme changes without manual toggles.

- **Configuration**: Set `themeMode: ThemeMode.system` in `main.dart`.
- **Dynamic Context**: Use `MediaQuery.platformBrightnessOf(context)` in custom widgets like `GlassCard` to adjust opacity and blur intensity dynamically.
- **Color Transitions**: Use `AnimatedTheme` or `ThemeData.lerp` to ensure smooth cross-fading when the system switches themes.

### 5. Implementation Checklist

- [/] Refactor `AppColors` in `lib/core/theme/app_colors.dart` to support dark/light semantic pairs.
- [/] Refactor `AppTypography` in `lib/core/theme/app_typography.dart`.
- [/] Implement `GlassCard` wrapper widget with adaptive transparency.
- [/] Update `AppTheme` to apply these globally with `ThemeMode.system`.

---

[Home: Vision 2026](file:///c:/Users/Administrator/Downloads/goalmate/UI_TRANSFORMATION_PHASES/GOALMATE_2026_VISION.md) | [Next: Phase 2 - Widget System](file:///c:/Users/Administrator/Downloads/goalmate/UI_TRANSFORMATION_PHASES/PHASE_02_WIDGET_SYSTEM.md)
