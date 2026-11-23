import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:english_academy_app/main.dart';

void main() {
  testWidgets('App root renders LoginScreen with English Academy branding', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: EnglishAcademyApp(),
      ),
    );

    // Allow delayed animations and timers to settle cleanly
    await tester.pumpAndSettle();

    // Verify key brand and login elements
    expect(find.text('ENGLISH ACADEMY'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('New Student'), findsOneWidget);
  });
}
