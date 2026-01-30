import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/meals_provider.dart';

class FoodRecognitionResultsScreen extends ConsumerStatefulWidget {
  final String imagePath;

  const FoodRecognitionResultsScreen({super.key, required this.imagePath});

  @override
  ConsumerState<FoodRecognitionResultsScreen> createState() => _FoodRecognitionResultsScreenState();
}

class _FoodRecognitionResultsScreenState extends ConsumerState<FoodRecognitionResultsScreen> {
  bool _isAnalyzing = true;
  bool _showClarification = false;
  bool _isPrecisionMode = false;

  // Mock results
  final List<Map<String, dynamic>> _detectedItems = [
    {'name': 'Grilled Chicken Breast', 'amount': '6oz', 'confidence': 0.78, 'calories': 280, 'protein': 52, 'carbs': 0, 'fat': 7},
    {'name': 'Steamed Broccoli', 'amount': '1 cup', 'confidence': 0.92, 'calories': 55, 'protein': 4, 'carbs': 11, 'fat': 0},
    {'name': 'Rice (Type unclear)', 'amount': '1 cup', 'confidence': 0.54, 'calories': 150, 'protein': 3, 'carbs': 37, 'fat': 1},
  ];

  @override
  void initState() {
    super.initState();
    _analyzeImage();
  }

  Future<void> _analyzeImage() async {
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() {
        _isAnalyzing = false;
        // Trigger clarification if any item has low confidence
        _showClarification = _detectedItems.any((item) => item['confidence'] < 0.7);
      });
    }
  }

  void _logMeal() {
    // In a real app, this would log to the mealsProvider
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Meal logged successfully!')),
    );
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analysis Results'),
      ),
      body: _isAnalyzing ? _buildAnalyzingView() : _buildResultsView(),
      bottomNavigationBar: _isAnalyzing ? null : _buildBottomActions(),
    );
  }

  Widget _buildAnalyzingView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 200,
            height: 200,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(File(widget.imagePath), fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 32),
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          const Text('Analyzing your meal...', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Identifying ingredients and portions', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildResultsView() {
    if (_isPrecisionMode) return _buildPrecisionMode();
    if (_showClarification) return _buildClarificationView();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Thumbnail & Summary
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SRectImage(path: widget.imagePath),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Estimated Total', style: TextStyle(fontSize: 14, color: Colors.grey)),
                  const Text('485 calories', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('Protein: 52g | Carbs: 48g | Fat: 8g', style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text('Detected Items', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const Divider(),
        ..._detectedItems.map((item) => _buildItemTile(item)),
        const SizedBox(height: 32),
        // Accuracy upsell
        _buildAccuracyUpsell(),
      ],
    );
  }

  Widget _buildItemTile(Map<String, dynamic> item) {
    final bool isLowConfidence = item['confidence'] < 0.7;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            isLowConfidence ? Icons.warning_amber_rounded : Icons.check_circle_outline,
            color: isLowConfidence ? Colors.orange : Colors.green,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['name'], style: const TextStyle(fontWeight: FontWeight.w500)),
                Text(
                  'Approximately ${item['amount']} (Confidence: ${(item['confidence'] * 100).toInt()}%)',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          Text('${item['calories']} cal', style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildClarificationView() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Icon(Icons.help_outline, size: 48, color: Colors.blue),
        const SizedBox(height: 16),
        const Text(
          'Some Items Need Clarification',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          "We're not quite sure about some items in your photo. Help us be more accurate.",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 32),
        _buildOptionGroup('Rice type', ['White Rice', 'Brown Rice', 'Cauliflower Rice']),
        const SizedBox(height: 24),
        _buildOptionGroup('Sauce on chicken', ['None / Dry', 'Olive Oil', 'Butter / Creamy']),
        const SizedBox(height: 48),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _showClarification = false),
                child: const Text('Use Best Estimate'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  // Apply clarifies and show results
                  setState(() {
                    _showClarification = false;
                    _detectedItems[2]['name'] = 'Brown Rice';
                    _detectedItems[2]['confidence'] = 1.0;
                  });
                },
                child: const Text('Confirm'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPrecisionMode() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Icon(Icons.scale, color: Colors.blue),
            const SizedBox(width: 12),
            Text('Precision Entry Mode', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 8),
        const Text('Enter exact weights for maximum accuracy.', style: TextStyle(color: Colors.grey)),
        const SizeBox(height: 24),
        ..._detectedItems.map((item) => _buildPrecisionInput(item)),
        const SizedBox(height: 24),
        TextButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.add),
          label: const Text('Add Ingredient I Don\'t See'),
        ),
        const SizedBox(height: 32),
        ElevatedButton(
          onPressed: _logMeal,
          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
          child: const Text('Calculate & Log This Meal'),
        ),
        TextButton(
          onPressed: () => setState(() => _isPrecisionMode = false),
          child: const Text('Back to Estimates'),
        ),
      ],
    );
  }

  Widget _buildPrecisionInput(Map<String, dynamic> item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Weight',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              DropdownButton<String>(
                value: 'grams',
                items: ['grams', 'oz', 'cups', 'tbsp'].map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                onChanged: (_) {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOptionGroup(String title, List<String> options) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: options.map((opt) => ChoiceChip(
            label: Text(opt),
            selected: false,
            onSelected: (_) {},
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildAccuracyUpsell() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          const Text('Want More Accuracy?', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('Our estimate: 485 cal (±50 cal range)', style: TextStyle(fontSize: 12)),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => setState(() => _isPrecisionMode = true),
            child: const Text('Weigh Ingredients'),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: _logMeal,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('Log This Meal', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}

class SRectImage extends StatelessWidget {
  final String path;
  const SRectImage({super.key, required this.path});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        image: DecorationImage(image: FileImage(File(path)), fit: BoxFit.cover),
      ),
    );
  }
}

class SizeBox extends StatelessWidget {
  final double height;
  const SizeBox({super.key, required this.height});
  @override
  Widget build(BuildContext context) => SizedBox(height: height);
}
