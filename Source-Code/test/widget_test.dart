import 'package:flutter_test/flutter_test.dart';
import 'package:furry_adopt/main.dart';

void main() {
  testWidgets('WelcomeScreen navigates to home dog catalog', (tester) async {
    await tester.pumpWidget(const FurryAdoptApp());

    expect(find.text('Explore Dogs'), findsOneWidget);

    await tester.tap(find.text('Explore Dogs'));
    await tester.pumpAndSettle();

    expect(find.text('Furry Adopt'), findsOneWidget);
    expect(find.text('Buddy'), findsOneWidget);
  });
}
