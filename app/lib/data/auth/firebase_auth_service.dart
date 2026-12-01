// Sign-in with Firebase Authentication: email and password, and Google. Phone sign-in stays
// off: SMS needs the paid Firebase plan (see AuthService.phoneSignInEnabled).
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:google_sign_in/google_sign_in.dart';

import 'auth_service.dart';
import 'firebase_config.dart';

/// Firebase error codes in the words the screens already know.
String authErrorCode(String firebaseCode) => switch (firebaseCode) {
      // Newer projects answer "invalid-credential" for both a wrong password and an unknown
      // email (so nobody can probe which emails have accounts).
      'wrong-password' || 'invalid-credential' || 'invalid-login-credentials' => AuthError.wrongPassword,
      'user-not-found' => AuthError.userNotFound,
      'email-already-in-use' || 'credential-already-in-use' || 'account-exists-with-different-credential' => AuthError.emailInUse,
      'weak-password' => AuthError.weakPassword,
      'invalid-email' => AuthError.invalidEmail,
      'too-many-requests' => AuthError.tooManyRequests,
      'network-request-failed' => AuthError.network,
      'operation-not-allowed' || 'user-disabled' => AuthError.notAvailable,
      _ => firebaseCode,
    };

AppUser? appUser(fb.User? u) => u == null
    ? null
    : AppUser(uid: u.uid, email: u.email ?? '', emailVerified: u.emailVerified, displayName: u.displayName ?? '');

class FirebaseAuthService implements AuthService {
  FirebaseAuthService([fb.FirebaseAuth? auth]) : _auth = auth ?? fb.FirebaseAuth.instance;
  final fb.FirebaseAuth _auth;
  bool _googleReady = false;

  @override
  AppUser? get currentUser => appUser(_auth.currentUser);

  // userChanges also reports a verified email and a new display name, not only sign-in/out.
  @override
  Stream<AppUser?> get changes => _auth.userChanges().map(appUser);

  Future<T> _guard<T>(Future<T> Function() f) async {
    try {
      return await f();
    } on fb.FirebaseAuthException catch (e) {
      throw AuthError(authErrorCode(e.code));
    }
  }

  fb.User get _user => _auth.currentUser ?? (throw const AuthError(AuthError.userNotFound));

  @override
  Future<String> idToken({bool forceRefresh = false}) => _guard(() async {
        final t = await _user.getIdToken(forceRefresh);
        return t ?? (throw const AuthError(AuthError.userNotFound));
      });

  @override
  Future<AppUser> signUp({required String email, required String password, required String displayName}) => _guard(() async {
        final c = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
        final u = c.user!;
        if (displayName.trim().isNotEmpty) await u.updateDisplayName(displayName.trim());
        await u.sendEmailVerification();
        await u.reload();
        return appUser(_auth.currentUser)!;
      });

  @override
  Future<AppUser> signIn({required String email, required String password}) => _guard(() async {
        final c = await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
        return appUser(c.user)!;
      });

  @override
  Future<AppUser> signInWithGoogle() => _guard(() async {
        final c = await _auth.signInWithCredential(fb.GoogleAuthProvider.credential(idToken: await _googleIdToken()));
        return appUser(c.user)!;
      });

  /// Asks Google (its own account picker) for an ID token Firebase accepts.
  Future<String> _googleIdToken() async {
    final g = GoogleSignIn.instance;
    if (!_googleReady) {
      await g.initialize(
        serverClientId: FirebaseConfig.googleWebClientId.isEmpty ? null : FirebaseConfig.googleWebClientId,
        clientId: FirebaseConfig.iosClientId.isEmpty ? null : FirebaseConfig.iosClientId,
      );
      _googleReady = true;
    }
    try {
      final account = await g.authenticate();
      return account.authentication.idToken ?? (throw const AuthError(AuthError.notAvailable));
    } on GoogleSignInException catch (e) {
      throw AuthError(e.code == GoogleSignInExceptionCode.canceled ? AuthError.cancelled : AuthError.notAvailable);
    }
  }

  @override
  Future<void> sendPasswordReset(String email) => _guard(() => _auth.sendPasswordResetEmail(email: email.trim()));

  @override
  Future<void> sendEmailVerification() => _guard(() => _user.sendEmailVerification());

  @override
  Future<AppUser?> reload() => _guard(() async {
        await _auth.currentUser?.reload();
        // A newly verified email shows in the token only after a refresh; the relay reads it there.
        await _auth.currentUser?.getIdToken(true);
        return currentUser;
      });

  @override
  Future<void> signOut() async {
    if (_googleReady) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    }
    await _auth.signOut();
  }

  @override
  bool get phoneSignInEnabled => false;

  @override
  bool get usesPassword => _auth.currentUser?.providerData.any((p) => p.providerId == 'password') ?? true;

  @override
  Future<void> reauthenticate(String password) => _guard(() async {
        final u = _user;
        if (usesPassword) {
          await u.reauthenticateWithCredential(fb.EmailAuthProvider.credential(email: u.email ?? '', password: password));
        } else {
          // Google accounts confirm with Google again.
          await u.reauthenticateWithCredential(fb.GoogleAuthProvider.credential(idToken: await _googleIdToken()));
        }
        // The relay checks auth_time in the token (deleting the account needs a recent sign-in).
        await u.getIdToken(true);
      });

  @override
  Future<void> changePassword({required String current, required String next}) => _guard(() async {
        await reauthenticate(current);
        await _user.updatePassword(next);
      });

  @override
  Future<void> deleteUser() => _guard(() async {
        await _auth.currentUser?.delete();
        await signOut();
      });
}
