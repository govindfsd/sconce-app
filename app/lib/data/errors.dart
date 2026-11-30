import 'dart:convert';

/// A contract error (docs/api-contract.md section 1.2), or a transport failure.
/// Screens switch on [code] to choose their own plain-language message.
class ApiError implements Exception {
  ApiError(this.code, {this.status = 0, this.message = '', this.field, this.retryAfterS});

  final String code;
  final int status;
  final String message;
  final String? field;
  final int? retryAfterS;

  /// Codes produced by the app itself, never by the hub or relay.
  static const network = 'NETWORK';
  static const pinMismatch = 'PIN_MISMATCH';
  static const timeout = 'TIMEOUT';
  static const badResponse = 'BAD_RESPONSE';

  bool get isAuth => code == 'UNAUTHENTICATED' || code == 'TOKEN_EXPIRED';
  bool get isOffline => code == network || code == timeout || code == 'HUB_OFFLINE';

  /// Parses an error body; falls back to a code from the HTTP status.
  factory ApiError.fromResponse(int status, String body) {
    try {
      final e = (jsonDecode(body) as Map<String, dynamic>)['error'] as Map<String, dynamic>;
      return ApiError(
        e['code'] as String? ?? 'INTERNAL',
        status: status,
        message: e['message'] as String? ?? '',
        field: e['field'] as String?,
        retryAfterS: (e['retryAfterS'] as num?)?.toInt(),
      );
    } catch (_) {
      final code = switch (status) {
        401 => 'UNAUTHENTICATED',
        403 => 'FORBIDDEN',
        404 => 'NOT_FOUND',
        429 => 'RATE_LIMITED',
        503 => 'HUB_OFFLINE',
        _ => 'INTERNAL',
      };
      return ApiError(code, status: status);
    }
  }

  @override
  String toString() => 'ApiError($code, $status${message.isEmpty ? '' : ', $message'})';
}
