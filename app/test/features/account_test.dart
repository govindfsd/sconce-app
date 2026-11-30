import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'app_test_helpers.dart';

void main() {
  testWidgets('new user: welcome → create account → empty home offers to add a hub', (tester) async {
    await pumpApp(tester);
    expect(find.text('Keep an eye on home'), findsOneWidget);

    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);

    // Validation before anything is sent.
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter your name.'), findsOneWidget);
    expect(find.text('Enter a valid email address.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('name')), 'Priya');
    await tester.enterText(find.byKey(const Key('email')), 'priya@example.com');
    await tester.enterText(find.byKey(const Key('password')), 'short');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    expect(find.text('Use at least 8 characters.'), findsWidgets);

    await tester.enterText(find.byKey(const Key('password')), 'long enough');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();

    expect(find.text("Let's set up your hub"), findsOneWidget);
    expect(find.text('Add hub'), findsOneWidget);
  });

  testWidgets('sign in: wrong password and unknown account are explained in plain words', (tester) async {
    final auth = await pumpApp(tester);
    await auth.signUp(email: 'ravi@example.com', password: 'password1', displayName: 'Ravi');
    await auth.signOut();
    await tester.pumpAndSettle();

    await tester.tap(find.text('I already have an account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('email')), 'ravi@example.com');
    await tester.enterText(find.byKey(const Key('password')), 'not the password');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    expect(find.text('That password is not right.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('email')), 'nobody@example.com');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    expect(find.text('There is no account with this email.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('email')), 'ravi@example.com');
    await tester.enterText(find.byKey(const Key('password')), 'password1');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    expect(find.text("Let's set up your hub"), findsOneWidget);
  });

  testWidgets('unverified email is held at "Check your email"', (tester) async {
    final auth = await pumpApp(tester);
    await auth.signUp(email: 'unverified@example.com', password: 'password1', displayName: 'U');
    await tester.pumpAndSettle();
    expect(find.text('Check your email'), findsOneWidget);
    await tester.tap(find.text('I have tapped the link'));
    await tester.pumpAndSettle();
    expect(find.text('Your email is not confirmed yet.'), findsOneWidget);
  });

  testWidgets('Google sign-in in the dev build says it is not set up', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('I already have an account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(find.text('Google sign-in is not set up in this test version.'), findsOneWidget);
  });
}
