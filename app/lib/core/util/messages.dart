import '../../data/auth/auth_service.dart';
import '../../data/errors.dart';
import '../../l10n/gen/app_localizations.dart';

/// Plain words for any error. Codes come from the contract; text comes from the app.
String errorMessage(AppLocalizations l, Object error) {
  if (error is AuthError) {
    return switch (error.code) {
      AuthError.wrongPassword => l.authErrorWrongPassword,
      AuthError.userNotFound => l.authErrorNoAccount,
      AuthError.emailInUse => l.authErrorEmailInUse,
      AuthError.weakPassword => l.authErrorWeakPassword,
      AuthError.invalidEmail => l.authErrorInvalidEmail,
      AuthError.notAvailable => l.authErrorGoogleUnavailable,
      AuthError.tooManyRequests => l.errorRateLimited,
      AuthError.network => l.errorNetwork,
      AuthError.cancelled => l.errCancelled,
      _ => l.errorGeneric,
    };
  }
  if (error is ApiError) {
    return switch (error.code) {
      ApiError.network || ApiError.timeout => l.errorNetwork,
      ApiError.pinMismatch => l.errorPinMismatch,
      'HUB_OFFLINE' => l.errorHubOffline,
      'UNAUTHENTICATED' || 'TOKEN_EXPIRED' => l.errorSignedOut,
      'FORBIDDEN' => l.errorForbidden,
      'RATE_LIMITED' => l.errorRateLimited,
      'SMS_LIMIT' => l.errSmsLimit,
      'NO_SIM_SIGNAL' => l.errNoSimSignal,
      'CAMERA_PRIVATE' => l.privacyLiveOff,
      'TALK_BUSY' => l.soundTalkBusy,
      'CAMERA_OFFLINE' => l.liveCameraOffline,
      'STREAM_BUSY' => l.liveBusy,
      'IMPORTANT_LIMIT' => l.evImportantLimit,
      'MESSAGE_LIMIT' => l.errMessageLimit,
      'UPDATE_RUNNING' => l.errUpdateRunning,
      'STORAGE_FULL' => l.errStorageFull,
      'CAMERA_LIMIT' => l.errCameraLimit,
      'NOT_FOUND' => l.errNotFound,
      'CONFLICT' => l.errConflict,
      'RECENT_LOGIN_REQUIRED' => l.errRecentLogin,
      'EMAIL_NOT_VERIFIED' => l.errEmailNotVerified,
      'UNSUPPORTED' => l.errUnsupported,
      _ => l.errorGeneric,
    };
  }
  return l.errorGeneric;
}
