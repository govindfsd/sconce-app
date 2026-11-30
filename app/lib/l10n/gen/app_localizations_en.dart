// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Sconce';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonTryAgain => 'Try again';

  @override
  String get commonDone => 'Done';

  @override
  String get commonBack => 'Back';

  @override
  String get commonSave => 'Save';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get errorNetwork =>
      'No connection. Check your internet and try again.';

  @override
  String get errorHubOffline =>
      'Your hub is not reachable right now. Check it has power and internet.';

  @override
  String get errorSignedOut => 'Please sign in again.';

  @override
  String get errorForbidden => 'Only the owner or an admin can do this.';

  @override
  String get errorRateLimited => 'Too many tries. Wait a minute and try again.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorPinMismatch =>
      'This is not your hub. For your safety we did not connect.';

  @override
  String get welcomeTitle => 'Keep an eye on home';

  @override
  String get welcomeBody =>
      'See your front door from anywhere and get told when someone comes.';

  @override
  String get welcomeCreateAccount => 'Create account';

  @override
  String get welcomeSignIn => 'I already have an account';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authName => 'Your name';

  @override
  String get authPasswordHint => 'At least 8 characters';

  @override
  String get authSignInTitle => 'Sign in';

  @override
  String get authSignUpTitle => 'Create your account';

  @override
  String get authSignInButton => 'Sign in';

  @override
  String get authSignUpButton => 'Create account';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authGoogle => 'Continue with Google';

  @override
  String get authResetTitle => 'Reset your password';

  @override
  String get authResetBody =>
      'We will email you a link to choose a new password.';

  @override
  String get authResetButton => 'Send link';

  @override
  String get authResetSent => 'Check your email for the link.';

  @override
  String get authErrorWrongPassword => 'That password is not right.';

  @override
  String get authErrorNoAccount => 'There is no account with this email.';

  @override
  String get authErrorEmailInUse =>
      'There is already an account with this email. Sign in instead.';

  @override
  String get authErrorWeakPassword => 'Use at least 8 characters.';

  @override
  String get authErrorInvalidEmail => 'Enter a valid email address.';

  @override
  String get authErrorGoogleUnavailable =>
      'Google sign-in is not set up in this test version.';

  @override
  String get authErrorNameMissing => 'Enter your name.';

  @override
  String get authVerifyTitle => 'Check your email';

  @override
  String authVerifyBody(String email) {
    return 'We sent a link to $email. Tap it, then come back here.';
  }

  @override
  String get authVerifyDone => 'I have tapped the link';

  @override
  String get authVerifyResend => 'Send the link again';

  @override
  String get authVerifyStill => 'Your email is not confirmed yet.';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeEmptyTitle => 'Let\'s set up your hub';

  @override
  String get homeEmptyBody =>
      'The hub is the small box with the antenna. Have it plugged in and near you.';

  @override
  String get homeAddHub => 'Add hub';

  @override
  String get homeNoCamerasTitle => 'Add your first camera';

  @override
  String get homeNoCamerasBody =>
      'Put the camera where you want it, switch it on, and scan the code on its back.';

  @override
  String get homeAddCamera => 'Add camera';

  @override
  String get homeHubOffline => 'Hub not reachable';

  @override
  String get modeHome => 'Home';

  @override
  String get modeAway => 'Away';

  @override
  String get modeNight => 'Night';

  @override
  String get modeHomeHint => 'Alerts from the cameras you chose for Home';

  @override
  String get modeAwayHint => 'Alerts from the cameras you chose for Away';

  @override
  String get modeNightHint => 'Alerts from the cameras you chose for Night';

  @override
  String modeChanged(String mode) {
    return 'Now in $mode mode';
  }

  @override
  String get cameraOnline => 'Online';

  @override
  String get cameraOffline => 'Offline';

  @override
  String get cameraArmed => 'Alerts on';

  @override
  String get cameraNotArmed => 'Alerts off';

  @override
  String get cameraConnecting => 'Connecting…';

  @override
  String get cameraNightVision => 'Night vision';

  @override
  String get hubStatusTitle => 'Hub';

  @override
  String get hubInternetBroadband => 'Home internet';

  @override
  String get hubInternetSim => 'Mobile data (SIM)';

  @override
  String get hubInternetNone => 'No internet';

  @override
  String get hubPowerMains => 'On mains power';

  @override
  String get hubPowerBattery => 'On backup power';

  @override
  String hubPowerBatteryLeft(int minutes) {
    return 'On backup power, about $minutes min left';
  }

  @override
  String hubStorageUsed(int percent) {
    return '$percent% of storage used';
  }

  @override
  String hubSimSignal(int bars) {
    return 'SIM signal $bars of 4';
  }

  @override
  String get pathLocal => 'On home Wi-Fi';

  @override
  String get pathRemote => 'Through the internet';
}
