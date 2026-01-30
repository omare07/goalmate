import 'package:flutter/material.dart';
import 'package:goalmate_app/features/diet/screens/food_camera_screen.dart';

class FoodCameraButton extends StatelessWidget {
  final double size;
  final bool extended;

  const FoodCameraButton({
    super.key,
    this.size = 56.0,
    this.extended = false,
  });

  @override
  Widget build(BuildContext context) {
    if (extended) {
      return FloatingActionButton.extended(
        onPressed: () => _openCamera(context),
        icon: const Icon(Icons.camera_alt),
        label: const Text('Log Food'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      );
    }

    return FloatingActionButton(
      onPressed: () => _openCamera(context),
      backgroundColor: Theme.of(context).primaryColor,
      foregroundColor: Colors.white,
      child: const Icon(Icons.camera_alt),
    );
  }

  void _openCamera(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FoodCameraScreen()),
    );
  }
}
