import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

class DietAnalyticsScreen extends ConsumerStatefulWidget {
  const DietAnalyticsScreen({super.key});

  @override
  ConsumerState<DietAnalyticsScreen> createState() => _DietAnalyticsScreenState();
}

class _DietAnalyticsScreenState extends ConsumerState<DietAnalyticsScreen> {
  String _selectedPeriod = '7days'; // 7days, 30days, 90days

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        actions: [
          PopupMenuButton<String>(
            initialValue: _selectedPeriod,
            onSelected: (value) {
              setState(() {
                _selectedPeriod = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: '7days',
                child: Text('Last 7 Days'),
              ),
              const PopupMenuItem(
                value: '30days',
                child: Text('Last 30 Days'),
              ),
              const PopupMenuItem(
                value: '90days',
                child: Text('Last 90 Days'),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Summary cards
          Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  title: 'Avg Calories',
                  value: '2,150',
                  subtitle: 'per day',
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryCard(
                  title: 'Days Logged',
                  value: '6/7',
                  subtitle: 'this week',
                  color: Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Calorie trend chart
          Text(
            'Calorie Trend',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 200,
                child: _CalorieTrendChart(period: _selectedPeriod),
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Macro distribution
          Text(
            'Macro Distribution',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 200,
                child: _MacroPieChart(),
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Streak
          Text(
            'Logging Streak',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.local_fire_department,
                    size: 64,
                    color: Colors.orange.shade400,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '6 Days',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Current Streak',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Meal Timing
          Text(
            'Average Meal Timing',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: _MealTimingChart(),
            ),
          ),
          const SizedBox(height: 24),
          // Meal Skips
          Text(
            'Meal Consistency',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: _MealSkipDetection(),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalorieTrendChart extends StatelessWidget {
  final String period;

  const _CalorieTrendChart({required this.period});

  @override
  Widget build(BuildContext context) {
    // Sample data - in real implementation, this would come from the provider
    final spots = [
      const FlSpot(0, 2100),
      const FlSpot(1, 2300),
      const FlSpot(2, 1950),
      const FlSpot(3, 2200),
      const FlSpot(4, 2150),
      const FlSpot(5, 2400),
      const FlSpot(6, 2050),
    ];

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 200,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: Colors.grey.shade200,
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toInt().toString(),
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                if (value.toInt() >= 0 && value.toInt() < days.length) {
                  return Text(
                    days[value.toInt()],
                    style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                  );
                }
                return const Text('');
              },
            ),
          ),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: Theme.of(context).primaryColor,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: Theme.of(context).primaryColor.withOpacity(0.1),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                return LineTooltipItem(
                  '${spot.y.toInt()} cal',
                  const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }
}

class _MacroPieChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: PieChart(
            PieChartData(
              sections: [
                PieChartSectionData(
                  value: 30,
                  title: '30%',
                  color: Colors.blue.shade400,
                  radius: 60,
                  titleStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                PieChartSectionData(
                  value: 40,
                  title: '40%',
                  color: Colors.orange.shade400,
                  radius: 60,
                  titleStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                PieChartSectionData(
                  value: 30,
                  title: '30%',
                  color: Colors.purple.shade400,
                  radius: 60,
                  titleStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
              sectionsSpace: 2,
              centerSpaceRadius: 40,
            ),
          ),
        ),
        const SizedBox(width: 24),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _LegendItem(color: Colors.blue.shade400, label: 'Protein'),
            const SizedBox(height: 8),
            _LegendItem(color: Colors.orange.shade400, label: 'Carbs'),
            const SizedBox(height: 8),
            _LegendItem(color: Colors.purple.shade400, label: 'Fat'),
          ],
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(label),
      ],
    );
  }
}

class _MealTimingChart extends StatelessWidget {
  const _MealTimingChart();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _TimingRow(label: 'Breakfast', time: '8:30 AM', offset: 0.2),
        const SizedBox(height: 12),
        _TimingRow(label: 'Lunch', time: '1:15 PM', offset: 0.45),
        const SizedBox(height: 12),
        _TimingRow(label: 'Dinner', time: '7:45 PM', offset: 0.8),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            Text('6 AM', style: TextStyle(fontSize: 10, color: Colors.grey)),
            Text('12 PM', style: TextStyle(fontSize: 10, color: Colors.grey)),
            Text('6 PM', style: TextStyle(fontSize: 10, color: Colors.grey)),
            Text('12 AM', style: TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
      ],
    );
  }
}

class _TimingRow extends StatelessWidget {
  final String label;
  final String time;
  final double offset;

  const _TimingRow({
    required this.label,
    required this.time,
    required this.offset,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            Text(time, style: const TextStyle(fontSize: 12, color: Colors.blue)),
          ],
        ),
        const SizedBox(height: 4),
        Stack(
          children: [
            Container(
              height: 4,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Positioned(
              left: MediaQuery.of(context).size.width * 0.7 * offset,
              child: Container(
                height: 4,
                width: 20,
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MealSkipDetection extends StatelessWidget {
  const _MealSkipDetection();

  @override
  Widget build(BuildContext context) {
    final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    // Mock data: true = meal logged, false = skip detected
    final skips = [
      [true, true, true], // Mon
      [true, false, true], // Tue (Lunch skipped)
      [true, true, true], // Wed
      [false, true, true], // Thu (Breakfast skipped)
      [true, true, true], // Fri
      [true, true, true], // Sat
      [true, true, false], // Sun (Dinner skipped)
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Detailed Consistency (Last 7 Days)',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(7, (index) {
            return Column(
              children: [
                Text(days[index], style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _MealStatusDot(status: skips[index][0]),
                const SizedBox(height: 4),
                _MealStatusDot(status: skips[index][1]),
                const SizedBox(height: 4),
                _MealStatusDot(status: skips[index][2]),
              ],
            );
          }),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _LegendItem(color: Colors.green, label: 'Logged'),
            const SizedBox(width: 16),
            _LegendItem(color: Colors.red.shade300, label: 'Skip Detected'),
          ],
        ),
      ],
    );
  }
}

class _MealStatusDot extends StatelessWidget {
  final bool status;
  const _MealStatusDot({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: status ? Colors.green : Colors.red.shade300,
        shape: BoxShape.circle,
      ),
    );
  }
}
