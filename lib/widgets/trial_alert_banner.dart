import 'package:flutter/material.dart';
import '../models/subscription.dart';

class TrialAlertBanner extends StatelessWidget {
  final List<Subscription> subscriptions;

  const TrialAlertBanner({super.key, required this.subscriptions});

  @override
  Widget build(BuildContext context) {
    final expiringSoon = subscriptions
        .where((s) => s.isActive && s.isInTrial && s.trialDaysRemaining <= 7)
        .toList()
      ..sort((a, b) => a.trialDaysRemaining.compareTo(b.trialDaysRemaining));

    if (expiringSoon.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.orange.withAlpha(30),
            Colors.deepOrange.withAlpha(20),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.orange.withAlpha(60)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 18),
              const SizedBox(width: 8),
              const Text(
                'Trial Alerts',
                style: TextStyle(
                  color: Colors.orange,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...expiringSoon.map((sub) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: sub.color.withAlpha(40),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          sub.iconName,
                          style: TextStyle(
                            color: sub.color,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        sub.name,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: sub.trialDaysRemaining <= 3
                            ? Colors.red.withAlpha(40)
                            : Colors.orange.withAlpha(30),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${sub.trialDaysRemaining}d left',
                        style: TextStyle(
                          color: sub.trialDaysRemaining <= 3
                              ? Colors.redAccent
                              : Colors.orange,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
