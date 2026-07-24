import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spirit_tracker/main.dart';

void main() {
  testWidgets('Spirit Tracker renders the catalog shell', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(const SpiritTrackerApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Spirit Tracker'), findsWidgets);
  });
}
