import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BarcodeResultsScreen extends ConsumerStatefulWidget {
  final String barcode;

  const BarcodeResultsScreen({super.key, required this.barcode});

  @override
  ConsumerState<BarcodeResultsScreen> createState() => _BarcodeResultsScreenState();
}

class _BarcodeResultsScreenState extends ConsumerState<BarcodeResultsScreen> {
  int _servings = 1;
  bool _isLoading = true;

  // Mock product data
  Map<String, dynamic>? _product;

  @override
  void initState() {
    super.initState();
    _lookupBarcode();
  }

  Future<void> _lookupBarcode() async {
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      setState(() {
        _product = {
          'name': 'Chobani Greek Yogurt - Vanilla',
          'brand': 'Chobani',
          'servingSize': '1 container (150g)',
          'calories': 140,
          'protein': 12,
          'carbs': 20,
          'fat': 0,
        };
        _isLoading = false;
      });
    }
  }

  void _logFood() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Food logged successfully!')),
    );
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Barcode Scanned'),
      ),
      body: _isLoading ? _buildLoading() : _buildResults(),
      bottomNavigationBar: _isLoading ? null : _buildBottomActions(),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Querying nutrition databases...'),
        ],
      ),
    );
  }

  Widget _buildResults() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _product!['name'],
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text('Brand: ${_product!['brand']}', style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 8),
                Text('Serving Size: ${_product!['servingSize']}'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text('How many did you eat?', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _CounterButton(
              icon: Icons.remove,
              onPressed: () => setState(() => _servings = (_servings > 1) ? _servings - 1 : 1),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text('$_servings', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            ),
            _CounterButton(
              icon: Icons.add,
              onPressed: () => setState(() => _servings++),
            ),
          ],
        ),
        const SizedBox(height: 32),
        const Divider(),
        const SizedBox(height: 16),
        const Text('Nutrition per serving:', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _NutrientInfo(label: 'Calories', value: '${_product!['calories'] * _servings}'),
            _NutrientInfo(label: 'Protein', value: '${_product!['protein'] * _servings}g'),
            _NutrientInfo(label: 'Carbs', value: '${_product!['carbs'] * _servings}g'),
            _NutrientInfo(label: 'Fat', value: '${_product!['fat'] * _servings}g'),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomActions() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: _logFood,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('Log This Food', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}

class _CounterButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _CounterButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        shape: const CircleBorder(),
        padding: const EdgeInsets.all(12),
      ),
      child: Icon(icon),
    );
  }
}

class _NutrientInfo extends StatelessWidget {
  final String label;
  final String value;

  const _NutrientInfo({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
