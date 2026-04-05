import 'package:flutter/material.dart';
import '../models/subscription.dart';
import '../services/spending_calculator.dart';
import '../widgets/spending_overview.dart';
import '../widgets/trial_alert_banner.dart';
import '../widgets/upcoming_bills.dart';
import '../widgets/subscription_card.dart';
import 'subscription_detail_screen.dart';

enum SortMode { price, name, nextBilling }

class HomeScreen extends StatefulWidget {
  final List<Subscription> subscriptions;
  final void Function(Subscription) onUpdate;
  final void Function(String) onDelete;

  const HomeScreen({
    super.key,
    required this.subscriptions,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  SortMode _sort = SortMode.nextBilling;

  List<Subscription> get _sorted {
    final list = List<Subscription>.from(widget.subscriptions);
    switch (_sort) {
      case SortMode.price:
        list.sort((a, b) => b.price.compareTo(a.price));
      case SortMode.name:
        list.sort((a, b) => a.name.compareTo(b.name));
      case SortMode.nextBilling:
        list.sort((a, b) => a.nextBillingDate.compareTo(b.nextBillingDate));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final calc = SpendingCalculator(widget.subscriptions);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: SpendingOverview(calculator: calc),
        ),
        SliverToBoxAdapter(
          child: TrialAlertBanner(subscriptions: widget.subscriptions),
        ),
        SliverToBoxAdapter(
          child: UpcomingBills(subscriptions: widget.subscriptions),
        ),
        // Sort header
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'All Subscriptions',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                _sortDropdown(),
              ],
            ),
          ),
        ),
        // Subscription list
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final sub = _sorted[index];
              return SubscriptionCard(
                subscription: sub,
                onTap: () => _openDetail(sub),
              );
            },
            childCount: _sorted.length,
          ),
        ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 90)),
      ],
    );
  }

  Widget _sortDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<SortMode>(
          value: _sort,
          dropdownColor: const Color(0xFF2A2A3A),
          iconEnabledColor: Colors.white54,
          style: TextStyle(color: Colors.white.withAlpha(180), fontSize: 13),
          items: const [
            DropdownMenuItem(value: SortMode.nextBilling, child: Text('By Date')),
            DropdownMenuItem(value: SortMode.price, child: Text('By Price')),
            DropdownMenuItem(value: SortMode.name, child: Text('By Name')),
          ],
          onChanged: (v) {
            if (v != null) setState(() => _sort = v);
          },
        ),
      ),
    );
  }

  void _openDetail(Subscription sub) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SubscriptionDetailScreen(
          subscription: sub,
          onUpdate: widget.onUpdate,
          onDelete: widget.onDelete,
        ),
      ),
    );
  }
}
