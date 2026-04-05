import 'package:flutter_test/flutter_test.dart';
import 'package:sub_manager/main.dart';

void main() {
  testWidgets('App renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const SubManagerApp());
    expect(find.text('Monthly Spend'), findsOneWidget);
  });
}
