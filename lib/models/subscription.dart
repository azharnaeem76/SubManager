import 'package:flutter/material.dart';

enum BillingCycle { weekly, monthly, yearly }

enum SubCategory {
  streaming,
  music,
  cloud,
  productivity,
  fitness,
  gaming,
  news,
  other,
}

// Friendly labels for display
extension BillingCycleLabel on BillingCycle {
  String get label {
    switch (this) {
      case BillingCycle.weekly:
        return 'Weekly';
      case BillingCycle.monthly:
        return 'Monthly';
      case BillingCycle.yearly:
        return 'Yearly';
    }
  }

  String get shortLabel {
    switch (this) {
      case BillingCycle.weekly:
        return '/wk';
      case BillingCycle.monthly:
        return '/mo';
      case BillingCycle.yearly:
        return '/yr';
    }
  }
}

extension SubCategoryLabel on SubCategory {
  String get label {
    switch (this) {
      case SubCategory.streaming:
        return 'Streaming';
      case SubCategory.music:
        return 'Music';
      case SubCategory.cloud:
        return 'Cloud';
      case SubCategory.productivity:
        return 'Productivity';
      case SubCategory.fitness:
        return 'Fitness';
      case SubCategory.gaming:
        return 'Gaming';
      case SubCategory.news:
        return 'News';
      case SubCategory.other:
        return 'Other';
    }
  }

  IconData get icon {
    switch (this) {
      case SubCategory.streaming:
        return Icons.play_circle_outline;
      case SubCategory.music:
        return Icons.music_note;
      case SubCategory.cloud:
        return Icons.cloud_outlined;
      case SubCategory.productivity:
        return Icons.work_outline;
      case SubCategory.fitness:
        return Icons.fitness_center;
      case SubCategory.gaming:
        return Icons.sports_esports;
      case SubCategory.news:
        return Icons.article_outlined;
      case SubCategory.other:
        return Icons.category_outlined;
    }
  }
}

class Subscription {
  final String id;
  final String name;
  final double price;
  final BillingCycle billingCycle;
  final SubCategory category;
  final DateTime nextBillingDate;
  final DateTime startDate;
  final String iconName;
  final Color color;
  final bool isActive;
  final DateTime? trialEndDate;
  final String notes;

  const Subscription({
    required this.id,
    required this.name,
    required this.price,
    required this.billingCycle,
    required this.category,
    required this.nextBillingDate,
    required this.startDate,
    required this.iconName,
    required this.color,
    this.isActive = true,
    this.trialEndDate,
    this.notes = '',
  });

  // What this sub costs per month, normalized
  double get monthlyEquivalent {
    switch (billingCycle) {
      case BillingCycle.weekly:
        return price * 4.33;
      case BillingCycle.monthly:
        return price;
      case BillingCycle.yearly:
        return price / 12;
    }
  }

  double get yearlyEquivalent => monthlyEquivalent * 12;

  bool get isInTrial {
    if (trialEndDate == null) return false;
    return DateTime.now().isBefore(trialEndDate!);
  }

  int get trialDaysRemaining {
    if (trialEndDate == null) return 0;
    final diff = trialEndDate!.difference(DateTime.now()).inDays;
    return diff < 0 ? 0 : diff;
  }

  Subscription copyWith({
    String? id,
    String? name,
    double? price,
    BillingCycle? billingCycle,
    SubCategory? category,
    DateTime? nextBillingDate,
    DateTime? startDate,
    String? iconName,
    Color? color,
    bool? isActive,
    DateTime? trialEndDate,
    String? notes,
  }) {
    return Subscription(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      billingCycle: billingCycle ?? this.billingCycle,
      category: category ?? this.category,
      nextBillingDate: nextBillingDate ?? this.nextBillingDate,
      startDate: startDate ?? this.startDate,
      iconName: iconName ?? this.iconName,
      color: color ?? this.color,
      isActive: isActive ?? this.isActive,
      trialEndDate: trialEndDate ?? this.trialEndDate,
      notes: notes ?? this.notes,
    );
  }
}
