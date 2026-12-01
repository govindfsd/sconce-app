// Firebase sign-in (data/auth/firebase_auth_service.dart) against a stand-in for Firebase Auth:
// sign up names the account and sends the verification email, errors become the app's words,
// password and Google accounts are told apart, deleting signs out.
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:sconce/data/auth/auth_service.dart';
import 'package:sconce/data/auth/firebase_auth_service.dart';

void main() {
  test('sign up names the account, sends the verification email and gives a token', () async {
    final fake = MockFirebaseAuth(verifyEmailAutomatically: false);
    final auth = FirebaseAuthService(fake);
    final changes = <AppUser?>[];
    final sub = auth.changes.listen(changes.add);
    final u = await auth.signUp(email: ' priya@example.com ', password: 'correct horse', displayName: ' Priya ');
    expect(u.email, 'priya@example.com');
    expect(u.displayName, 'Priya');
    expect(u.emailVerified, isFalse, reason: 'the app waits for the link before adding a hub');
    expect(await auth.idToken(), isNotEmpty);
    expect(auth.currentUser?.uid, u.uid);
    await Future<void>.delayed(Duration.zero);
    expect(changes.whereType<AppUser>(), isNotEmpty);
    await sub.cancel();
  });

  test('Firebase errors reach the screens as the app\'s own codes', () async {
    final fake = MockFirebaseAuth();
    whenCalling(Invocation.method(#signInWithEmailAndPassword, null, {#email: 'a@example.com', #password: 'nope'}))
        .on(fake)
        .thenThrow(fb.FirebaseAuthException(code: 'invalid-credential'));
    whenCalling(Invocation.method(#createUserWithEmailAndPassword, null, {#email: 'taken@example.com', #password: 'password1'}))
        .on(fake)
        .thenThrow(fb.FirebaseAuthException(code: 'email-already-in-use'));
    final auth = FirebaseAuthService(fake);
    await expectLater(auth.signIn(email: 'a@example.com', password: 'nope'), throwsA(isA<AuthError>().having((e) => e.code, 'code', AuthError.wrongPassword)));
    await expectLater(
      auth.signUp(email: 'taken@example.com', password: 'password1', displayName: 'X'),
      throwsA(isA<AuthError>().having((e) => e.code, 'code', AuthError.emailInUse)),
    );
  });

  test('no token without a signed-in user', () async {
    final auth = FirebaseAuthService(MockFirebaseAuth());
    await expectLater(auth.idToken(), throwsA(isA<AuthError>().having((e) => e.code, 'code', AuthError.userNotFound)));
    expect(auth.currentUser, isNull);
  });

  test('password accounts use the password; Google accounts do not', () async {
    final pw = FirebaseAuthService(MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'u1', email: 'p@example.com', providerData: [info('password', 'u1')]),
    ));
    expect(pw.usesPassword, isTrue);
    final google = FirebaseAuthService(MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'u2', email: 'g@example.com', providerData: [info('google.com', 'u2')]),
    ));
    expect(google.usesPassword, isFalse);
  });

  test('a wrong current password stops the change; deleting signs out', () async {
    final user = MockUser(uid: 'u1', email: 'p@example.com', providerData: [info('password', 'u1')]);
    final fake = MockFirebaseAuth(signedIn: true, mockUser: user);
    whenCalling(Invocation.method(#reauthenticateWithCredential, null)).on(user).thenThrow(fb.FirebaseAuthException(code: 'wrong-password'));
    final auth = FirebaseAuthService(fake);
    await expectLater(
      auth.changePassword(current: 'nope', next: 'new password'),
      throwsA(isA<AuthError>().having((e) => e.code, 'code', AuthError.wrongPassword)),
    );
    await auth.deleteUser();
    expect(auth.currentUser, isNull);
  });

  test('phone sign-in stays off (SMS costs money)', () {
    expect(FirebaseAuthService(MockFirebaseAuth()).phoneSignInEnabled, isFalse);
  });
}

fb.UserInfo info(String provider, String uid) => fb.UserInfo.fromJson({
      'providerId': provider,
      'uid': uid,
      'displayName': null,
      'email': null,
      'phoneNumber': null,
      'photoURL': null,
      'isAnonymous': false,
      'isEmailVerified': true,
      'tenantId': null,
    });
