// Basic Flutter widget test for GoalMate

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:goalmate_app/main.dart';

void main() {
  testWidgets('GoalMate app loads with splash screen', (WidgetTester tester) async {
    // Build our app and trigger a frame
    await tester.pumpWidget(
      const ProviderScope(
        child: GoalMateApp(),
      ),
    );

    // Verify that the app launches with GoalMate branding (shown on splash)
    expect(find.text('GoalMate'), findsOneWidget);
  });
}
