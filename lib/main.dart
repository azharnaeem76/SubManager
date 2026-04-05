import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models/subscription.dart';
import 'data/mock_subscriptions.dart';
import 'services/notification_service.dart';
import 'screens/home_screen.dart';
import 'screens/add_subscription_screen.dart';
import 'screens/analytics_screen.dart';

void main() {
  runApp(const SubManagerApp());
}

class SubManagerApp extends StatelessWidget {
  const SubManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SubManager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF12121C),
        textTheme: GoogleFonts.interTextTheme(
          ThemeData.dark().textTheme,
        ),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00BCD4),
          secondary: Color(0xFF00E5FF),
          surface: Color(0xFF1E1E2C),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF12121C),
          elevation: 0,
          centerTitle: true,
        ),
      ),
      home: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentTab = 0;
  late List<Subscription> _subscriptions;

  @override
  void initState() {
    super.initState();
    _subscriptions = getMockSubscriptions();

    // Schedule mock notifications
    NotificationService().scheduleAllAlerts(_subscriptions);
  }

  void _addSubscription(Subscription sub) {
    setState(() => _subscriptions.add(sub));
    NotificationService().scheduleBillingReminder(sub);
  }

  void _updateSubscription(Subscription updated) {
    setState(() {
      final idx = _subscriptions.indexWhere((s) => s.id == updated.id);
      if (idx != -1) _subscriptions[idx] = updated;
    });
  }

  void _deleteSubscription(String id) {
    setState(() {
      _subscriptions.removeWhere((s) => s.id == id);
    });
    NotificationService().cancelAlertsFor(id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _currentTab,
          children: [
            HomeScreen(
              subscriptions: _subscriptions,
              onUpdate: _updateSubscription,
              onDelete: _deleteSubscription,
            ),
            AddSubscriptionScreen(onAdd: _addSubscription),
            AnalyticsScreen(subscriptions: _subscriptions),
          ],
        ),
      ),
      bottomNavigationBar: _buildNavBar(),
    );
  }

  Widget _buildNavBar() {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A28),
        border: Border(
          top: BorderSide(color: Color(0xFF2A2A3A), width: 0.5),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(0, Icons.home_rounded, 'Home'),
              _navItem(1, Icons.add_circle_outline, 'Add'),
              _navItem(2, Icons.analytics_outlined, 'Analytics'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final active = _currentTab == index;
    return GestureDetector(
      onTap: () => setState(() => _currentTab = index),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: active ? const Color(0xFF00E5FF) : Colors.white.withAlpha(80),
              size: 24,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: active ? const Color(0xFF00E5FF) : Colors.white.withAlpha(80),
                fontSize: 11,
                fontWeight: active ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
