import 'package:flutter/material.dart';
import '../services/spending_calculator.dart';

class MonthlyYearlyComparison extends StatelessWidget {
  final SpendingCalculator calculator;

  const MonthlyYearlyComparison({super.key, required this.calculator});

  @override
  Widget build(BuildContext context) {
    final monthlyAnnualized = calculator.totalMonthly * 12;
    final savings = calculator.potentialYearlySavings;
    final yearlyIfSwitched = monthlyAnnualized - savings;

    // For the bar widths
    final maxVal = monthlyAnnualized;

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
            'Monthly vs Yearly Plans',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'What if you switched monthly subs to yearly?',
            style: TextStyle(
              color: Colors.white.withAlpha(100),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 20),

          // Paying monthly bar
          _comparisonBar(
            label: 'Paying Monthly',
            amount: monthlyAnnualized,
            maxAmount: maxVal,
            color: const Color(0xFFFF6B6B),
          ),
          const SizedBox(height: 14),

          // Yearly switch bar
          _comparisonBar(
            label: 'Switch to Yearly',
            amount: yearlyIfSwitched,
            maxAmount: maxVal,
            color: const Color(0xFF00E5FF),
          ),
          const SizedBox(height: 18),

          // Savings callout
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF00E5FF).withAlpha(15),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFF00E5FF).withAlpha(40),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.savings_outlined,
                  color: Color(0xFF00E5FF),
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  'Potential savings: \$${savings.toStringAsFixed(0)}/year',
                  style: const TextStyle(
                    color: Color(0xFF00E5FF),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _comparisonBar({
    required String label,
    required double amount,
    required double maxAmount,
    required Color color,
  }) {
    final fraction = maxAmount > 0 ? (amount / maxAmount).clamp(0.0, 1.0) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(color: Colors.white.withAlpha(160), fontSize: 13),
            ),
            Text(
              '\$${amount.toStringAsFixed(0)}/yr',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 10,
            backgroundColor: Colors.white.withAlpha(15),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}
