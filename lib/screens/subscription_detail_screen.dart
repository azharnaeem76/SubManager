import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/subscription.dart';

class SubscriptionDetailScreen extends StatefulWidget {
  final Subscription subscription;
  final void Function(Subscription) onUpdate;
  final void Function(String) onDelete;

  const SubscriptionDetailScreen({
    super.key,
    required this.subscription,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<SubscriptionDetailScreen> createState() => _SubscriptionDetailScreenState();
}

class _SubscriptionDetailScreenState extends State<SubscriptionDetailScreen> {
  late Subscription _sub;
  late TextEditingController _notesCtrl;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _sub = widget.subscription;
    _notesCtrl = TextEditingController(text: _sub.notes);
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('MMM d, yyyy');

    return Scaffold(
      backgroundColor: const Color(0xFF12121C),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(_sub.name),
        actions: [
          IconButton(
            icon: Icon(_editing ? Icons.check : Icons.edit),
            onPressed: () {
              if (_editing) {
                // Save notes
                final updated = _sub.copyWith(notes: _notesCtrl.text);
                widget.onUpdate(updated);
                setState(() {
                  _sub = updated;
                  _editing = false;
                });
              } else {
                setState(() => _editing = true);
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Hero header
          Center(
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: _sub.color.withAlpha(40),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  _sub.iconName,
                  style: TextStyle(
                    color: _sub.color,
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              '\$${_sub.price.toStringAsFixed(2)} ${_sub.billingCycle.shortLabel}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _sub.isActive
                    ? Colors.green.withAlpha(30)
                    : Colors.red.withAlpha(30),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _sub.isActive ? 'Active' : 'Cancelled',
                style: TextStyle(
                  color: _sub.isActive ? Colors.greenAccent : Colors.redAccent,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),

          // Details card
          _detailCard([
            _row('Category', _sub.category.label),
            _row('Billing Cycle', _sub.billingCycle.label),
            _row('Monthly Equiv.', '\$${_sub.monthlyEquivalent.toStringAsFixed(2)}'),
            _row('Yearly Cost', '\$${_sub.yearlyEquivalent.toStringAsFixed(2)}'),
            _row('Next Billing', df.format(_sub.nextBillingDate)),
            _row('Start Date', df.format(_sub.startDate)),
            if (_sub.trialEndDate != null)
              _row(
                'Trial Ends',
                '${df.format(_sub.trialEndDate!)} (${_sub.trialDaysRemaining}d left)',
              ),
          ]),

          const SizedBox(height: 16),

          // Notes
          _sectionTitle('Notes'),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E2C),
              borderRadius: BorderRadius.circular(14),
            ),
            child: _editing
                ? TextField(
                    controller: _notesCtrl,
                    maxLines: 4,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Add notes...',
                      hintStyle: TextStyle(color: Colors.white.withAlpha(60)),
                      border: InputBorder.none,
                    ),
                  )
                : Text(
                    _sub.notes.isEmpty ? 'No notes' : _sub.notes,
                    style: TextStyle(
                      color: _sub.notes.isEmpty
                          ? Colors.white.withAlpha(60)
                          : Colors.white.withAlpha(180),
                      fontSize: 14,
                    ),
                  ),
          ),

          const SizedBox(height: 16),

          // Mock billing history
          _sectionTitle('Billing History'),
          _detailCard(
            List.generate(4, (i) {
              final d = DateTime(
                _sub.nextBillingDate.year,
                _sub.nextBillingDate.month - (i + 1),
                _sub.nextBillingDate.day,
              );
              return _row(df.format(d), '-\$${_sub.price.toStringAsFixed(2)}');
            }),
          ),

          const SizedBox(height: 28),

          // Cancel button
          if (_sub.isActive)
            TextButton(
              onPressed: _confirmCancel,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.red.withAlpha(80)),
                ),
              ),
              child: const Text(
                'Cancel Subscription',
                style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600),
              ),
            ),

          // Delete
          const SizedBox(height: 10),
          TextButton(
            onPressed: _confirmDelete,
            child: Text(
              'Remove from list',
              style: TextStyle(color: Colors.white.withAlpha(80), fontSize: 13),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _detailCard(List<Widget> rows) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2C),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(children: rows),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.white.withAlpha(120), fontSize: 13)),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  void _confirmCancel() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2C),
        title: const Text('Cancel Subscription?', style: TextStyle(color: Colors.white)),
        content: Text(
          'This will mark ${_sub.name} as cancelled. You can still see it in your list.',
          style: TextStyle(color: Colors.white.withAlpha(160)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () {
              final updated = _sub.copyWith(isActive: false);
              widget.onUpdate(updated);
              setState(() => _sub = updated);
              Navigator.pop(ctx);
            },
            child: const Text('Cancel It', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2C),
        title: const Text('Remove?', style: TextStyle(color: Colors.white)),
        content: Text(
          'Remove ${_sub.name} from your subscriptions?',
          style: TextStyle(color: Colors.white.withAlpha(160)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Nevermind'),
          ),
          TextButton(
            onPressed: () {
              widget.onDelete(_sub.id);
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Remove', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}
