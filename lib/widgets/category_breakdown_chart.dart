import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/subscription.dart';
import '../services/spending_calculator.dart';

class CategoryBreakdownChart extends StatelessWidget {
  final SpendingCalculator calculator;

  const CategoryBreakdownChart({super.key, required this.calculator});

  static const _catColors = <SubCategory, Color>{
    SubCategory.streaming: Color(0xFFE50914),
    SubCategory.music: Color(0xFF1DB954),
    SubCategory.cloud: Color(0xFF007AFF),
    SubCategory.productivity: Color(0xFFFFA726),
    SubCategory.fitness: Color(0xFFFF6B35),
    SubCategory.gaming: Color(0xFF107C10),
    SubCategory.news: Color(0xFF9C27B0),
    SubCategory.other: Color(0xFF78909C),
  };

  @override
  Widget build(BuildContext context) {
    final breakdown = calculator.categoryBreakdown;
    final total = calculator.totalMonthly;

    if (breakdown.isEmpty) {
      return const SizedBox.shrink();
    }

    // Sort by amount descending
    final sorted = breakdown.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2C),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'By Category',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 180,
            child: Row(
              children: [
                // Donut chart
                Expanded(
                  flex: 3,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 36,
                      sections: sorted.map((entry) {
                        final pct = (entry.value / total) * 100;
                        return PieChartSectionData(
                          color: _catColors[entry.key] ?? Colors.grey,
                          value: entry.value,
                          title: '${pct.toStringAsFixed(0)}%',
                          titleStyle: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                          radius: 40,
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Legend
                Expanded(
                  flex: 4,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: sorted.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: _catColors[entry.key] ?? Colors.grey,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                entry.key.label,
                                style: TextStyle(
                                  color: Colors.white.withAlpha(180),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            Text(
                              '\$${entry.value.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
