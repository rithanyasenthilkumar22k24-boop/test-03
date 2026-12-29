import 'package:flutter_test/flutter_test.dart';
import 'package:furry_adopt/main.dart';
import 'package:material_ui/material_ui.dart';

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

    // Requests -> Profile tab -> Settings -> protected Admin Dashboard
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
    expect(find.text('Administrator access required.'), findsOneWidget);
  });

  testWidgets('User registration validates fields, toggles visibility, and registers',
      (tester) async {
    await tester.pumpWidget(const FurryAdoptApp());

    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Register'));
    await tester.pumpAndSettle();
    expect(find.text('Full name is required'), findsOneWidget);
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Phone number is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
    expect(find.text('Please confirm your password'), findsOneWidget);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(find.byTooltip('Hide password'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Alex Morgan',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'alex@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number'),
      '+1 555 234 5678',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'secret123',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      'mismatch',
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Register'));
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      'secret123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Register'));
    await tester.pumpAndSettle();

    expect(find.text('Find Your Loyal Companion'), findsOneWidget);
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    expect(find.text('Alex Morgan'), findsOneWidget);
    expect(find.text('alex@example.com'), findsOneWidget);
    expect(find.text('+1 555 234 5678'), findsOneWidget);
  });

  testWidgets('Login handles failed credentials, forgot password, login, and logout',
      (tester) async {
    await tester.pumpWidget(const FurryAdoptApp());

    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    // Unsuccessful login with wrong password
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'demo@furryadopt.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'wrongpass',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Invalid email or password.'), findsOneWidget);

    // Forgot password flow
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();
    expect(find.text('Reset Password'), findsOneWidget);
    await tester.tap(find.text('Send Reset Link'));
    await tester.pumpAndSettle();
    expect(
      find.text('Password reset email sent to demo@furryadopt.com'),
      findsOneWidget,
    );

    // Successful login
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'password123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Find Your Loyal Companion'), findsOneWidget);

    // Verify Profile shows signed-in user and Logout clears session
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    expect(find.text('Demo Adopter'), findsOneWidget);

    await tester.tap(find.text('Sign Out'));
    await tester.pumpAndSettle();
    expect(find.text('Guest Adopter'), findsOneWidget);
  });

  testWidgets('Signed-in user can edit and save profile information',
      (tester) async {
    await tester.pumpWidget(const FurryAdoptApp());

    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'demo@furryadopt.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'password123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit Profile'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Demo Updated',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number'),
      '+1 555 987 6543',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Address'),
      '456 Oak Avenue, Portland, OR',
    );

    await tester.ensureVisible(find.text('Save Changes'));
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Demo Updated'), findsOneWidget);
    expect(find.text('+1 555 987 6543'), findsOneWidget);
    expect(find.text('456 Oak Avenue, Portland, OR'), findsOneWidget);
  });

  testWidgets('Explore Dogs displays dynamic listings, availability, and empty state',
      (tester) async {
    await tester.pumpWidget(const FurryAdoptApp());

    await tester.tap(find.text('Explore Dogs'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explore').last);
    await tester.pumpAndSettle();

    expect(find.text('Buddy'), findsOneWidget);
    expect(find.text('Available'), findsWidgets);

    await tester.enterText(
      find.byType(TextField),
      'NonExistentDogBreedXYZ',
    );
    await tester.pumpAndSettle();

    expect(find.text('No matching dogs found'), findsOneWidget);
    expect(find.text('Clear Filters'), findsWidgets);

    await tester.tap(find.text('Clear Filters').last);
    await tester.pumpAndSettle();
    expect(find.text('Buddy'), findsOneWidget);

    // Search by location
    await tester.enterText(find.byType(TextField), 'Seattle');
    await tester.pumpAndSettle();
    expect(find.text('Luna'), findsOneWidget);
    expect(find.text('Buddy'), findsNothing);

    await tester.tap(find.text('Clear Filters').first);
    await tester.pumpAndSettle();
    expect(find.text('Buddy'), findsOneWidget);
  });

  testWidgets('DogDetailScreen shows health/vaccination info and Adopt Now / Favorites work',
      (tester) async {
    await tester.pumpWidget(const FurryAdoptApp());

    await tester.tap(find.text('Explore Dogs'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explore').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buddy').first);
    await tester.pumpAndSettle();

    expect(find.text('Golden Retriever'), findsOneWidget);
    expect(find.text('Austin, TX'), findsOneWidget);
    expect(find.text('Vaccination Information (Up to Date)'), findsOneWidget);
    expect(find.text('Health Information (Neutered / Spayed)'), findsOneWidget);
    expect(find.text('Add to Favorites'), findsOneWidget);
    expect(find.text('Adopt Now'), findsOneWidget);

    await tester.ensureVisible(find.text('Add to Favorites'));
    await tester.tap(find.text('Add to Favorites'));
    await tester.pumpAndSettle();
    expect(find.text('Favorited'), findsOneWidget);

    await tester.ensureVisible(find.text('Adopt Now'));
    await tester.tap(find.text('Adopt Now'));
    await tester.pumpAndSettle();
    expect(find.text('Adoption Application'), findsOneWidget);

    // Submit empty form to verify required validation
    await tester.ensureVisible(find.text('Submit Application'));
    await tester.tap(find.text('Submit Application'));
    await tester.pumpAndSettle();
    expect(find.text('Full name is required'), findsOneWidget);
    expect(find.text('Living environment is required'), findsOneWidget);

    // Fill all adoption application fields
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Applicant Name'),
      'Taylor Brooks',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'taylor@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number'),
      '+1 555 444 3333',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Address'),
      '789 Pine Road, Austin, TX',
    );

    await tester.ensureVisible(find.text('Living Environment'));
    await tester.tap(find.text('Living Environment'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('House with Yard').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Previous Pet Experience'),
      'Raised two golden retrievers for 8 years.',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Reason for Adoption'),
      'Looking for an active companion for daily walks.',
    );

    await tester.ensureVisible(find.text('Submit Application'));
    await tester.tap(find.text('Submit Application'));
    await tester.pumpAndSettle();
    expect(
      find.text('Adoption application submitted for Buddy'),
      findsOneWidget,
    );
    expect(find.text('Request Active'), findsOneWidget);

    // Navigate back and verify request history + status in Requests tab
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Requests').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Buddy • REQ-'), findsOneWidget);
    expect(find.text('Pending'), findsWidgets);
  });

  testWidgets('Administrator can open the secure dashboard',
      (tester) async {
    await tester.pumpWidget(const FurryAdoptApp());

    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'admin@furryadopt.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'admin123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Admin Dashboard'));
    await tester.pumpAndSettle();

    expect(find.text('Statistics'), findsOneWidget);
    expect(find.text('Dogs'), findsWidgets);
    expect(find.text('Requests'), findsWidgets);
  });

  testWidgets('Favorites are stored per user and persist across sign out and sign in',
      (tester) async {
    await tester.pumpWidget(const FurryAdoptApp());

    // Sign in as demo user
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'demo@furryadopt.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'password123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();

    // Add Buddy to Favorites
    await tester.tap(find.text('Explore').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add favorite').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Favorites').last);
    await tester.pumpAndSettle();
    expect(find.text('Buddy'), findsOneWidget);

    // Sign out -> Guest has no favorites
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign Out'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Favorites').last);
    await tester.pumpAndSettle();
    expect(find.text('No favorites yet'), findsOneWidget);

    // Sign back in as demo user -> Buddy favorite is restored
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'demo@furryadopt.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'password123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Favorites').last);
    await tester.pumpAndSettle();
    expect(find.text('Buddy'), findsOneWidget);

    // Remove favorite
    await tester.tap(find.byTooltip('Remove favorite').first);
    await tester.pumpAndSettle();
    expect(find.text('No favorites yet'), findsOneWidget);
  });
}
