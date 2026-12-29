import 'package:flutter_test/flutter_test.dart';
import 'package:furry_adopt/main.dart';

void main() {
  testWidgets('Full navigation across all screens works without errors',
      (tester) async {
    await tester.pumpWidget(const FurryAdoptApp());

    // Welcome -> Login -> Register -> Back to Welcome
    expect(find.text('Explore Dogs'), findsOneWidget);
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text("Don't have an account? Register"), findsOneWidget);

    await tester.tap(find.text("Don't have an account? Register"));
    await tester.pumpAndSettle();
    expect(find.text('Create Account'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    // Welcome -> Home
    await tester.tap(find.text('Explore Dogs'));
    await tester.pumpAndSettle();
    expect(find.text('Find Your Loyal Companion'), findsOneWidget);

    // Home -> Explore Dogs tab
    await tester.tap(find.text('Explore').last);
    await tester.pumpAndSettle();
    expect(find.text('Buddy'), findsOneWidget);

    // Explore -> Favorites tab
    await tester.tap(find.text('Favorites').last);
    await tester.pumpAndSettle();
    expect(find.text('No favorites yet'), findsOneWidget);

    // Favorites -> Requests tab
    await tester.tap(find.text('Requests').last);
    await tester.pumpAndSettle();
    expect(find.text('No adoption requests'), findsOneWidget);

    // Requests -> Profile tab -> Settings -> Admin Dashboard
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    expect(find.text('Guest Adopter'), findsOneWidget);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Admin Dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('Admin Dashboard'), findsOneWidget);
  });
}
