import 'dart:async';
import 'dart:convert';

import 'package:cryptography/cryptography.dart';

import '../storage/secure_store.dart';

/// The signed-in account, as the identity provider sees it.
class AppUser {
  const AppUser({required this.uid, required this.email, required this.emailVerified, this.displayName = ''});
  final String uid;
  final String email;
  final bool emailVerified;
  final String displayName;

  Map<String, dynamic> toJson() => {'uid': uid, 'email': email, 'emailVerified': emailVerified, 'displayName': displayName};
  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        uid: j['uid'] as String,
        email: j['email'] as String,
        emailVerified: j['emailVerified'] as bool? ?? false,
        displayName: j['displayName'] as String? ?? '',
      );
}

/// Sign-in failures. Screens map [code] to plain words.
class AuthError implements Exception {
  const AuthError(this.code);
  final String code;

  static const wrongPassword = 'wrong-password';
  static const userNotFound = 'user-not-found';
  static const emailInUse = 'email-already-in-use';
  static const weakPassword = 'weak-password';
  static const invalidEmail = 'invalid-email';
  static const tooManyRequests = 'too-many-requests';
  static const network = 'network-request-failed';
  static const cancelled = 'cancelled';
  static const notAvailable = 'not-available';

  @override
  String toString() => 'AuthError($code)';
}

/// Identity provider. Production: Firebase Authentication. Development: [DevAuthService],
/// which the mock relay accepts without any cloud project.
abstract class AuthService {
  AppUser? get currentUser;
  Stream<AppUser?> get changes;

  /// A fresh ID token for the relay.
  Future<String> idToken({bool forceRefresh = false});

  Future<AppUser> signUp({required String email, required String password, required String displayName});
  Future<AppUser> signIn({required String email, required String password});
  Future<AppUser> signInWithGoogle();
  Future<void> sendPasswordReset(String email);
  Future<void> sendEmailVerification();

  /// Re-reads the account (for example after the user tapped the verification link).
  Future<AppUser?> reload();
  Future<void> signOut();

  /// Phone sign-in costs money per SMS, so it sits behind a switch (off by default).
  bool get phoneSignInEnabled => false;

  /// False for accounts that sign in with Google (no password to change or confirm).
  bool get usesPassword;

  Future<void> changePassword({required String current, required String next});

  /// Confirms it is really this person before something drastic (deleting the account).
  Future<void> reauthenticate(String password);

  /// Deletes the sign-in account itself (after the relay deleted everything else).
  Future<void> deleteUser();
}

bool looksLikeEmail(String s) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s.trim());

/// Development sign-in against the mock relay: tokens are `dev:<uid>:<email>`.
/// Accounts live in secure storage on this phone only. An email containing
/// "unverified" stays unverified, to exercise the "check your email" screen.
class DevAuthService implements AuthService {
  DevAuthService(this._store);
  final SecureStore _store;
  final _changes = StreamController<AppUser?>.broadcast();
  AppUser? _user;

  static const _kUser = 'dev_auth.user';
  static const _kAccounts = 'dev_auth.accounts';

  /// Loads a saved session. Call once at start-up.
  Future<void> init() async {
    final raw = await _store.read(_kUser);
    _user = raw == null ? null : AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  AppUser? get currentUser => _user;

  @override
  Stream<AppUser?> get changes => _changes.stream;

  @override
  Future<String> idToken({bool forceRefresh = false}) async {
    final u = _user;
    if (u == null) throw const AuthError(AuthError.userNotFound);
    return 'dev:${u.uid}:${u.email}${u.emailVerified ? '' : ':unverified'}';
  }

  Future<Map<String, dynamic>> _accounts() async {
    final raw = await _store.read(_kAccounts);
    return raw == null ? {} : jsonDecode(raw) as Map<String, dynamic>;
  }

  static Future<String> _hash(String email, String password) async {
    final h = await Sha256().hash(utf8.encode('$email|$password'));
    return base64Encode(h.bytes);
  }

  static Future<String> _uid(String email) async {
    final h = await Sha256().hash(utf8.encode(email));
    return 'dev-${h.bytes.take(6).map((b) => b.toRadixString(16).padLeft(2, '0')).join()}';
  }

  Future<AppUser> _setUser(AppUser? u) async {
    _user = u;
    if (u == null) {
      await _store.delete(_kUser);
    } else {
      await _store.write(_kUser, jsonEncode(u.toJson()));
    }
    _changes.add(u);
    return u ?? const AppUser(uid: '', email: '', emailVerified: false);
  }

  @override
  Future<AppUser> signUp({required String email, required String password, required String displayName}) async {
    final e = email.trim().toLowerCase();
    if (!looksLikeEmail(e)) throw const AuthError(AuthError.invalidEmail);
    if (password.length < 8) throw const AuthError(AuthError.weakPassword);
    final accounts = await _accounts();
    if (accounts.containsKey(e)) throw const AuthError(AuthError.emailInUse);
    accounts[e] = {'hash': await _hash(e, password), 'name': displayName.trim()};
    await _store.write(_kAccounts, jsonEncode(accounts));
    return _setUser(AppUser(uid: await _uid(e), email: e, emailVerified: !e.contains('unverified'), displayName: displayName.trim()));
  }

  @override
  Future<AppUser> signIn({required String email, required String password}) async {
    final e = email.trim().toLowerCase();
    if (!looksLikeEmail(e)) throw const AuthError(AuthError.invalidEmail);
    final acc = (await _accounts())[e] as Map<String, dynamic>?;
    if (acc == null) throw const AuthError(AuthError.userNotFound);
    if (acc['hash'] != await _hash(e, password)) throw const AuthError(AuthError.wrongPassword);
    return _setUser(AppUser(uid: await _uid(e), email: e, emailVerified: !e.contains('unverified'), displayName: acc['name'] as String? ?? ''));
  }

  @override
  Future<AppUser> signInWithGoogle() async => throw const AuthError(AuthError.notAvailable);

  @override
  Future<void> sendPasswordReset(String email) async {
    if (!looksLikeEmail(email)) throw const AuthError(AuthError.invalidEmail);
  }

  @override
  Future<void> sendEmailVerification() async {}

  @override
  Future<AppUser?> reload() async => _user;

  @override
  Future<void> signOut() async => _setUser(null);

  @override
  bool get phoneSignInEnabled => false;

  @override
  bool get usesPassword => true;

  @override
  Future<void> reauthenticate(String password) async {
    final u = _user;
    if (u == null) throw const AuthError(AuthError.userNotFound);
    final acc = (await _accounts())[u.email] as Map<String, dynamic>?;
    if (acc == null || acc['hash'] != await _hash(u.email, password)) throw const AuthError(AuthError.wrongPassword);
  }

  @override
  Future<void> changePassword({required String current, required String next}) async {
    await reauthenticate(current);
    if (next.length < 8) throw const AuthError(AuthError.weakPassword);
    final u = _user!;
    final accounts = await _accounts();
    (accounts[u.email] as Map<String, dynamic>)['hash'] = await _hash(u.email, next);
    await _store.write(_kAccounts, jsonEncode(accounts));
  }

  @override
  Future<void> deleteUser() async {
    final u = _user;
    if (u == null) return;
    final accounts = await _accounts()..remove(u.email);
    await _store.write(_kAccounts, jsonEncode(accounts));
    await _setUser(null);
  }
}
