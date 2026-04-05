# SubManager

Subscription tracker that monitors recurring payments, alerts on expiring trials, and visualizes monthly vs yearly spending breakdowns.

## Features

- Track all recurring subscriptions in one place
- Trial expiry alerts so you never get charged unexpectedly
- Monthly vs yearly spending comparison
- Category breakdown charts
- Upcoming billing timeline
- Potential savings calculator
- Spending trends over 6 months
- Add, edit, and cancel subscriptions

## Tech Stack

| Technology | Purpose |
|---|---|
| **Flutter** | Cross-platform UI framework |
| **fl_chart** | Charts and data visualization |
| **Hive** | Lightweight local database |
| **Flutter Local Notifications** | Trial expiry and billing reminders |
| **Google Fonts** | Typography |
| **Intl** | Date and currency formatting |

## Screenshots

<!-- Add screenshots here -->

## Getting Started

### Prerequisites

- Flutter SDK ^3.9.0
- Dart SDK

### Installation

```bash
git clone https://github.com/azharnaeem76/SubManager.git
cd SubManager
flutter pub get
flutter run
```

## Folder Structure

```
lib/
├── main.dart
├── data/
│   └── mock_subscriptions.dart
├── models/
│   ├── spending_summary.dart
│   └── subscription.dart
├── screens/
│   ├── add_subscription_screen.dart
│   ├── analytics_screen.dart
│   ├── home_screen.dart
│   └── subscription_detail_screen.dart
├── services/
│   ├── notification_service.dart
│   └── spending_calculator.dart
└── widgets/
    ├── category_breakdown_chart.dart
    ├── monthly_yearly_comparison.dart
    ├── spending_overview.dart
    ├── subscription_card.dart
    ├── trial_alert_banner.dart
    └── upcoming_bills.dart
```

## Author

**Azhar Naeem** - azharnaeem6679@gmail.com
