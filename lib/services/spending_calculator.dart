import '../models/subscription.dart';
import '../models/spending_summary.dart';

class SpendingCalculator {
  final List<Subscription> subscriptions;

  SpendingCalculator(this.subscriptions);

  List<Subscription> get _active => subscriptions.where((s) => s.isActive).toList();

  double get totalMonthly {
    return _active.fold(0.0, (sum, s) => sum + s.monthlyEquivalent);
  }

  double get totalYearly => totalMonthly * 12;

  Map<SubCategory, double> get categoryBreakdown {
    final map = <SubCategory, double>{};
    for (final sub in _active) {
      map[sub.category] = (map[sub.category] ?? 0) + sub.monthlyEquivalent;
    }
    return map;
  }

  Subscription? get mostExpensive {
    if (_active.isEmpty) return null;
    return _active.reduce(
      (a, b) => a.monthlyEquivalent > b.monthlyEquivalent ? a : b,
    );
  }

  /// Simulates a "last month" total that's slightly different
  /// so we can show a month-over-month delta. In a real app
  /// you'd pull from historical data.
  double get lastMonthTotal => totalMonthly * 0.92; // pretend 8% less

  double get monthOverMonthChange {
    if (lastMonthTotal == 0) return 0;
    return ((totalMonthly - lastMonthTotal) / lastMonthTotal) * 100;
  }

  /// If you switched every monthly sub to a yearly plan,
  /// most services give ~16% off. This estimates savings.
  double get potentialYearlySavings {
    final monthlyOnlyCost = _active
        .where((s) => s.billingCycle == BillingCycle.monthly)
        .fold(0.0, (sum, s) => sum + s.price);
    // typical yearly discount is about 16-20%
    return monthlyOnlyCost * 12 * 0.17;
  }

  /// Mock 6-month spending trend (current month and 5 prior)
  List<MonthSpend> get sixMonthTrend {
    final now = DateTime.now();
    return List.generate(6, (i) {
      final month = DateTime(now.year, now.month - (5 - i));
      // add some variance so the chart isn't flat
      final jitter = 1.0 + (i - 3) * 0.03 + (i.isEven ? 0.02 : -0.01);
      return MonthSpend(
        month: month,
        total: totalMonthly * jitter,
      );
    });
  }

  SpendingSummary toSummary() {
    return SpendingSummary(
      monthlyTotal: totalMonthly,
      yearlyTotal: totalYearly,
      categoryBreakdown: categoryBreakdown,
      monthOverMonthChange: monthOverMonthChange,
    );
  }
}

class MonthSpend {
  final DateTime month;
  final double total;

  const MonthSpend({required this.month, required this.total});
}
