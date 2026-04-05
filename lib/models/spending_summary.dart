import '../models/subscription.dart';

class SpendingSummary {
  final double monthlyTotal;
  final double yearlyTotal;
  final Map<SubCategory, double> categoryBreakdown;
  final double monthOverMonthChange; // percentage

  const SpendingSummary({
    required this.monthlyTotal,
    required this.yearlyTotal,
    required this.categoryBreakdown,
    required this.monthOverMonthChange,
  });
}
