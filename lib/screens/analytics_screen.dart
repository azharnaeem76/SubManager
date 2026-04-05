import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/subscription.dart';
import '../services/spending_calculator.dart';
import '../widgets/category_breakdown_chart.dart';
import '../widgets/monthly_yearly_comparison.dart';

class AnalyticsScreen extends StatelessWidget {
  final List<Subscription> subscriptions;

  const AnalyticsScreen({super.key, required this.subscriptions});

  @override
  Widget build(BuildContext context) {
    final calc = SpendingCalculator(subscriptions);
    final trend = calc.sixMonthTrend;

    return ListView(
      padding: const EdgeInsets.only(top: 12, bottom: 100),
      children: [
        CategoryBreakdownChart(calculator: calc),
        MonthlyYearlyComparison(calculator: calc),
        _spendingTrendCard(trend),
        _savingsInsights(calc),
      ],
    );
  }

  Widget _spendingTrendCard(List<MonthSpend> trend) {
    if (trend.isEmpty) return const SizedBox.shrink();

    final maxY = trend.map((e) => e.total).reduce((a, b) => a > b ? a : b);
    final minY = trend.map((e) => e.total).reduce((a, b) => a < b ? a : b);
    final padding = (maxY - minY) * 0.3;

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
            '6-Month Trend',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: (maxY - minY) / 3,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: Colors.white.withAlpha(10),
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 45,
                      getTitlesWidget: (value, meta) => Text(
                        '\$${value.toInt()}',
                        style: TextStyle(color: Colors.white.withAlpha(60), fontSize: 10),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= trend.length) return const Text('');
                        return Text(
                          DateFormat('MMM').format(trend[idx].month),
                          style: TextStyle(color: Colors.white.withAlpha(80), fontSize: 10),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minY: minY - padding,
                maxY: maxY + padding,
                lineBarsData: [
                  LineChartBarData(
                    spots: trend.asMap().entries.map((e) {
                      return FlSpot(e.key.toDouble(), e.value.total);
                    }).toList(),
                    isCurved: true,
                    color: const Color(0xFF00E5FF),
                    barWidth: 2.5,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, pct, bar, idx) {
                        return FlDotCirclePainter(
                          radius: 3,
                          color: const Color(0xFF00E5FF),
                          strokeWidth: 0,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: const Color(0xFF00E5FF).withAlpha(20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _savingsInsights(SpendingCalculator calc) {
    final savings = calc.potentialYearlySavings;
    final most = calc.mostExpensive;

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
            'Potential Savings',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          _insightRow(
            Icons.swap_horiz,
            'Switch to yearly plans',
            'Save ~\$${savings.toStringAsFixed(0)}/year',
            const Color(0xFF00E5FF),
          ),
          const SizedBox(height: 10),
          if (most != null)
            _insightRow(
              Icons.trending_up,
              'Biggest expense: ${most.name}',
              '\$${most.monthlyEquivalent.toStringAsFixed(2)}/mo',
              Colors.orange,
            ),
          const SizedBox(height: 10),
          _insightRow(
            Icons.pie_chart_outline,
            'Total active subscriptions',
            '${calc.subscriptions.where((s) => s.isActive).length} services',
            Colors.purple,
          ),
        ],
      ),
    );
  }

  Widget _insightRow(IconData icon, String title, String subtitle, Color accent) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: accent.withAlpha(25),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: accent, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
              ),
              Text(
                subtitle,
                style: TextStyle(color: accent, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
