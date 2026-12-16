import 'package:connectme_app/injection.dart';
import 'package:connectme_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Boots the real app widget tree with the real container, in demo mode.
///
/// This is the closest a headless test gets to `flutter run`: it proves the
/// container wires up, the gate starts on the login screen, the demo sign-in
/// reaches the feed, and a post can be published.
void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await sl.reset();
    await configureDependencies(firebaseReady: false);
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('boots to the login screen and signs in to the feed', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ConnectMeApp());
    await tester.pumpAndSettle();

    expect(find.text('ConnectMe'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'amr@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      '123456',
    );
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('New post'), findsOneWidget);
    expect(find.textContaining('Feed source: local cache'), findsOneWidget);
    expect(find.text('Mariam Adel'), findsOneWidget);
  });

  testWidgets('a published post appears at the top of the feed', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ConnectMeApp());
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'amr@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      '123456',
    );
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('New post'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(
        TextFormField,
        'What is happening in your community?',
      ),
      'Testing the beta build tonight',
    );
    await tester.tap(find.text('Publish'));
    await tester.pumpAndSettle();

    expect(find.text('Testing the beta build tonight'), findsOneWidget);
  });
}
