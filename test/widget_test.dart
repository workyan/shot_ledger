import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:shot_ledger/app/shot_ledger_app.dart';

void main() {
  testWidgets('renders the dashboard shell', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ShotLedgerApp());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('收光单'), findsOneWidget);
    expect(find.text('概览'), findsOneWidget);
    expect(find.text('订单'), findsOneWidget);
  });
}
