import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Sconce'**
  String get appName;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonTryAgain;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get commonLoading;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet and try again.'**
  String get errorNetwork;

  /// No description provided for @errorHubOffline.
  ///
  /// In en, this message translates to:
  /// **'Your hub is not reachable right now. Check it has power and internet.'**
  String get errorHubOffline;

  /// No description provided for @errorSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again.'**
  String get errorSignedOut;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Only the owner or an admin can do this.'**
  String get errorForbidden;

  /// No description provided for @errorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait a minute and try again.'**
  String get errorRateLimited;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorPinMismatch.
  ///
  /// In en, this message translates to:
  /// **'This is not your hub. For your safety we did not connect.'**
  String get errorPinMismatch;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep an eye on home'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'See your front door from anywhere and get told when someone comes.'**
  String get welcomeBody;

  /// No description provided for @welcomeCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get welcomeCreateAccount;

  /// No description provided for @welcomeSignIn.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get welcomeSignIn;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get authName;

  /// No description provided for @authPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get authPasswordHint;

  /// No description provided for @authSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignInTitle;

  /// No description provided for @authSignUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get authSignUpTitle;

  /// No description provided for @authSignInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignInButton;

  /// No description provided for @authSignUpButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authSignUpButton;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authGoogle;

  /// No description provided for @authResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get authResetTitle;

  /// No description provided for @authResetBody.
  ///
  /// In en, this message translates to:
  /// **'We will email you a link to choose a new password.'**
  String get authResetBody;

  /// No description provided for @authResetButton.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get authResetButton;

  /// No description provided for @authResetSent.
  ///
  /// In en, this message translates to:
  /// **'Check your email for the link.'**
  String get authResetSent;

  /// No description provided for @authErrorWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'That password is not right.'**
  String get authErrorWrongPassword;

  /// No description provided for @authErrorNoAccount.
  ///
  /// In en, this message translates to:
  /// **'There is no account with this email.'**
  String get authErrorNoAccount;

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'There is already an account with this email. Sign in instead.'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorGoogleUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in is not set up in this test version.'**
  String get authErrorGoogleUnavailable;

  /// No description provided for @authErrorNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get authErrorNameMissing;

  /// No description provided for @authVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get authVerifyTitle;

  /// No description provided for @authVerifyBody.
  ///
  /// In en, this message translates to:
  /// **'We sent a link to {email}. Tap it, then come back here.'**
  String authVerifyBody(String email);

  /// No description provided for @authVerifyDone.
  ///
  /// In en, this message translates to:
  /// **'I have tapped the link'**
  String get authVerifyDone;

  /// No description provided for @authVerifyResend.
  ///
  /// In en, this message translates to:
  /// **'Send the link again'**
  String get authVerifyResend;

  /// No description provided for @authVerifyStill.
  ///
  /// In en, this message translates to:
  /// **'Your email is not confirmed yet.'**
  String get authVerifyStill;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s set up your hub'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'The hub is the small box with the antenna. Have it plugged in and near you.'**
  String get homeEmptyBody;

  /// No description provided for @homeAddHub.
  ///
  /// In en, this message translates to:
  /// **'Add hub'**
  String get homeAddHub;

  /// No description provided for @homeNoCamerasTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your first camera'**
  String get homeNoCamerasTitle;

  /// No description provided for @homeNoCamerasBody.
  ///
  /// In en, this message translates to:
  /// **'Put the camera where you want it, switch it on, and scan the code on its back.'**
  String get homeNoCamerasBody;

  /// No description provided for @homeAddCamera.
  ///
  /// In en, this message translates to:
  /// **'Add camera'**
  String get homeAddCamera;

  /// No description provided for @homeHubOffline.
  ///
  /// In en, this message translates to:
  /// **'Hub not reachable'**
  String get homeHubOffline;

  /// No description provided for @modeHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get modeHome;

  /// No description provided for @modeAway.
  ///
  /// In en, this message translates to:
  /// **'Away'**
  String get modeAway;

  /// No description provided for @modeNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get modeNight;

  /// No description provided for @modeHomeHint.
  ///
  /// In en, this message translates to:
  /// **'Alerts from the cameras you chose for Home'**
  String get modeHomeHint;

  /// No description provided for @modeAwayHint.
  ///
  /// In en, this message translates to:
  /// **'Alerts from the cameras you chose for Away'**
  String get modeAwayHint;

  /// No description provided for @modeNightHint.
  ///
  /// In en, this message translates to:
  /// **'Alerts from the cameras you chose for Night'**
  String get modeNightHint;

  /// No description provided for @modeChanged.
  ///
  /// In en, this message translates to:
  /// **'Now in {mode} mode'**
  String modeChanged(String mode);

  /// No description provided for @cameraOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get cameraOnline;

  /// No description provided for @cameraOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get cameraOffline;

  /// No description provided for @cameraArmed.
  ///
  /// In en, this message translates to:
  /// **'Alerts on'**
  String get cameraArmed;

  /// No description provided for @cameraNotArmed.
  ///
  /// In en, this message translates to:
  /// **'Alerts off'**
  String get cameraNotArmed;

  /// No description provided for @cameraConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get cameraConnecting;

  /// No description provided for @cameraNightVision.
  ///
  /// In en, this message translates to:
  /// **'Night vision'**
  String get cameraNightVision;

  /// No description provided for @hubStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Hub'**
  String get hubStatusTitle;

  /// No description provided for @hubInternetBroadband.
  ///
  /// In en, this message translates to:
  /// **'Home internet'**
  String get hubInternetBroadband;

  /// No description provided for @hubInternetSim.
  ///
  /// In en, this message translates to:
  /// **'Mobile data (SIM)'**
  String get hubInternetSim;

  /// No description provided for @hubInternetNone.
  ///
  /// In en, this message translates to:
  /// **'No internet'**
  String get hubInternetNone;

  /// No description provided for @hubPowerMains.
  ///
  /// In en, this message translates to:
  /// **'On mains power'**
  String get hubPowerMains;

  /// No description provided for @hubPowerBattery.
  ///
  /// In en, this message translates to:
  /// **'On backup power'**
  String get hubPowerBattery;

  /// No description provided for @hubPowerBatteryLeft.
  ///
  /// In en, this message translates to:
  /// **'On backup power, about {minutes} min left'**
  String hubPowerBatteryLeft(int minutes);

  /// No description provided for @hubStorageUsed.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of storage used'**
  String hubStorageUsed(int percent);

  /// No description provided for @hubSimSignal.
  ///
  /// In en, this message translates to:
  /// **'SIM signal {bars} of 4'**
  String hubSimSignal(int bars);

  /// No description provided for @pathLocal.
  ///
  /// In en, this message translates to:
  /// **'On home Wi-Fi'**
  String get pathLocal;

  /// No description provided for @pathRemote.
  ///
  /// In en, this message translates to:
  /// **'Through the internet'**
  String get pathRemote;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
