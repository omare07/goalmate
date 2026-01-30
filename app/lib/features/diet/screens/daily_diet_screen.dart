import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:goalmate_app/features/diet/providers/diet_goals_provider.dart';
import 'package:goalmate_app/features/diet/providers/meals_provider.dart';
import 'package:goalmate_app/features/diet/providers/daily_totals_provider.dart';
import 'package:goalmate_app/features/diet/widgets/calorie_progress_ring.dart';
import 'package:goalmate_app/features/diet/widgets/macro_breakdown_card.dart';
import 'package:goalmate_app/features/diet/widgets/meal_section_card.dart';
import 'package:goalmate_app/features/diet/widgets/food_logging_modal.dart';
import 'package:goalmate_app/features/chat/providers/conversation_provider.dart';
import 'package:goalmate_app/widgets/food_camera_button.dart';
import 'package:goalmate_app/widgets/voice_recording_overlay.dart';
import 'package:goalmate_app/widgets/voice_transcription_editor.dart';
import 'package:goalmate_app/services/voice_service.dart';

import 'package:goalmate_app/features/diet/screens/diet_analytics_screen.dart';
import 'package:goalmate_app/features/diet/screens/diet_goals_screen.dart';
import 'package:goalmate_app/features/diet/screens/food_history_screen.dart';

class DailyDietScreen extends ConsumerStatefulWidget {
  const DailyDietScreen({super.key});

  @override
  ConsumerState<DailyDietScreen> createState() => _DailyDietScreenState();
}

