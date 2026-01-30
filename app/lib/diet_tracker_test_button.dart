import 'package:flutter/material.dart';
import 'features/diet/screens/daily_diet_screen.dart';

/// Quick test widget to add to your existing app to access diet screens
/// Add this button anywhere in your app to test the diet tracker
class DietTrackerTestButton extends StatelessWidget {
  const DietTrackerTestButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const DailyDietScreen(),
          ),
        );
      },
      icon: const Icon(Icons.restaurant_menu),
      label: const Text('Open Diet Tracker'),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
    );
  }
}

/// Example: Add to your home screen or dashboard
/// 
/// In your existing home/dashboard screen, add:
/// 
/// ```dart
/// import 'package:goalmate/diet_tracker_test_button.dart';
/// 
/// // Inside your build method, add:
/// const DietTrackerTestButton(),
/// ```
/// 
/// Or add to a FloatingActionButton:
/// 
/// ```dart
/// floatingActionButton: FloatingActionButton.extended(
///   onPressed: () {
///     Navigator.push(
///       context,
///       MaterialPageRoute(builder: (context) => const DailyDietScreen()),
///     );
///   },
///   icon: const Icon(Icons.restaurant_menu),
///   label: const Text('Diet Tracker'),
/// ),
/// ```
