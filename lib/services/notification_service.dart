import '../models/subscription.dart';

/// Simulated notification service.
/// In production you'd wire this up to flutter_local_notifications
/// with platform channels. For now we just track what *would* fire.
class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final List<ScheduledAlert> _scheduled = [];

  List<ScheduledAlert> get scheduledAlerts => List.unmodifiable(_scheduled);

  void scheduleTrialExpiryAlert(Subscription sub) {
    if (sub.trialEndDate == null) return;

    final alertDate = sub.trialEndDate!.subtract(const Duration(days: 3));
    final alert = ScheduledAlert(
      subscriptionId: sub.id,
      title: '${sub.name} trial ending soon',
      body: 'Your free trial expires in 3 days. Cancel before ${_formatDate(sub.trialEndDate!)} to avoid charges.',
      scheduledFor: alertDate,
      type: AlertType.trialExpiring,
    );

    _scheduled.add(alert);
    print('[NotificationService] Scheduled trial alert: ${alert.title} for ${alert.scheduledFor}');
  }

  void scheduleBillingReminder(Subscription sub) {
    final alertDate = sub.nextBillingDate.subtract(const Duration(days: 1));
    final alert = ScheduledAlert(
      subscriptionId: sub.id,
      title: '${sub.name} billing tomorrow',
      body: '\$${sub.price.toStringAsFixed(2)} will be charged for ${sub.name}.',
      scheduledFor: alertDate,
      type: AlertType.upcomingBilling,
    );

    _scheduled.add(alert);
    print('[NotificationService] Scheduled billing reminder: ${alert.title} for ${alert.scheduledFor}');
  }

  void scheduleAllAlerts(List<Subscription> subs) {
    _scheduled.clear();
    for (final sub in subs.where((s) => s.isActive)) {
      if (sub.trialEndDate != null) {
        scheduleTrialExpiryAlert(sub);
      }
      scheduleBillingReminder(sub);
    }
    print('[NotificationService] ${_scheduled.length} alerts scheduled total.');
  }

  void cancelAlertsFor(String subscriptionId) {
    _scheduled.removeWhere((a) => a.subscriptionId == subscriptionId);
    print('[NotificationService] Cancelled alerts for sub $subscriptionId');
  }

  String _formatDate(DateTime d) => '${d.month}/${d.day}/${d.year}';
}

enum AlertType { trialExpiring, upcomingBilling }

class ScheduledAlert {
  final String subscriptionId;
  final String title;
  final String body;
  final DateTime scheduledFor;
  final AlertType type;

  const ScheduledAlert({
    required this.subscriptionId,
    required this.title,
    required this.body,
    required this.scheduledFor,
    required this.type,
  });
}
