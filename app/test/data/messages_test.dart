// Every error code in the contract that a person can run into has its own plain sentence;
// only truly unexpected ones fall back to "Something went wrong".
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:sconce/core/util/messages.dart';
import 'package:sconce/data/auth/auth_service.dart';
import 'package:sconce/data/errors.dart';
import 'package:sconce/l10n/gen/app_localizations.dart';

void main() {
  final l = lookupAppLocalizations(const Locale('en'));

  test('every contract error code a person can meet has its own words', () {
    final codes = RegExp(r'\| `([A-Z_]+)` \|').allMatches(File('../docs/api-contract.md').readAsStringSync()).map((m) => m.group(1)!).toSet();
    // Handled on their own screens (setup), or never shown to a person.
    const elsewhere = {'VALIDATION', 'INTERNAL', 'CLAIM_CODE_INVALID', 'ADOPTION_KEY_INVALID', 'SETUP_PROOF_INVALID', 'SETUP_CLOSED', 'HUB_ALREADY_OWNED', 'TRANSPORT_NOT_ALLOWED'};
    final generic = [for (final c in codes.difference(elsewhere)) if (errorMessage(l, ApiError(c)) == l.errorGeneric) c];
    expect(generic, isEmpty, reason: 'these would read "Something went wrong"');
  });

  test('sign-in errors and plain network trouble', () {
    expect(errorMessage(l, const AuthError(AuthError.wrongPassword)), l.authErrorWrongPassword);
    expect(errorMessage(l, const AuthError(AuthError.cancelled)), l.errCancelled);
    expect(errorMessage(l, ApiError(ApiError.timeout)), l.errorNetwork);
    expect(errorMessage(l, StateError('?')), l.errorGeneric);
  });
}