class _DailyDietScreenState extends ConsumerState<DailyDietScreen> {
  DateTime _selectedDate = DateTime.now();

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  void _showFoodLoggingModal(String mealType) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FoodLoggingModal(
        mealType: mealType,
        onMealLogged: () {
          // Refresh meals and daily totals
          ref.read(mealsProvider(date: _formatDate(_selectedDate)).notifier).refreshMeals();
          ref.read(dailyTotalsProvider(date: _formatDate(_selectedDate)).notifier).refreshTotals();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final goalsAsync = ref.watch(dietGoalsProvider);
    final mealsAsync = ref.watch(mealsProvider(date: _formatDate(_selectedDate)));
    final totalsAsync = ref.watch(dailyTotalsProvider(date: _formatDate(_selectedDate)));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Diet Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const FoodHistoryScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              if (picked != null) {
                setState(() {
                  _selectedDate = picked;
                });
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const DietAnalyticsScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const DietGoalsScreen()),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(mealsProvider(date: _formatDate(_selectedDate)));
          ref.invalidate(dailyTotalsProvider(date: _formatDate(_selectedDate)));
        },
        child: ListView(
          padding: const EdgeInsets.only(bottom: 80),
          children: [
            const SizedBox(height: 16),
            // Date selector
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () {
                      setState(() {
                        _selectedDate = _selectedDate.subtract(const Duration(days: 1));
                      });
                    },
                  ),
                  Text(
                    _formatDisplayDate(_selectedDate),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: _selectedDate.isBefore(DateTime.now())
                        ? () {
                            setState(() {
                              _selectedDate = _selectedDate.add(const Duration(days: 1));
                            });
                          }
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Calorie progress ring
            goalsAsync.when(
              data: (goals) {
                final calorieGoal = goals?.dailyCalories.toDouble() ?? 2000;
                final consumed = totalsAsync.value?.totalCalories ?? 0;
                
                return Center(
                  child: CalorieProgressRing(
                    consumed: consumed,
                    goal: calorieGoal,
                  ),
                );
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (err, stack) => Center(
                child: Text('Error loading goals: $err'),
              ),
            ),
            const SizedBox(height: 24),
            // Macro breakdown
            goalsAsync.when(
              data: (goals) {
                if (goals == null) {
                  return const SizedBox.shrink();
                }
                final totals = totalsAsync.value;
                return Column(
                  children: [
                    MacroBreakdownCard(
                      proteinConsumed: totals?.totalProtein ?? 0,
                      proteinGoal: goals.proteinGrams.toDouble(),
                      carbsConsumed: totals?.totalCarbohydrates ?? 0,
                      carbsGoal: goals.carbohydratesGrams.toDouble(),
                      fatConsumed: totals?.totalFat ?? 0,
                      fatGoal: goals.fatGrams.toDouble(),
                    ),
                    const SizedBox(height: 16),
                    _WaterIntakeCard(
                      consumed: totals?.totalWater ?? 0,
                      goal: (goals.waterMl ?? 2000).toDouble(),
                      onAdd: (amount) {
                        // TODO: Implement water logging
                      },
                    ),
                    const SizedBox(height: 16),
                    _MicronutrientCard(
                      fiberConsumed: totals?.totalFiber ?? 0,
                      fiberGoal: (goals.fiberGrams ?? 30).toDouble(),
                      sodiumConsumed: totals?.totalSodium ?? 0,
                      sodiumGoal: (goals.sodiumMg ?? 2300).toDouble(),
                    ),
                  ],
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (err, stack) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 24),
            // Next meal recommendation
            const _NextMealRecommendation(),
            const SizedBox(height: 24),
            // Meals section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Meals',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            const SizedBox(height: 8),
            mealsAsync.when(
              data: (meals) {
                final breakfastMeal = meals.where((m) => m.mealType.toLowerCase() == 'breakfast').firstOrNull;
                final lunchMeal = meals.where((m) => m.mealType.toLowerCase() == 'lunch').firstOrNull;
                final dinnerMeal = meals.where((m) => m.mealType.toLowerCase() == 'dinner').firstOrNull;
                final snackMeals = meals.where((m) => m.mealType.toLowerCase() == 'snack').toList();

                return Column(
                  children: [
                    MealSectionCard(
                      meal: breakfastMeal,
                      mealType: 'breakfast',
                      onAddFood: () => _showFoodLoggingModal('breakfast'),
                      onEdit: () => _showFoodLoggingModal('breakfast'),
                    ),
                    MealSectionCard(
                      meal: lunchMeal,
                      mealType: 'lunch',
                      onAddFood: () => _showFoodLoggingModal('lunch'),
                      onEdit: () => _showFoodLoggingModal('lunch'),
                    ),
                    MealSectionCard(
                      meal: dinnerMeal,
                      mealType: 'dinner',
                      onAddFood: () => _showFoodLoggingModal('dinner'),
                      onEdit: () => _showFoodLoggingModal('dinner'),
                    ),
                    MealSectionCard(
                      meal: snackMeals.isNotEmpty ? snackMeals.first : null,
                      mealType: 'snack',
                      onAddFood: () => _showFoodLoggingModal('snack'),
                      onEdit: () => _showFoodLoggingModal('snack'),
                    ),
                  ],
                );
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (err, stack) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text('Error loading meals: $err'),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: const FoodCameraButton(extended: true),
    );
  }

  void _handleVoiceTranscription(String text) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => VoiceTranscriptionEditor(
        initialText: text,
        onConfirm: (editedText) {
          Navigator.pop(context);
          // For now, send to the global chat state as a food log request
          ref.read(chatStateProvider.notifier).sendMessage(
            'global', // Use a default/global conversation
            'I ate: $editedText',
          );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Processing your food log...')),
          );
        },
        onCancel: () {
          Navigator.pop(context);
          ref.read(voiceProvider.notifier).reset();
        },
      ),
    );
  }

  String _formatDisplayDate(DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return 'Today';
    } else if (date.year == now.year && date.month == now.month && date.day == now.day - 1) {
      return 'Yesterday';
    } else {
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    }
  }
}

class _WaterIntakeCard extends StatelessWidget {
  final double consumed;
  final double goal;
  final Function(double) onAdd;

  const _WaterIntakeCard({
    required this.consumed,
    required this.goal,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (consumed / goal).clamp(0.0, 1.0);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.water_drop, color: Colors.blue),
                    const SizedBox(width: 8),
                    Text(
                      'Water Intake',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                Text(
                  '${consumed.toInt()} / ${goal.toInt()} ml',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.blue.withOpacity(0.1),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
              borderRadius: BorderRadius.circular(4),
              minHeight: 8,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _WaterButton(label: '+250ml', onDelayed: () => onAdd(250)),
                _WaterButton(label: '+500ml', onDelayed: () => onAdd(500)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WaterButton extends StatelessWidget {
  final String label;
  final VoidCallback onDelayed;

  const _WaterButton({required this.label, required this.onDelayed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onDelayed,
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        visualDensity: VisualDensity.compact,
      ),
      child: Text(label),
    );
  }
}

class _MicronutrientCard extends StatelessWidget {
  final double fiberConsumed;
  final double fiberGoal;
  final double sodiumConsumed;
  final double sodiumGoal;

  const _MicronutrientCard({
    required this.fiberConsumed,
    required this.fiberGoal,
    required this.sodiumConsumed,
    required this.sodiumGoal,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Micronutrients',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _MicroProgress(
                    label: 'Fiber',
                    consumed: fiberConsumed,
                    goal: fiberGoal,
                    unit: 'g',
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: _MicroProgress(
                    label: 'Sodium',
                    consumed: sodiumConsumed,
                    goal: sodiumGoal,
                    unit: 'mg',
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MicroProgress extends StatelessWidget {
  final String label;
  final double consumed;
  final double goal;
  final String unit;
  final Color color;

  const _MicroProgress({
    required this.label,
    required this.consumed,
    required this.goal,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (consumed / goal).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 12)),
            Text('${consumed.toInt()}${unit}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: color.withOpacity(0.1),
          valueColor: AlwaysStoppedAnimation<Color>(color),
          borderRadius: BorderRadius.circular(2),
          minHeight: 4,
        ),
        const SizedBox(height: 2),
        Text('Goal: ${goal.toInt()}${unit}', style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
      ],
    );
  }
}

class _NextMealRecommendation extends StatelessWidget {
  const _NextMealRecommendation();

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      color: Theme.of(context).primaryColor.withOpacity(0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Theme.of(context).primaryColor.withOpacity(0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb_outline, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Next Meal Recommendation',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Based on your goals, a high-protein lunch around 1:00 PM would be ideal.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 8),
            const Text(
              'Suggested: Grilled Chicken Salad or Quinoa Bowl.',
              style: TextStyle(fontSize: 13, fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }
}
