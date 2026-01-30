import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/diet_goals_provider.dart';
import '../../auth/providers/auth_provider.dart';

class DietGoalsScreen extends ConsumerStatefulWidget {
  const DietGoalsScreen({super.key});

  @override
  ConsumerState<DietGoalsScreen> createState() => _DietGoalsScreenState();
}

class _DietGoalsScreenState extends ConsumerState<DietGoalsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _caloriesController;
  late TextEditingController _proteinController;
  late TextEditingController _carbsController;
  late TextEditingController _fatController;
  late TextEditingController _fiberController;
  late TextEditingController _sodiumController;
  late TextEditingController _waterController;

  bool _isLoading = false;
  bool _useMacroPercentages = false;

  @override
  void initState() {
    super.initState();
    _caloriesController = TextEditingController();
    _proteinController = TextEditingController();
    _carbsController = TextEditingController();
    _fatController = TextEditingController();
    _fiberController = TextEditingController();
    _sodiumController = TextEditingController();
    _waterController = TextEditingController();
  }

  @override
  void dispose() {
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _fiberController.dispose();
    _sodiumController.dispose();
    _waterController.dispose();
    super.dispose();
  }

  void _loadGoals() {
    final goalsAsync = ref.read(dietGoalsProvider);
    goalsAsync.whenData((goals) {
      if (goals != null) {
        _caloriesController.text = goals.dailyCalories.toString();
        _proteinController.text = goals.proteinGrams.toString();
        _carbsController.text = goals.carbohydratesGrams.toString();
        _fatController.text = goals.fatGrams.toString();
        _fiberController.text = goals.fiberGrams?.toString() ?? '';
        _sodiumController.text = goals.sodiumMg?.toString() ?? '';
        _waterController.text = goals.waterMl?.toString() ?? '';
      }
    });
  }

  Future<void> _saveGoals() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await ref.read(dietGoalsProvider.notifier).updateGoals(
            dailyCalories: int.parse(_caloriesController.text),
            proteinGrams: int.parse(_proteinController.text),
            carbohydratesGrams: int.parse(_carbsController.text),
            fatGrams: int.parse(_fatController.text),
            fiberGrams: _fiberController.text.isNotEmpty ? int.parse(_fiberController.text) : null,
            sodiumMg: _sodiumController.text.isNotEmpty ? int.parse(_sodiumController.text) : null,
            waterMl: _waterController.text.isNotEmpty ? int.parse(_waterController.text) : null,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Goals saved successfully')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving goals: $e')),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showTdeeCalculator() {
    showDialog(
      context: context,
      builder: (context) => const _TdeeCalculatorDialog(),
    ).then((result) {
      if (result != null && result is int) {
        setState(() {
          _caloriesController.text = result.toString();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final goalsAsync = ref.watch(dietGoalsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Diet Goals'),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveGoals,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ],
      ),
      body: goalsAsync.when(
        data: (goals) {
          if (goals != null && _caloriesController.text.isEmpty) {
            _loadGoals();
          }

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Daily Targets',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
                // Calories
                TextFormField(
                  controller: _caloriesController,
                  decoration: const InputDecoration(
                    labelText: 'Daily Calories',
                    suffixText: 'cal',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter daily calories';
                    }
                    if (int.tryParse(value) == null) {
                      return 'Please enter a valid number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  'Macronutrients',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
                // Protein
                TextFormField(
                  controller: _proteinController,
                  decoration: const InputDecoration(
                    labelText: 'Protein',
                    suffixText: 'g',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter protein goal';
                    }
                    if (int.tryParse(value) == null) {
                      return 'Please enter a valid number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Carbohydrates
                TextFormField(
                  controller: _carbsController,
                  decoration: const InputDecoration(
                    labelText: 'Carbohydrates',
                    suffixText: 'g',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter carbs goal';
                    }
                    if (int.tryParse(value) == null) {
                      return 'Please enter a valid number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Fat
                TextFormField(
                  controller: _fatController,
                  decoration: const InputDecoration(
                    labelText: 'Fat',
                    suffixText: 'g',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter fat goal';
                    }
                    if (int.tryParse(value) == null) {
                      return 'Please enter a valid number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  'Optional Targets',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
                // Fiber
                TextFormField(
                  controller: _fiberController,
                  decoration: const InputDecoration(
                    labelText: 'Fiber (Optional)',
                    suffixText: 'g',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                // Sodium
                TextFormField(
                  controller: _sodiumController,
                  decoration: const InputDecoration(
                    labelText: 'Sodium (Optional)',
                    suffixText: 'mg',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                // Water
                TextFormField(
                  controller: _waterController,
                  decoration: const InputDecoration(
                    labelText: 'Water (Optional)',
                    suffixText: 'ml',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 24),
                // TDEE Calculator button
                OutlinedButton.icon(
                  onPressed: _showTdeeCalculator,
                  icon: const Icon(Icons.calculate),
                  label: const Text('Calculate TDEE'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Error loading goals: $err'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(dietGoalsProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TdeeCalculatorDialog extends StatefulWidget {
  const _TdeeCalculatorDialog();

  @override
  State<_TdeeCalculatorDialog> createState() => _TdeeCalculatorDialogState();
}

class _TdeeCalculatorDialogState extends State<_TdeeCalculatorDialog> {
  final _calcFormKey = GlobalKey<FormState>();
  String _gender = 'male';
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  String _activityLevel = 'sedentary';

  @override
  void dispose() {
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  int _calculateTdee() {
    final age = int.parse(_ageController.text);
    final weight = double.parse(_weightController.text);
    final height = double.parse(_heightController.text);

    // Mifflin-St Jeor Equation
    double bmr;
    if (_gender == 'male') {
      bmr = (10 * weight) + (6.25 * height) - (5 * age) + 5;
    } else {
      bmr = (10 * weight) + (6.25 * height) - (5 * age) - 161;
    }

    double multiplier;
    switch (_activityLevel) {
      case 'sedentary':
        multiplier = 1.2;
        break;
      case 'lightly_active':
        multiplier = 1.375;
        break;
      case 'moderately_active':
        multiplier = 1.55;
        break;
      case 'very_active':
        multiplier = 1.725;
        break;
      case 'extra_active':
        multiplier = 1.9;
        break;
      default:
        multiplier = 1.2;
    }

    return (bmr * multiplier).round();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('TDEE Calculator'),
      content: SingleChildScrollView(
        child: Form(
          key: _calcFormKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: _gender,
                decoration: const InputDecoration(labelText: 'Gender'),
                items: const [
                  DropdownMenuItem(value: 'male', child: Text('Male')),
                  DropdownMenuItem(value: 'female', child: Text('Female')),
                ],
                onChanged: (value) => setState(() => _gender = value!),
              ),
              TextFormField(
                controller: _ageController,
                decoration: const InputDecoration(labelText: 'Age'),
                keyboardType: TextInputType.number,
                validator: (value) => value == null || value.isEmpty ? 'Age is required' : null,
              ),
              TextFormField(
                controller: _weightController,
                decoration: const InputDecoration(labelText: 'Weight (kg)'),
                keyboardType: TextInputType.number,
                validator: (value) => value == null || value.isEmpty ? 'Weight is required' : null,
              ),
              TextFormField(
                controller: _heightController,
                decoration: const InputDecoration(labelText: 'Height (cm)'),
                keyboardType: TextInputType.number,
                validator: (value) => value == null || value.isEmpty ? 'Height is required' : null,
              ),
              DropdownButtonFormField<String>(
                value: _activityLevel,
                decoration: const InputDecoration(labelText: 'Activity Level'),
                items: const [
                  DropdownMenuItem(value: 'sedentary', child: Text('Sedentary (Office job)')),
                  DropdownMenuItem(value: 'lightly_active', child: Text('Lightly Active (1-2 days/week)')),
                  DropdownMenuItem(value: 'moderately_active', child: Text('Moderately Active (3-5 days/week)')),
                  DropdownMenuItem(value: 'very_active', child: Text('Very Active (6-7 days/week)')),
                  DropdownMenuItem(value: 'extra_active', child: Text('Extra Active (Physical job)')),
                ],
                onChanged: (value) => setState(() => _activityLevel = value!),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_calcFormKey.currentState!.validate()) {
              Navigator.pop(context, _calculateTdee());
            }
          },
          child: const Text('Calculate'),
        ),
      ],
    );
  }
}
