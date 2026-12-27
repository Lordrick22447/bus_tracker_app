import 'package:flutter_test/flutter_test.dart';

import 'package:bus_tracker_app/main.dart';

void main() {
  testWidgets('Splash opens login, which rejects empty fields',
      (WidgetTester tester) async {
    await tester.pumpWidget(const BusTrackerApp());
    expect(find.text('Welcome'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Continue as User'), findsOneWidget);

    await tester.tap(find.text('Login').last);
    await tester.pump();
    expect(find.text('Please enter email and password'), findsOneWidget);
  });
}
