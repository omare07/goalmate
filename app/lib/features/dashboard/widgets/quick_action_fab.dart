/// Quick Action FAB for Dashboard
///
/// Speed dial floating action button with quick action options.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:goalmate_app/features/navigation/navigation_provider.dart';
import 'package:goalmate_app/features/diet/screens/food_camera_screen.dart';
import 'package:goalmate_app/core/theme/app_spacing.dart';
import 'package:goalmate_app/services/voice_service.dart';

/// Quick action FAB with expandable menu
class QuickActionFab extends ConsumerStatefulWidget {
  const QuickActionFab({super.key});

  @override
  ConsumerState<QuickActionFab> createState() => _QuickActionFabState();
}

class _QuickActionFabState extends ConsumerState<QuickActionFab>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _expandAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _expandAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  void _onActionTap(NavigationTab tab) {
    _toggle();
    ref.read(navigationProvider.notifier).setTabByType(tab);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Expandable action buttons
        ScaleTransition(
          scale: _expandAnimation,
          child: FadeTransition(
            opacity: _expandAnimation,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _ActionButton(
                  label: 'Add Task',
                  icon: Icons.add_task,
                  color: theme.colorScheme.secondary,
                  onTap: () => _onActionTap(NavigationTab.tasks),
                ),
                const SizedBox(height: AppSpacing.md),
                _ActionButton(
                  label: 'Log Food',
                  icon: Icons.camera_alt,
                  color: theme.colorScheme.tertiary,
                  onTap: () => _onActionTap(NavigationTab.diet),
                ),
                const SizedBox(height: AppSpacing.md),
                _ActionButton(
                  label: 'Quick Note',
                  icon: Icons.note_add,
                  color: theme.colorScheme.error,
                  onTap: () => _onActionTap(NavigationTab.notes),
                ),
                const SizedBox(height: AppSpacing.md),
                _ActionButton(
                  label: 'Chat with AI',
                  icon: Icons.chat,
                  color: theme.colorScheme.primary,
                  onTap: () => _onActionTap(NavigationTab.chat),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ),
        // Main FAB
        FloatingActionButton(
          onPressed: _toggle,
          child: AnimatedRotation(
            duration: const Duration(milliseconds: 200),
            turns: _isExpanded ? 0.125 : 0,
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }
}

/// Individual action button for speed dial
class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Label chip
        Material(
          elevation: 2,
          borderRadius: AppRadius.radiusFull,
          color: theme.colorScheme.surface,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        // Icon button
        FloatingActionButton.small(
          heroTag: label,
          onPressed: onTap,
          backgroundColor: color,
          foregroundColor: theme.colorScheme.onPrimary,
          child: Icon(icon),
        ),
      ],
    );
  }
}
