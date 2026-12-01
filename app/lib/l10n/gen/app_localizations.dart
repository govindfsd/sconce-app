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

  /// No description provided for @setupStopTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop setting up?'**
  String get setupStopTitle;

  /// No description provided for @setupStopBody.
  ///
  /// In en, this message translates to:
  /// **'You can start again from the home screen.'**
  String get setupStopBody;

  /// No description provided for @setupStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get setupStop;

  /// No description provided for @setupKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get setupKeepGoing;

  /// No description provided for @scanCameraWhy.
  ///
  /// In en, this message translates to:
  /// **'We use your camera only to read the code. Nothing is recorded.'**
  String get scanCameraWhy;

  /// No description provided for @scanAllowCamera.
  ///
  /// In en, this message translates to:
  /// **'Allow camera'**
  String get scanAllowCamera;

  /// No description provided for @scanDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off for Sconce.'**
  String get scanDenied;

  /// No description provided for @scanOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get scanOpenSettings;

  /// No description provided for @scanTypeInstead.
  ///
  /// In en, this message translates to:
  /// **'Type the code instead'**
  String get scanTypeInstead;

  /// No description provided for @scanUseScanner.
  ///
  /// In en, this message translates to:
  /// **'Scan the code instead'**
  String get scanUseScanner;

  /// No description provided for @hubAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add hub'**
  String get hubAddTitle;

  /// No description provided for @hubScanHint.
  ///
  /// In en, this message translates to:
  /// **'Point at the code on the bottom of the hub.'**
  String get hubScanHint;

  /// No description provided for @hubTypeId.
  ///
  /// In en, this message translates to:
  /// **'Hub ID (for example HUB-7Q3K9X)'**
  String get hubTypeId;

  /// No description provided for @hubTypeCode.
  ///
  /// In en, this message translates to:
  /// **'Code (26 letters and numbers)'**
  String get hubTypeCode;

  /// No description provided for @hubInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'That is not a Sconce hub code. Check you are scanning the code on the hub.'**
  String get hubInvalidCode;

  /// No description provided for @hubFindTitle.
  ///
  /// In en, this message translates to:
  /// **'Finding your hub'**
  String get hubFindTitle;

  /// No description provided for @hubFindBody.
  ///
  /// In en, this message translates to:
  /// **'Keep your phone near the hub. Its light should be blinking blue.'**
  String get hubFindBody;

  /// No description provided for @hubBluetoothWhy.
  ///
  /// In en, this message translates to:
  /// **'We use Bluetooth to give your hub your Wi-Fi details.'**
  String get hubBluetoothWhy;

  /// No description provided for @hubUseTempWifi.
  ///
  /// In en, this message translates to:
  /// **'Use the hub\'s Wi-Fi instead'**
  String get hubUseTempWifi;

  /// No description provided for @hubTempTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect to your hub'**
  String get hubTempTitle;

  /// No description provided for @hubTempBody.
  ///
  /// In en, this message translates to:
  /// **'Your phone will join the hub\'s own Wi-Fi for a minute. You will not have internet during this step.'**
  String get hubTempBody;

  /// No description provided for @hubTempNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get hubTempNetwork;

  /// No description provided for @hubTempPasswordAuto.
  ///
  /// In en, this message translates to:
  /// **'Password filled in for you'**
  String get hubTempPasswordAuto;

  /// No description provided for @hubTempJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get hubTempJoin;

  /// No description provided for @hubTempFailed.
  ///
  /// In en, this message translates to:
  /// **'Your phone did not join the hub\'s Wi-Fi. Open Wi-Fi settings, join {ssid} with password {password}, then come back and tap Join.'**
  String hubTempFailed(String ssid, String password);

  /// No description provided for @hubTryBluetooth.
  ///
  /// In en, this message translates to:
  /// **'Try Bluetooth again'**
  String get hubTryBluetooth;

  /// No description provided for @hubNotOurHub.
  ///
  /// In en, this message translates to:
  /// **'This is not the hub on your sticker. For your safety we stopped. Check you scanned the right hub.'**
  String get hubNotOurHub;

  /// No description provided for @hubAlreadySetUp.
  ///
  /// In en, this message translates to:
  /// **'This hub already belongs to someone. To set it up again, press and hold its reset button for 10 seconds.'**
  String get hubAlreadySetUp;

  /// No description provided for @hubWifiTitle.
  ///
  /// In en, this message translates to:
  /// **'Your home Wi-Fi'**
  String get hubWifiTitle;

  /// No description provided for @hubWifiPick.
  ///
  /// In en, this message translates to:
  /// **'Choose the Wi-Fi network the hub should use.'**
  String get hubWifiPick;

  /// No description provided for @hubWifiNotListed.
  ///
  /// In en, this message translates to:
  /// **'My network is not listed'**
  String get hubWifiNotListed;

  /// No description provided for @hubWifiName.
  ///
  /// In en, this message translates to:
  /// **'Network name'**
  String get hubWifiName;

  /// No description provided for @hubWifiPassword.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi password'**
  String get hubWifiPassword;

  /// No description provided for @hubWifi24.
  ///
  /// In en, this message translates to:
  /// **'The hub works with 2.4 GHz Wi-Fi only. If you do not see your network, move the hub closer to your router.'**
  String get hubWifi24;

  /// No description provided for @hubWifiConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get hubWifiConnect;

  /// No description provided for @hubWifiRefresh.
  ///
  /// In en, this message translates to:
  /// **'Look again'**
  String get hubWifiRefresh;

  /// No description provided for @hubWifiOpen.
  ///
  /// In en, this message translates to:
  /// **'Open network'**
  String get hubWifiOpen;

  /// No description provided for @hubWifiNoneFound.
  ///
  /// In en, this message translates to:
  /// **'The hub cannot see any Wi-Fi. Move it closer to your router and tap Look again.'**
  String get hubWifiNoneFound;

  /// No description provided for @hubConnectingTitle.
  ///
  /// In en, this message translates to:
  /// **'Connecting your hub'**
  String get hubConnectingTitle;

  /// No description provided for @hubStepJoining.
  ///
  /// In en, this message translates to:
  /// **'Joining {ssid}'**
  String hubStepJoining(String ssid);

  /// No description provided for @hubStepAddress.
  ///
  /// In en, this message translates to:
  /// **'Getting an address'**
  String get hubStepAddress;

  /// No description provided for @hubStepInternet.
  ///
  /// In en, this message translates to:
  /// **'Checking the internet'**
  String get hubStepInternet;

  /// No description provided for @hubStepSconce.
  ///
  /// In en, this message translates to:
  /// **'Reaching Sconce'**
  String get hubStepSconce;

  /// No description provided for @hubStepClaim.
  ///
  /// In en, this message translates to:
  /// **'Adding the hub to your account'**
  String get hubStepClaim;

  /// No description provided for @hubFailWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'The Wi-Fi password is not right. Check it and try again.'**
  String get hubFailWrongPassword;

  /// No description provided for @hubFailNotFound.
  ///
  /// In en, this message translates to:
  /// **'The hub cannot find this network. Check the name, or move the hub closer to your router.'**
  String get hubFailNotFound;

  /// No description provided for @hubFailNoAddress.
  ///
  /// In en, this message translates to:
  /// **'Your router did not let the hub join. Restart the router and try again.'**
  String get hubFailNoAddress;

  /// No description provided for @hubFailNoInternet.
  ///
  /// In en, this message translates to:
  /// **'This Wi-Fi has no internet right now. Check your router, then try again.'**
  String get hubFailNoInternet;

  /// No description provided for @hubFailRelay.
  ///
  /// In en, this message translates to:
  /// **'The hub is online but cannot reach Sconce. Wait a minute and try again.'**
  String get hubFailRelay;

  /// No description provided for @hubFailTimeout.
  ///
  /// In en, this message translates to:
  /// **'This is taking too long. Check the hub has power and try again.'**
  String get hubFailTimeout;

  /// No description provided for @hubFailEmail.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email address first, then try again.'**
  String get hubFailEmail;

  /// No description provided for @hubChangeWifi.
  ///
  /// In en, this message translates to:
  /// **'Change Wi-Fi details'**
  String get hubChangeWifi;

  /// No description provided for @hubReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your hub is ready'**
  String get hubReadyTitle;

  /// No description provided for @hubReadyBody.
  ///
  /// In en, this message translates to:
  /// **'Give your home a name. Family members will see it.'**
  String get hubReadyBody;

  /// No description provided for @hubReadyName.
  ///
  /// In en, this message translates to:
  /// **'Home name'**
  String get hubReadyName;

  /// No description provided for @hubReadySim.
  ///
  /// In en, this message translates to:
  /// **'Your home internet is not working, so the hub is using its SIM for now.'**
  String get hubReadySim;

  /// No description provided for @hubAddCamera.
  ///
  /// In en, this message translates to:
  /// **'Add a camera'**
  String get hubAddCamera;

  /// No description provided for @camAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add camera'**
  String get camAddTitle;

  /// No description provided for @camScanHint.
  ///
  /// In en, this message translates to:
  /// **'Put the camera where you want it and switch it on. Then scan the code on its back.'**
  String get camScanHint;

  /// No description provided for @camTypeId.
  ///
  /// In en, this message translates to:
  /// **'Camera ID (for example CAM-4F2A1C)'**
  String get camTypeId;

  /// No description provided for @camTypeKey.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get camTypeKey;

  /// No description provided for @camInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'That is not a Sconce camera code.'**
  String get camInvalidCode;

  /// No description provided for @camWrongCode.
  ///
  /// In en, this message translates to:
  /// **'This code does not match the camera. Scan the code on the camera\'s back again.'**
  String get camWrongCode;

  /// No description provided for @camHubFull.
  ///
  /// In en, this message translates to:
  /// **'Your hub already has as many cameras as it can handle.'**
  String get camHubFull;

  /// No description provided for @camAlreadyAdded.
  ///
  /// In en, this message translates to:
  /// **'This camera is already added to a hub.'**
  String get camAlreadyAdded;

  /// No description provided for @camForbidden.
  ///
  /// In en, this message translates to:
  /// **'Only the owner or an admin can add cameras.'**
  String get camForbidden;

  /// No description provided for @camSettingUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Setting up the camera'**
  String get camSettingUpTitle;

  /// No description provided for @camStepWifi.
  ///
  /// In en, this message translates to:
  /// **'Giving it your Wi-Fi'**
  String get camStepWifi;

  /// No description provided for @camStepJoining.
  ///
  /// In en, this message translates to:
  /// **'Camera joining Wi-Fi'**
  String get camStepJoining;

  /// No description provided for @camStepHub.
  ///
  /// In en, this message translates to:
  /// **'Connecting to your hub'**
  String get camStepHub;

  /// No description provided for @camSettingUpHint.
  ///
  /// In en, this message translates to:
  /// **'Keep your phone near the camera. This takes about a minute.'**
  String get camSettingUpHint;

  /// No description provided for @camFailWifi.
  ///
  /// In en, this message translates to:
  /// **'The camera could not join your Wi-Fi. Check the camera is within reach of your router.'**
  String get camFailWifi;

  /// No description provided for @camFailHub.
  ///
  /// In en, this message translates to:
  /// **'The camera joined Wi-Fi but cannot find your hub. Check both are on the same network.'**
  String get camFailHub;

  /// No description provided for @camFailTimeout.
  ///
  /// In en, this message translates to:
  /// **'The camera did not connect within 3 minutes. Check it has power and try again.'**
  String get camFailTimeout;

  /// No description provided for @camFailProvisioning.
  ///
  /// In en, this message translates to:
  /// **'Setting up real cameras is not available in this test version yet.'**
  String get camFailProvisioning;

  /// No description provided for @camNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Name this camera'**
  String get camNameTitle;

  /// No description provided for @camPlaceFront.
  ///
  /// In en, this message translates to:
  /// **'Front door'**
  String get camPlaceFront;

  /// No description provided for @camPlaceGate.
  ///
  /// In en, this message translates to:
  /// **'Gate'**
  String get camPlaceGate;

  /// No description provided for @camPlaceGarden.
  ///
  /// In en, this message translates to:
  /// **'Garden'**
  String get camPlaceGarden;

  /// No description provided for @camPlaceOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get camPlaceOther;

  /// No description provided for @camName.
  ///
  /// In en, this message translates to:
  /// **'Camera name'**
  String get camName;

  /// No description provided for @camNameHint.
  ///
  /// In en, this message translates to:
  /// **'The name appears in your notifications.'**
  String get camNameHint;

  /// No description provided for @camPlaceLabel.
  ///
  /// In en, this message translates to:
  /// **'Where is it?'**
  String get camPlaceLabel;

  /// No description provided for @camAimTitle.
  ///
  /// In en, this message translates to:
  /// **'Check the view'**
  String get camAimTitle;

  /// No description provided for @camAimBody.
  ///
  /// In en, this message translates to:
  /// **'Turn the camera by hand until the door or gate fills the picture.'**
  String get camAimBody;

  /// No description provided for @camAimDone.
  ///
  /// In en, this message translates to:
  /// **'Looks good'**
  String get camAimDone;

  /// No description provided for @camAwayNote.
  ///
  /// In en, this message translates to:
  /// **'Your home is in Away mode, so this camera will alert you. Switch to Home on the home screen when you are in.'**
  String get camAwayNote;

  /// No description provided for @camNotifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Get alerts'**
  String get camNotifyTitle;

  /// No description provided for @camNotifyHead.
  ///
  /// In en, this message translates to:
  /// **'Want to know when someone comes?'**
  String get camNotifyHead;

  /// No description provided for @camNotifyBody.
  ///
  /// In en, this message translates to:
  /// **'We will tell you when a camera sees movement while you are away.'**
  String get camNotifyBody;

  /// No description provided for @camNotifyAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get camNotifyAllow;

  /// No description provided for @camNotifyLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get camNotifyLater;

  /// No description provided for @camDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera added'**
  String get camDoneTitle;

  /// No description provided for @camDoneBody.
  ///
  /// In en, this message translates to:
  /// **'{name} is watching.'**
  String camDoneBody(String name);

  /// No description provided for @camAddAnother.
  ///
  /// In en, this message translates to:
  /// **'Add another camera'**
  String get camAddAnother;

  /// No description provided for @camGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go to home'**
  String get camGoHome;

  /// No description provided for @liveVideo.
  ///
  /// In en, this message translates to:
  /// **'Live video'**
  String get liveVideo;

  /// No description provided for @liveConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting to the camera…'**
  String get liveConnecting;

  /// No description provided for @liveFailed.
  ///
  /// In en, this message translates to:
  /// **'The video did not start.'**
  String get liveFailed;

  /// No description provided for @liveReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get liveReconnecting;

  /// No description provided for @livePaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get livePaused;

  /// No description provided for @liveSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Snapshot'**
  String get liveSnapshot;

  /// No description provided for @liveRecord.
  ///
  /// In en, this message translates to:
  /// **'Record 15 s'**
  String get liveRecord;

  /// No description provided for @liveRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording…'**
  String get liveRecording;

  /// No description provided for @liveFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get liveFullScreen;

  /// No description provided for @liveExitFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Exit full screen'**
  String get liveExitFullScreen;

  /// No description provided for @liveSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to your photos'**
  String get liveSaved;

  /// No description provided for @liveSaveDenied.
  ///
  /// In en, this message translates to:
  /// **'Sconce cannot save to your photos. Allow it in your phone\'s settings.'**
  String get liveSaveDenied;

  /// No description provided for @liveClipSaved.
  ///
  /// In en, this message translates to:
  /// **'Clip saved to your photos'**
  String get liveClipSaved;

  /// No description provided for @liveBusy.
  ///
  /// In en, this message translates to:
  /// **'Two live views are already open. Try again in a moment.'**
  String get liveBusy;

  /// No description provided for @liveCameraOffline.
  ///
  /// In en, this message translates to:
  /// **'This camera is offline. Check it has power.'**
  String get liveCameraOffline;

  /// No description provided for @liveQuality.
  ///
  /// In en, this message translates to:
  /// **'Picture quality'**
  String get liveQuality;

  /// No description provided for @liveQualityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get liveQualityLow;

  /// No description provided for @liveQualityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get liveQualityMedium;

  /// No description provided for @liveQualityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get liveQualityHigh;

  /// No description provided for @liveQualityPerMinute.
  ///
  /// In en, this message translates to:
  /// **'{quality} · about {mb} MB a minute'**
  String liveQualityPerMinute(String quality, String mb);

  /// No description provided for @liveQualityNote.
  ///
  /// In en, this message translates to:
  /// **'On mobile data we start at Low. Your choice is remembered for Wi-Fi and mobile data separately.'**
  String get liveQualityNote;

  /// No description provided for @liveMobileData.
  ///
  /// In en, this message translates to:
  /// **'On mobile data · about {mb} MB a minute'**
  String liveMobileData(String mb);

  /// No description provided for @liveDataUsed.
  ///
  /// In en, this message translates to:
  /// **'{mb} MB used while watching'**
  String liveDataUsed(String mb);

  /// No description provided for @liveSnapshotsOnly.
  ///
  /// In en, this message translates to:
  /// **'Slow connection: showing a new picture every 2 seconds.'**
  String get liveSnapshotsOnly;

  /// No description provided for @liveTryFullVideo.
  ///
  /// In en, this message translates to:
  /// **'Try video again'**
  String get liveTryFullVideo;

  /// No description provided for @liveSlow.
  ///
  /// In en, this message translates to:
  /// **'Slow connection'**
  String get liveSlow;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get navEvents;

  /// No description provided for @eventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get eventsTitle;

  /// No description provided for @eventsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing has happened yet'**
  String get eventsEmptyTitle;

  /// No description provided for @eventsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'When a camera sees movement, it will show here with a short clip.'**
  String get eventsEmptyBody;

  /// No description provided for @eventsNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'No events match these filters'**
  String get eventsNoMatchTitle;

  /// No description provided for @eventsNoMatchBody.
  ///
  /// In en, this message translates to:
  /// **'Try another camera, day or kind of event.'**
  String get eventsNoMatchBody;

  /// No description provided for @eventsClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get eventsClearFilters;

  /// No description provided for @eventsLoadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load older events.'**
  String get eventsLoadMoreFailed;

  /// No description provided for @eventsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get eventsToday;

  /// No description provided for @eventsYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get eventsYesterday;

  /// No description provided for @eventsLast7.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get eventsLast7;

  /// No description provided for @eventsAnyDay.
  ///
  /// In en, this message translates to:
  /// **'Any day'**
  String get eventsAnyDay;

  /// No description provided for @eventsPickDay.
  ///
  /// In en, this message translates to:
  /// **'Pick a day'**
  String get eventsPickDay;

  /// No description provided for @eventsAllCameras.
  ///
  /// In en, this message translates to:
  /// **'All cameras'**
  String get eventsAllCameras;

  /// No description provided for @eventsAllKinds.
  ///
  /// In en, this message translates to:
  /// **'All kinds'**
  String get eventsAllKinds;

  /// No description provided for @eventsImportantOnly.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get eventsImportantOnly;

  /// No description provided for @eventsGroupMotion.
  ///
  /// In en, this message translates to:
  /// **'Movement'**
  String get eventsGroupMotion;

  /// No description provided for @eventsGroupPerson.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get eventsGroupPerson;

  /// No description provided for @eventsGroupCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera alerts'**
  String get eventsGroupCamera;

  /// No description provided for @eventsGroupHub.
  ///
  /// In en, this message translates to:
  /// **'Hub alerts'**
  String get eventsGroupHub;

  /// No description provided for @eventsGroupManual.
  ///
  /// In en, this message translates to:
  /// **'Your recordings'**
  String get eventsGroupManual;

  /// No description provided for @eventsStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get eventsStorage;

  /// No description provided for @evMotion.
  ///
  /// In en, this message translates to:
  /// **'Movement'**
  String get evMotion;

  /// No description provided for @evPerson.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get evPerson;

  /// No description provided for @evTamper.
  ///
  /// In en, this message translates to:
  /// **'Camera moved or covered'**
  String get evTamper;

  /// No description provided for @evManual.
  ///
  /// In en, this message translates to:
  /// **'Recorded by you'**
  String get evManual;

  /// No description provided for @evCameraOffline.
  ///
  /// In en, this message translates to:
  /// **'Camera went offline'**
  String get evCameraOffline;

  /// No description provided for @evCameraBatteryLow.
  ///
  /// In en, this message translates to:
  /// **'Camera battery low'**
  String get evCameraBatteryLow;

  /// No description provided for @evHubOnBattery.
  ///
  /// In en, this message translates to:
  /// **'Hub on backup power'**
  String get evHubOnBattery;

  /// No description provided for @evHubInternetLost.
  ///
  /// In en, this message translates to:
  /// **'Hub lost home internet'**
  String get evHubInternetLost;

  /// No description provided for @evStorageLow.
  ///
  /// In en, this message translates to:
  /// **'Storage problem'**
  String get evStorageLow;

  /// No description provided for @evUnknown.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get evUnknown;

  /// No description provided for @evHub.
  ///
  /// In en, this message translates to:
  /// **'Hub'**
  String get evHub;

  /// No description provided for @evRemovedCamera.
  ///
  /// In en, this message translates to:
  /// **'Removed camera'**
  String get evRemovedCamera;

  /// No description provided for @evSeconds.
  ///
  /// In en, this message translates to:
  /// **'{n} s'**
  String evSeconds(int n);

  /// No description provided for @evImportant.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get evImportant;

  /// No description provided for @evDetailType.
  ///
  /// In en, this message translates to:
  /// **'What happened'**
  String get evDetailType;

  /// No description provided for @evDetailCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get evDetailCamera;

  /// No description provided for @evDetailTime.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get evDetailTime;

  /// No description provided for @evDetailLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get evDetailLength;

  /// No description provided for @evDetailMode.
  ///
  /// In en, this message translates to:
  /// **'Mode at the time'**
  String get evDetailMode;

  /// No description provided for @evDetailAlert.
  ///
  /// In en, this message translates to:
  /// **'Alert sent'**
  String get evDetailAlert;

  /// No description provided for @evYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get evYes;

  /// No description provided for @evNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get evNo;

  /// No description provided for @evDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get evDownload;

  /// No description provided for @evShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get evShare;

  /// No description provided for @evMarkImportant.
  ///
  /// In en, this message translates to:
  /// **'Mark important'**
  String get evMarkImportant;

  /// No description provided for @evUnmarkImportant.
  ///
  /// In en, this message translates to:
  /// **'Not important'**
  String get evUnmarkImportant;

  /// No description provided for @evDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get evDelete;

  /// No description provided for @evDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this event?'**
  String get evDeleteTitle;

  /// No description provided for @evDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The clip is removed from your hub for everyone in your home.'**
  String get evDeleteBody;

  /// No description provided for @evDeleted.
  ///
  /// In en, this message translates to:
  /// **'Event deleted'**
  String get evDeleted;

  /// No description provided for @evWatchLive.
  ///
  /// In en, this message translates to:
  /// **'Watch live'**
  String get evWatchLive;

  /// No description provided for @evNoClip.
  ///
  /// In en, this message translates to:
  /// **'There is no clip for this event.'**
  String get evNoClip;

  /// No description provided for @evClipFailed.
  ///
  /// In en, this message translates to:
  /// **'The clip did not play.'**
  String get evClipFailed;

  /// No description provided for @evImportantLimit.
  ///
  /// In en, this message translates to:
  /// **'Too many clips are marked important. Unmark some to keep this one.'**
  String get evImportantLimit;

  /// No description provided for @evShareText.
  ///
  /// In en, this message translates to:
  /// **'{camera}, {time}'**
  String evShareText(String camera, String time);

  /// No description provided for @storageTitle.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get storageTitle;

  /// No description provided for @storageDays.
  ///
  /// In en, this message translates to:
  /// **'About {days} days of recordings fit'**
  String storageDays(int days);

  /// No description provided for @storageDaysUnknown.
  ///
  /// In en, this message translates to:
  /// **'We will know how many days fit after a day of recording'**
  String get storageDaysUnknown;

  /// No description provided for @storagePolicy.
  ///
  /// In en, this message translates to:
  /// **'When the card is {at}% full, the oldest clips are removed until it is {to}% full. Clips marked important are kept.'**
  String storagePolicy(int at, int to);

  /// No description provided for @storageUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get storageUsed;

  /// No description provided for @storageUsedValue.
  ///
  /// In en, this message translates to:
  /// **'{used} of {total} GB'**
  String storageUsedValue(String used, String total);

  /// No description provided for @storageOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest clip'**
  String get storageOldest;

  /// No description provided for @storageImportant.
  ///
  /// In en, this message translates to:
  /// **'Important clips'**
  String get storageImportant;

  /// No description provided for @storageHealth.
  ///
  /// In en, this message translates to:
  /// **'Memory card'**
  String get storageHealth;

  /// No description provided for @storageHealthGood.
  ///
  /// In en, this message translates to:
  /// **'Working normally'**
  String get storageHealthGood;

  /// No description provided for @storageHealthFailing.
  ///
  /// In en, this message translates to:
  /// **'Failing: replace the memory card soon'**
  String get storageHealthFailing;

  /// No description provided for @storageWhere.
  ///
  /// In en, this message translates to:
  /// **'Your recordings stay on the memory card in your hub, at home. They are not stored on the internet.'**
  String get storageWhere;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsNotificationsSub.
  ///
  /// In en, this message translates to:
  /// **'What you are told about, and quiet hours'**
  String get settingsNotificationsSub;

  /// No description provided for @settingsModes.
  ///
  /// In en, this message translates to:
  /// **'Home, Away and Night'**
  String get settingsModes;

  /// No description provided for @settingsModesSub.
  ///
  /// In en, this message translates to:
  /// **'Which cameras alert in each mode'**
  String get settingsModesSub;

  /// No description provided for @settingsCameras.
  ///
  /// In en, this message translates to:
  /// **'Cameras'**
  String get settingsCameras;

  /// No description provided for @settingsCameraSub.
  ///
  /// In en, this message translates to:
  /// **'Alerts, sensitivity and times'**
  String get settingsCameraSub;

  /// No description provided for @settingsSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get settingsSignOut;

  /// No description provided for @settingsSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of Sconce?'**
  String get settingsSignOutTitle;

  /// No description provided for @settingsSignOutBody.
  ///
  /// In en, this message translates to:
  /// **'You will stop getting alerts on this phone until you sign in again.'**
  String get settingsSignOutBody;

  /// No description provided for @settingsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'That change was not saved. Check your connection and try again.'**
  String get settingsSaveFailed;

  /// No description provided for @settingsOnlyAdmins.
  ///
  /// In en, this message translates to:
  /// **'Only the owner or an admin can change these settings.'**
  String get settingsOnlyAdmins;

  /// No description provided for @notifTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifTitle;

  /// No description provided for @notifIntro.
  ///
  /// In en, this message translates to:
  /// **'These choices are yours. They do not change what others in your home are told.'**
  String get notifIntro;

  /// No description provided for @notifMotion.
  ///
  /// In en, this message translates to:
  /// **'Movement'**
  String get notifMotion;

  /// No description provided for @notifPerson.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get notifPerson;

  /// No description provided for @notifTamper.
  ///
  /// In en, this message translates to:
  /// **'Camera moved or covered'**
  String get notifTamper;

  /// No description provided for @notifCameraOffline.
  ///
  /// In en, this message translates to:
  /// **'Camera offline'**
  String get notifCameraOffline;

  /// No description provided for @notifCameraBattery.
  ///
  /// In en, this message translates to:
  /// **'Camera battery low'**
  String get notifCameraBattery;

  /// No description provided for @notifHubBattery.
  ///
  /// In en, this message translates to:
  /// **'Hub on backup power'**
  String get notifHubBattery;

  /// No description provided for @notifHubInternet.
  ///
  /// In en, this message translates to:
  /// **'Hub lost home internet'**
  String get notifHubInternet;

  /// No description provided for @notifStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage problem'**
  String get notifStorage;

  /// No description provided for @notifQuietHours.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get notifQuietHours;

  /// No description provided for @notifQuietHoursSub.
  ///
  /// In en, this message translates to:
  /// **'No movement or person alerts during these hours'**
  String get notifQuietHoursSub;

  /// No description provided for @notifQuietFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get notifQuietFrom;

  /// No description provided for @notifQuietTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get notifQuietTo;

  /// No description provided for @notifQuietStillAlerts.
  ///
  /// In en, this message translates to:
  /// **'Even during quiet hours you are still told if a camera is moved, covered or goes offline, or if the hub loses power or internet.'**
  String get notifQuietStillAlerts;

  /// No description provided for @camAlertsTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} alerts'**
  String camAlertsTitle(String name);

  /// No description provided for @camAlertsSwitch.
  ///
  /// In en, this message translates to:
  /// **'Alerts from this camera'**
  String get camAlertsSwitch;

  /// No description provided for @camAlertsSensitivity.
  ///
  /// In en, this message translates to:
  /// **'Sensitivity'**
  String get camAlertsSensitivity;

  /// No description provided for @camAlertsSensitivityHint.
  ///
  /// In en, this message translates to:
  /// **'Lower it if leaves or passing cars cause alerts.'**
  String get camAlertsSensitivityHint;

  /// No description provided for @camSensLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get camSensLow;

  /// No description provided for @camSensMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get camSensMedium;

  /// No description provided for @camSensHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get camSensHigh;

  /// No description provided for @camAlertsWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get camAlertsWhen;

  /// No description provided for @camAlertsSnooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze for me'**
  String get camAlertsSnooze;

  /// No description provided for @camAlertsSnoozeHint.
  ///
  /// In en, this message translates to:
  /// **'Only you stop getting alerts from this camera for a while.'**
  String get camAlertsSnoozeHint;

  /// No description provided for @camSnoozeOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get camSnoozeOff;

  /// No description provided for @camSnooze30.
  ///
  /// In en, this message translates to:
  /// **'30 minutes'**
  String get camSnooze30;

  /// No description provided for @camSnooze60.
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get camSnooze60;

  /// No description provided for @camSnooze120.
  ///
  /// In en, this message translates to:
  /// **'2 hours'**
  String get camSnooze120;

  /// No description provided for @camSnooze480.
  ///
  /// In en, this message translates to:
  /// **'8 hours'**
  String get camSnooze480;

  /// No description provided for @camSnoozedUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {time}'**
  String camSnoozedUntil(String time);

  /// No description provided for @statusOn.
  ///
  /// In en, this message translates to:
  /// **'This camera alerts right now.'**
  String get statusOn;

  /// No description provided for @statusOffline.
  ///
  /// In en, this message translates to:
  /// **'This camera is offline, so it cannot alert.'**
  String get statusOffline;

  /// No description provided for @statusSwitchedOff.
  ///
  /// In en, this message translates to:
  /// **'Alerts from this camera are off.'**
  String get statusSwitchedOff;

  /// No description provided for @statusNotInMode.
  ///
  /// In en, this message translates to:
  /// **'Not alerting now: this camera is not chosen for {mode} mode.'**
  String statusNotInMode(String mode);

  /// No description provided for @statusOutsideSchedule.
  ///
  /// In en, this message translates to:
  /// **'Not alerting now: outside the times you chose.'**
  String get statusOutsideSchedule;

  /// No description provided for @statusSnoozed.
  ///
  /// In en, this message translates to:
  /// **'You snoozed this camera until {time}.'**
  String statusSnoozed(String time);

  /// No description provided for @schedAlways.
  ///
  /// In en, this message translates to:
  /// **'All the time'**
  String get schedAlways;

  /// No description provided for @schedNight.
  ///
  /// In en, this message translates to:
  /// **'Every night, 10 pm to 6 am'**
  String get schedNight;

  /// No description provided for @schedWeekdays.
  ///
  /// In en, this message translates to:
  /// **'Weekdays, 9 am to 6 pm'**
  String get schedWeekdays;

  /// No description provided for @schedCustom.
  ///
  /// In en, this message translates to:
  /// **'Choose times'**
  String get schedCustom;

  /// No description provided for @schedTitle.
  ///
  /// In en, this message translates to:
  /// **'When to alert'**
  String get schedTitle;

  /// No description provided for @schedIntro.
  ///
  /// In en, this message translates to:
  /// **'This camera alerts only during these times. Times are in India time.'**
  String get schedIntro;

  /// No description provided for @schedAddRange.
  ///
  /// In en, this message translates to:
  /// **'Add another time'**
  String get schedAddRange;

  /// No description provided for @schedRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get schedRemove;

  /// No description provided for @schedFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get schedFrom;

  /// No description provided for @schedTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get schedTo;

  /// No description provided for @schedOvernight.
  ///
  /// In en, this message translates to:
  /// **'Ends the next morning'**
  String get schedOvernight;

  /// No description provided for @schedNoDays.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one day.'**
  String get schedNoDays;

  /// No description provided for @schedSameTimes.
  ///
  /// In en, this message translates to:
  /// **'Start and end cannot be the same.'**
  String get schedSameTimes;

  /// No description provided for @schedSummaryCustom.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 time range} other{{count} time ranges}}'**
  String schedSummaryCustom(int count);

  /// No description provided for @dayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get dayMon;

  /// No description provided for @dayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get dayTue;

  /// No description provided for @dayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get dayWed;

  /// No description provided for @dayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get dayThu;

  /// No description provided for @dayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get dayFri;

  /// No description provided for @daySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get daySat;

  /// No description provided for @daySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get daySun;

  /// No description provided for @modesTitle.
  ///
  /// In en, this message translates to:
  /// **'Home, Away and Night'**
  String get modesTitle;

  /// No description provided for @modesIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose which cameras alert in each mode. Events are recorded in every mode.'**
  String get modesIntro;

  /// No description provided for @modesHomeHint.
  ///
  /// In en, this message translates to:
  /// **'When someone is at home, for example during the day.'**
  String get modesHomeHint;

  /// No description provided for @modesAwayHint.
  ///
  /// In en, this message translates to:
  /// **'When everyone is out.'**
  String get modesAwayHint;

  /// No description provided for @modesNightHint.
  ///
  /// In en, this message translates to:
  /// **'When everyone is asleep.'**
  String get modesNightHint;

  /// No description provided for @modesNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get modesNow;

  /// No description provided for @modesNoCameras.
  ///
  /// In en, this message translates to:
  /// **'Add a camera first.'**
  String get modesNoCameras;

  /// No description provided for @settingsPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get settingsPeople;

  /// No description provided for @settingsPeopleSub.
  ///
  /// In en, this message translates to:
  /// **'Who can see this home'**
  String get settingsPeopleSub;

  /// No description provided for @peopleTitle.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get peopleTitle;

  /// No description provided for @peopleIntro.
  ///
  /// In en, this message translates to:
  /// **'Everyone here can watch the cameras and get alerts.'**
  String get peopleIntro;

  /// No description provided for @peopleYou.
  ///
  /// In en, this message translates to:
  /// **'{name} (you)'**
  String peopleYou(String name);

  /// No description provided for @roleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get roleOwner;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @roleViewer.
  ///
  /// In en, this message translates to:
  /// **'Viewer'**
  String get roleViewer;

  /// No description provided for @roleAdminHint.
  ///
  /// In en, this message translates to:
  /// **'Can watch, get alerts and change settings'**
  String get roleAdminHint;

  /// No description provided for @roleViewerHint.
  ///
  /// In en, this message translates to:
  /// **'Can watch and get alerts'**
  String get roleViewerHint;

  /// No description provided for @peopleInvited.
  ///
  /// In en, this message translates to:
  /// **'Invited'**
  String get peopleInvited;

  /// No description provided for @peopleInvitedUntil.
  ///
  /// In en, this message translates to:
  /// **'Invited · link works until {date}'**
  String peopleInvitedUntil(String date);

  /// No description provided for @peopleInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite someone'**
  String get peopleInvite;

  /// No description provided for @peopleMakeAdmin.
  ///
  /// In en, this message translates to:
  /// **'Make admin'**
  String get peopleMakeAdmin;

  /// No description provided for @peopleMakeViewer.
  ///
  /// In en, this message translates to:
  /// **'Make viewer'**
  String get peopleMakeViewer;

  /// No description provided for @peopleRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from this home'**
  String get peopleRemove;

  /// No description provided for @peopleRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String peopleRemoveTitle(String name);

  /// No description provided for @peopleRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'They stop seeing the cameras and getting alerts straight away.'**
  String get peopleRemoveBody;

  /// No description provided for @peopleRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} no longer has access'**
  String peopleRemoved(String name);

  /// No description provided for @peopleLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave this home'**
  String get peopleLeave;

  /// No description provided for @peopleLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave {home}?'**
  String peopleLeaveTitle(String home);

  /// No description provided for @peopleLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'You stop seeing the cameras and getting alerts. Someone will need to invite you again.'**
  String get peopleLeaveBody;

  /// No description provided for @peopleCancelInvite.
  ///
  /// In en, this message translates to:
  /// **'Cancel invite'**
  String get peopleCancelInvite;

  /// No description provided for @peopleShareAgain.
  ///
  /// In en, this message translates to:
  /// **'Share link again'**
  String get peopleShareAgain;

  /// No description provided for @inviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite someone'**
  String get inviteTitle;

  /// No description provided for @inviteEmail.
  ///
  /// In en, this message translates to:
  /// **'Their email'**
  String get inviteEmail;

  /// No description provided for @inviteEmailHint.
  ///
  /// In en, this message translates to:
  /// **'They must sign in with this email to join.'**
  String get inviteEmailHint;

  /// No description provided for @inviteRole.
  ///
  /// In en, this message translates to:
  /// **'What can they do?'**
  String get inviteRole;

  /// No description provided for @inviteShare.
  ///
  /// In en, this message translates to:
  /// **'Share invite'**
  String get inviteShare;

  /// No description provided for @inviteHow.
  ///
  /// In en, this message translates to:
  /// **'Opens WhatsApp, SMS or email on your phone with a link to join.'**
  String get inviteHow;

  /// No description provided for @inviteMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} invited you to see the cameras at {home} on Sconce. Install the app, sign in with {email}, then open this link: {link}'**
  String inviteMessage(String name, String home, String email, String link);

  /// No description provided for @inviteAlreadyMember.
  ///
  /// In en, this message translates to:
  /// **'This person is already in your home.'**
  String get inviteAlreadyMember;

  /// No description provided for @inviteTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many invites today. Try again tomorrow.'**
  String get inviteTooMany;

  /// No description provided for @inviteCreated.
  ///
  /// In en, this message translates to:
  /// **'Invite created. Share the link with them.'**
  String get inviteCreated;

  /// No description provided for @invitedCardTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} invited you to {home}'**
  String invitedCardTitle(String name, String home);

  /// No description provided for @invitedCardBodyViewer.
  ///
  /// In en, this message translates to:
  /// **'You will be able to watch the cameras and get alerts.'**
  String get invitedCardBodyViewer;

  /// No description provided for @invitedCardBodyAdmin.
  ///
  /// In en, this message translates to:
  /// **'You will be able to watch, get alerts and change settings.'**
  String get invitedCardBodyAdmin;

  /// No description provided for @invitedJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get invitedJoin;

  /// No description provided for @invitedDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get invitedDecline;

  /// No description provided for @invitedJoined.
  ///
  /// In en, this message translates to:
  /// **'You joined {home}'**
  String invitedJoined(String home);

  /// No description provided for @invitedWrongEmail.
  ///
  /// In en, this message translates to:
  /// **'This invite is for a different email address. Sign in with the email it was sent to.'**
  String get invitedWrongEmail;

  /// No description provided for @invitedOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'Opening your invite'**
  String get invitedOpenTitle;

  /// No description provided for @invitedNotFound.
  ///
  /// In en, this message translates to:
  /// **'This invite has expired or was cancelled. Ask for a new one.'**
  String get invitedNotFound;

  /// No description provided for @lostAccess.
  ///
  /// In en, this message translates to:
  /// **'You no longer have access to this home.'**
  String get lostAccess;

  /// No description provided for @lockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Sconce'**
  String get lockReason;

  /// No description provided for @lockTitle.
  ///
  /// In en, this message translates to:
  /// **'Sconce is locked'**
  String get lockTitle;

  /// No description provided for @lockHintBio.
  ///
  /// In en, this message translates to:
  /// **'Use your fingerprint or face, or enter your PIN'**
  String get lockHintBio;

  /// No description provided for @lockHintPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get lockHintPin;

  /// No description provided for @lockUseBio.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint or face'**
  String get lockUseBio;

  /// No description provided for @lockForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN? Sign in again'**
  String get lockForgot;

  /// No description provided for @lockWrongPin.
  ///
  /// In en, this message translates to:
  /// **'That PIN is not right.'**
  String get lockWrongPin;

  /// No description provided for @lockWait.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Try again in {seconds} s.'**
  String lockWait(int seconds);

  /// No description provided for @lockWaitShort.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait a moment.'**
  String get lockWaitShort;

  /// No description provided for @lockSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Lock the app'**
  String get lockSetupTitle;

  /// No description provided for @lockSetupHead.
  ///
  /// In en, this message translates to:
  /// **'Use your fingerprint or face to open Sconce'**
  String get lockSetupHead;

  /// No description provided for @lockSetupHeadPin.
  ///
  /// In en, this message translates to:
  /// **'Use a PIN to open Sconce'**
  String get lockSetupHeadPin;

  /// No description provided for @lockSetupBody.
  ///
  /// In en, this message translates to:
  /// **'Anyone who picks up your phone will not see your cameras.'**
  String get lockSetupBody;

  /// No description provided for @lockTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get lockTurnOn;

  /// No description provided for @lockNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get lockNotNow;

  /// No description provided for @lockChoosePin.
  ///
  /// In en, this message translates to:
  /// **'Choose a 4-digit PIN. You can use it if your fingerprint or face does not work.'**
  String get lockChoosePin;

  /// No description provided for @lockRepeatPin.
  ///
  /// In en, this message translates to:
  /// **'Enter the same PIN again.'**
  String get lockRepeatPin;

  /// No description provided for @lockPinsDiffer.
  ///
  /// In en, this message translates to:
  /// **'The PINs did not match. Choose a PIN again.'**
  String get lockPinsDiffer;

  /// No description provided for @lockCurrentPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your current PIN.'**
  String get lockCurrentPin;

  /// No description provided for @lockPinChanged.
  ///
  /// In en, this message translates to:
  /// **'PIN changed'**
  String get lockPinChanged;

  /// No description provided for @settingsProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get settingsProfile;

  /// No description provided for @settingsHub.
  ///
  /// In en, this message translates to:
  /// **'Hub'**
  String get settingsHub;

  /// No description provided for @settingsHubSub.
  ///
  /// In en, this message translates to:
  /// **'Name, status, offline alerts'**
  String get settingsHubSub;

  /// No description provided for @settingsSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSecurity;

  /// No description provided for @settingsSecuritySub.
  ///
  /// In en, this message translates to:
  /// **'App lock, password, signed-in phones'**
  String get settingsSecuritySub;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @settingsPrivacySub.
  ///
  /// In en, this message translates to:
  /// **'What we keep and where'**
  String get settingsPrivacySub;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get profileName;

  /// No description provided for @profilePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get profilePhone;

  /// No description provided for @profilePhoneHint.
  ///
  /// In en, this message translates to:
  /// **'For example +91 98765 43210'**
  String get profilePhoneHint;

  /// No description provided for @profileEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency contact'**
  String get profileEmergency;

  /// No description provided for @profileEmergencyHint.
  ///
  /// In en, this message translates to:
  /// **'Told by SMS if your hub cannot reach the internet (coming later).'**
  String get profileEmergencyHint;

  /// No description provided for @profileEmergencyName.
  ///
  /// In en, this message translates to:
  /// **'Their name'**
  String get profileEmergencyName;

  /// No description provided for @profileEmergencyPhone.
  ///
  /// In en, this message translates to:
  /// **'Their phone number'**
  String get profileEmergencyPhone;

  /// No description provided for @profileBadPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter the number with the country code, for example +91 98765 43210.'**
  String get profileBadPhone;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get profileSaved;

  /// No description provided for @profileChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get profileChangePhoto;

  /// No description provided for @profileRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get profileRemovePhoto;

  /// No description provided for @profilePhotoTooBig.
  ///
  /// In en, this message translates to:
  /// **'That photo is too large. Choose another.'**
  String get profilePhotoTooBig;

  /// No description provided for @securityTitle.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get securityTitle;

  /// No description provided for @securityLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get securityLock;

  /// No description provided for @securityLockSub.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint, face or PIN to open Sconce'**
  String get securityLockSub;

  /// No description provided for @securityBio.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint or face'**
  String get securityBio;

  /// No description provided for @securityChangePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get securityChangePin;

  /// No description provided for @securityChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get securityChangePassword;

  /// No description provided for @securityCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get securityCurrentPassword;

  /// No description provided for @securityNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get securityNewPassword;

  /// No description provided for @securityPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get securityPasswordChanged;

  /// No description provided for @securitySignOutAll.
  ///
  /// In en, this message translates to:
  /// **'Sign out of all phones'**
  String get securitySignOutAll;

  /// No description provided for @securitySignOutAllSub.
  ///
  /// In en, this message translates to:
  /// **'Ends every sign-in, including this one, within a minute'**
  String get securitySignOutAllSub;

  /// No description provided for @securitySignOutAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of all phones?'**
  String get securitySignOutAllTitle;

  /// No description provided for @securitySignOutAllBody.
  ///
  /// In en, this message translates to:
  /// **'Every phone signed in to your account stops seeing your cameras and getting alerts. You will need to sign in again here too.'**
  String get securitySignOutAllBody;

  /// No description provided for @camSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'{name}'**
  String camSettingsTitle(String name);

  /// No description provided for @camSettingsNamePlace.
  ///
  /// In en, this message translates to:
  /// **'Name and place'**
  String get camSettingsNamePlace;

  /// No description provided for @camSettingsAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get camSettingsAlerts;

  /// No description provided for @camSettingsSignal.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi signal'**
  String get camSettingsSignal;

  /// No description provided for @camSignalGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get camSignalGood;

  /// No description provided for @camSignalFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get camSignalFair;

  /// No description provided for @camSignalPoor.
  ///
  /// In en, this message translates to:
  /// **'Weak: move the camera or router closer'**
  String get camSignalPoor;

  /// No description provided for @camSettingsPower.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get camSettingsPower;

  /// No description provided for @camPowerMains.
  ///
  /// In en, this message translates to:
  /// **'Mains · backup cell {percent}%'**
  String camPowerMains(int percent);

  /// No description provided for @camPowerBattery.
  ///
  /// In en, this message translates to:
  /// **'On backup cell · {percent}%'**
  String camPowerBattery(int percent);

  /// No description provided for @camSettingsFirmware.
  ///
  /// In en, this message translates to:
  /// **'Software version'**
  String get camSettingsFirmware;

  /// No description provided for @camSettingsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove camera'**
  String get camSettingsRemove;

  /// No description provided for @camRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String camRemoveTitle(String name);

  /// No description provided for @camRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'The camera stops recording and alerting. Its past events stay until they are cleaned up. You can add it again by scanning its code.'**
  String get camRemoveBody;

  /// No description provided for @camRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed'**
  String camRemoved(String name);

  /// No description provided for @camRename.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get camRename;

  /// No description provided for @hubSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Hub'**
  String get hubSettingsTitle;

  /// No description provided for @hubSettingsName.
  ///
  /// In en, this message translates to:
  /// **'Home name'**
  String get hubSettingsName;

  /// No description provided for @hubSettingsStatus.
  ///
  /// In en, this message translates to:
  /// **'Hub status'**
  String get hubSettingsStatus;

  /// No description provided for @hubSettingsOffline.
  ///
  /// In en, this message translates to:
  /// **'Tell me if the hub goes offline'**
  String get hubSettingsOffline;

  /// No description provided for @hubSettingsOfflineSub.
  ///
  /// In en, this message translates to:
  /// **'After 3 minutes without contact'**
  String get hubSettingsOfflineSub;

  /// No description provided for @hubSettingsReset.
  ///
  /// In en, this message translates to:
  /// **'To give this hub to someone else, press and hold the reset button on the hub for 10 seconds.'**
  String get hubSettingsReset;

  /// No description provided for @hubSettingsRelease.
  ///
  /// In en, this message translates to:
  /// **'Remove hub from my account'**
  String get hubSettingsRelease;

  /// No description provided for @hubReleaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {home}?'**
  String hubReleaseTitle(String home);

  /// No description provided for @hubReleaseBody.
  ///
  /// In en, this message translates to:
  /// **'All recordings on the hub are deleted, and everyone you invited loses access. This cannot be undone.'**
  String get hubReleaseBody;

  /// No description provided for @hubReleaseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove and delete recordings'**
  String get hubReleaseConfirm;

  /// No description provided for @hubReleased.
  ///
  /// In en, this message translates to:
  /// **'The hub was removed from your account.'**
  String get hubReleased;

  /// No description provided for @hubSettingsNameSaved.
  ///
  /// In en, this message translates to:
  /// **'Name saved'**
  String get hubSettingsNameSaved;

  /// No description provided for @hubStatusTitle2.
  ///
  /// In en, this message translates to:
  /// **'Hub status'**
  String get hubStatusTitle2;

  /// No description provided for @hubStatusInternet.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get hubStatusInternet;

  /// No description provided for @hubStatusSim.
  ///
  /// In en, this message translates to:
  /// **'SIM'**
  String get hubStatusSim;

  /// No description provided for @hubStatusSimValue.
  ///
  /// In en, this message translates to:
  /// **'{operator} · signal {bars} of 4'**
  String hubStatusSimValue(String operator, int bars);

  /// No description provided for @hubStatusNoSim.
  ///
  /// In en, this message translates to:
  /// **'No SIM'**
  String get hubStatusNoSim;

  /// No description provided for @hubStatusData.
  ///
  /// In en, this message translates to:
  /// **'Mobile data this month'**
  String get hubStatusData;

  /// No description provided for @hubStatusDataValue.
  ///
  /// In en, this message translates to:
  /// **'{size}'**
  String hubStatusDataValue(String size);

  /// No description provided for @hubStatusPower.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get hubStatusPower;

  /// No description provided for @hubStatusBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup battery'**
  String get hubStatusBackup;

  /// No description provided for @hubStatusStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get hubStatusStorage;

  /// No description provided for @hubStatusFirmware.
  ///
  /// In en, this message translates to:
  /// **'Software version'**
  String get hubStatusFirmware;

  /// No description provided for @hubStatusCameras.
  ///
  /// In en, this message translates to:
  /// **'Cameras'**
  String get hubStatusCameras;

  /// No description provided for @hubStatusConnection.
  ///
  /// In en, this message translates to:
  /// **'Your phone reaches it'**
  String get hubStatusConnection;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacyTitle;

  /// No description provided for @privacyRecordingsHead.
  ///
  /// In en, this message translates to:
  /// **'Your recordings stay at home'**
  String get privacyRecordingsHead;

  /// No description provided for @privacyRecordings.
  ///
  /// In en, this message translates to:
  /// **'Video, snapshots and clips stay on the memory card in your hub. Our servers pass video between your phone and your hub without being able to see it.'**
  String get privacyRecordings;

  /// No description provided for @privacyKeepHead.
  ///
  /// In en, this message translates to:
  /// **'What we keep'**
  String get privacyKeepHead;

  /// No description provided for @privacyKeepAccount.
  ///
  /// In en, this message translates to:
  /// **'Your account: name, email, phone number, photo and emergency contact.'**
  String get privacyKeepAccount;

  /// No description provided for @privacyKeepHomes.
  ///
  /// In en, this message translates to:
  /// **'Which homes you belong to and your role in each.'**
  String get privacyKeepHomes;

  /// No description provided for @privacyKeepPhones.
  ///
  /// In en, this message translates to:
  /// **'Your phones, so we can send alerts to them.'**
  String get privacyKeepPhones;

  /// No description provided for @privacyNoTracking.
  ///
  /// In en, this message translates to:
  /// **'We do not use analytics, advertising or tracking. Crash reports are not collected in this version.'**
  String get privacyNoTracking;

  /// No description provided for @privacyDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get privacyDelete;

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteTitle;

  /// No description provided for @deleteWarning.
  ///
  /// In en, this message translates to:
  /// **'This deletes your account. For homes you own, all recordings on the hub are deleted and everyone you invited loses access. This cannot be undone.'**
  String get deleteWarning;

  /// No description provided for @deleteConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to confirm.'**
  String get deleteConfirmPassword;

  /// No description provided for @deleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get deleteButton;

  /// No description provided for @deleteNeedsGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in again with Google, then delete your account.'**
  String get deleteNeedsGoogle;

  /// No description provided for @deleteDone.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted.'**
  String get deleteDone;

  /// No description provided for @noticeTitle.
  ///
  /// In en, this message translates to:
  /// **'{camera} · {what}'**
  String noticeTitle(String camera, String what);

  /// No description provided for @noticeAt.
  ///
  /// In en, this message translates to:
  /// **'at {time}'**
  String noticeAt(String time);

  /// No description provided for @noticeViewLive.
  ///
  /// In en, this message translates to:
  /// **'View live'**
  String get noticeViewLive;

  /// No description provided for @noticeSnooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze 30 min'**
  String get noticeSnooze;

  /// No description provided for @noticeSnoozed.
  ///
  /// In en, this message translates to:
  /// **'{camera} snoozed for 30 minutes'**
  String noticeSnoozed(String camera);

  /// No description provided for @noticeHubOffline.
  ///
  /// In en, this message translates to:
  /// **'Your hub is offline'**
  String get noticeHubOffline;

  /// No description provided for @noticeHubOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Check it has power and internet.'**
  String get noticeHubOfflineBody;

  /// No description provided for @noticeHubOnline.
  ///
  /// In en, this message translates to:
  /// **'Your hub is back online'**
  String get noticeHubOnline;

  /// No description provided for @noticeDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get noticeDismiss;

  /// No description provided for @pushFallbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Sconce'**
  String get pushFallbackTitle;

  /// Shown when an alert cannot be read on this phone. Must reveal nothing.
  ///
  /// In en, this message translates to:
  /// **'New activity at home'**
  String get pushFallbackBody;

  /// No description provided for @channelAlerts.
  ///
  /// In en, this message translates to:
  /// **'Camera alerts'**
  String get channelAlerts;

  /// No description provided for @channelAlertsDescription.
  ///
  /// In en, this message translates to:
  /// **'Movement and other alerts from your cameras'**
  String get channelAlertsDescription;

  /// No description provided for @channelHub.
  ///
  /// In en, this message translates to:
  /// **'Hub status'**
  String get channelHub;

  /// No description provided for @channelHubDescription.
  ///
  /// In en, this message translates to:
  /// **'When your hub goes offline or comes back'**
  String get channelHubDescription;

  /// No description provided for @privacyCameraOn.
  ///
  /// In en, this message translates to:
  /// **'Camera on'**
  String get privacyCameraOn;

  /// No description provided for @privacyCameraOnBody.
  ///
  /// In en, this message translates to:
  /// **'Recording, live view and alerts'**
  String get privacyCameraOnBody;

  /// No description provided for @privacyCameraOffBody.
  ///
  /// In en, this message translates to:
  /// **'Off: not recording, streaming or alerting'**
  String get privacyCameraOffBody;

  /// No description provided for @privacyTurnedOff.
  ///
  /// In en, this message translates to:
  /// **'Turned off'**
  String get privacyTurnedOff;

  /// No description provided for @privacyOffChip.
  ///
  /// In en, this message translates to:
  /// **'Off for privacy'**
  String get privacyOffChip;

  /// No description provided for @privacyLiveOff.
  ///
  /// In en, this message translates to:
  /// **'This camera is turned off for privacy.'**
  String get privacyLiveOff;

  /// No description provided for @privacyLiveTitle.
  ///
  /// In en, this message translates to:
  /// **'{camera} is turned off'**
  String privacyLiveTitle(String camera);

  /// No description provided for @privacyLiveBody.
  ///
  /// In en, this message translates to:
  /// **'It is not recording, streaming or sending alerts.'**
  String get privacyLiveBody;

  /// No description provided for @privacyTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn camera on'**
  String get privacyTurnOn;

  /// No description provided for @privacyAskAdmin.
  ///
  /// In en, this message translates to:
  /// **'The owner or an admin can turn it back on.'**
  String get privacyAskAdmin;

  /// No description provided for @privacyTurnedOffSaid.
  ///
  /// In en, this message translates to:
  /// **'{camera} is off'**
  String privacyTurnedOffSaid(String camera);

  /// No description provided for @privacyTurnedOnSaid.
  ///
  /// In en, this message translates to:
  /// **'{camera} is on'**
  String privacyTurnedOnSaid(String camera);

  /// No description provided for @statusPrivate.
  ///
  /// In en, this message translates to:
  /// **'No alerts: the camera is turned off'**
  String get statusPrivate;

  /// No description provided for @zonesTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity zones'**
  String get zonesTitle;

  /// No description provided for @zonesTileNone.
  ///
  /// In en, this message translates to:
  /// **'Whole picture'**
  String get zonesTileNone;

  /// No description provided for @zonesTileCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 zone} other{{count} zones}}'**
  String zonesTileCount(int count);

  /// No description provided for @zonesNone.
  ///
  /// In en, this message translates to:
  /// **'Movement anywhere in the picture can alert. Add a zone to choose where.'**
  String get zonesNone;

  /// No description provided for @zonesExplainAlert.
  ///
  /// In en, this message translates to:
  /// **'Only movement inside the green areas alerts. Grey areas are always ignored.'**
  String get zonesExplainAlert;

  /// No description provided for @zonesExplainIgnore.
  ///
  /// In en, this message translates to:
  /// **'Movement in the grey areas is ignored. Everywhere else can alert.'**
  String get zonesExplainIgnore;

  /// No description provided for @zonesDragHint.
  ///
  /// In en, this message translates to:
  /// **'Drag the white dots to change the shape. Press and hold a dot to remove it.'**
  String get zonesDragHint;

  /// No description provided for @zonesNoPicture.
  ///
  /// In en, this message translates to:
  /// **'No picture from the camera right now. You can still draw the zones.'**
  String get zonesNoPicture;

  /// No description provided for @zoneAdd.
  ///
  /// In en, this message translates to:
  /// **'Add zone'**
  String get zoneAdd;

  /// No description provided for @zonesMax.
  ///
  /// In en, this message translates to:
  /// **'At most {count} zones'**
  String zonesMax(int count);

  /// No description provided for @zoneDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Zone {n}'**
  String zoneDefaultName(int n);

  /// No description provided for @zoneKindAlert.
  ///
  /// In en, this message translates to:
  /// **'Alert here'**
  String get zoneKindAlert;

  /// No description provided for @zoneKindIgnore.
  ///
  /// In en, this message translates to:
  /// **'Ignore here'**
  String get zoneKindIgnore;

  /// No description provided for @zoneAddCorner.
  ///
  /// In en, this message translates to:
  /// **'Add a corner'**
  String get zoneAddCorner;

  /// No description provided for @zoneRename.
  ///
  /// In en, this message translates to:
  /// **'Rename zone'**
  String get zoneRename;

  /// No description provided for @zoneDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete zone'**
  String get zoneDelete;

  /// No description provided for @zoneCorner.
  ///
  /// In en, this message translates to:
  /// **'Corner {n}'**
  String zoneCorner(int n);

  /// No description provided for @zonesDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving the zones?'**
  String get zonesDiscardTitle;

  /// No description provided for @zonesKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get zonesKeepEditing;

  /// No description provided for @zonesDiscard.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get zonesDiscard;

  /// No description provided for @soundTitle.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get soundTitle;

  /// No description provided for @soundTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Listen and talk'**
  String get soundTurnOn;

  /// No description provided for @soundListening.
  ///
  /// In en, this message translates to:
  /// **'You can hear the camera. Hold the button to talk through it.'**
  String get soundListening;

  /// No description provided for @soundHoldToTalk.
  ///
  /// In en, this message translates to:
  /// **'Hold to talk'**
  String get soundHoldToTalk;

  /// No description provided for @soundTalking.
  ///
  /// In en, this message translates to:
  /// **'Talking…'**
  String get soundTalking;

  /// No description provided for @soundTalkBusy.
  ///
  /// In en, this message translates to:
  /// **'Someone else is talking through this camera. Try again when they stop.'**
  String get soundTalkBusy;

  /// No description provided for @soundSomeoneTalking.
  ///
  /// In en, this message translates to:
  /// **'Someone in your home is talking through this camera.'**
  String get soundSomeoneTalking;

  /// No description provided for @soundMicDenied.
  ///
  /// In en, this message translates to:
  /// **'To talk, allow the microphone for Sconce in your phone\'s settings.'**
  String get soundMicDenied;

  /// No description provided for @soundSiren.
  ///
  /// In en, this message translates to:
  /// **'Siren'**
  String get soundSiren;

  /// No description provided for @soundSirenTitle.
  ///
  /// In en, this message translates to:
  /// **'Sound the siren on {camera}?'**
  String soundSirenTitle(String camera);

  /// No description provided for @soundSirenBody.
  ///
  /// In en, this message translates to:
  /// **'It plays loudly for 30 seconds. You can stop it sooner.'**
  String get soundSirenBody;

  /// No description provided for @soundSirenPlay.
  ///
  /// In en, this message translates to:
  /// **'Sound siren'**
  String get soundSirenPlay;

  /// No description provided for @soundSirenPlaying.
  ///
  /// In en, this message translates to:
  /// **'Siren playing'**
  String get soundSirenPlaying;

  /// No description provided for @soundMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get soundMessage;

  /// No description provided for @soundMessagePlaying.
  ///
  /// In en, this message translates to:
  /// **'Message playing'**
  String get soundMessagePlaying;

  /// No description provided for @soundStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get soundStop;

  /// No description provided for @soundPlayMessage.
  ///
  /// In en, this message translates to:
  /// **'Play a message'**
  String get soundPlayMessage;

  /// No description provided for @soundNoMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Record one in Settings › Hub › Spoken messages.'**
  String get soundNoMessages;

  /// No description provided for @soundSeconds.
  ///
  /// In en, this message translates to:
  /// **'{n} s'**
  String soundSeconds(int n);

  /// No description provided for @messagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Spoken messages'**
  String get messagesTitle;

  /// No description provided for @messagesTileHint.
  ///
  /// In en, this message translates to:
  /// **'Short recordings a camera can play'**
  String get messagesTileHint;

  /// No description provided for @messagesIntro.
  ///
  /// In en, this message translates to:
  /// **'Record a short message, like \"Please leave the parcel at the gate\". Anyone in your home can play it through a camera from live view.'**
  String get messagesIntro;

  /// No description provided for @messagesNone.
  ///
  /// In en, this message translates to:
  /// **'No messages yet.'**
  String get messagesNone;

  /// No description provided for @messagesListen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get messagesListen;

  /// No description provided for @messagesRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Record a message'**
  String get messagesRecordTitle;

  /// No description provided for @messagesRecordHint.
  ///
  /// In en, this message translates to:
  /// **'Hold the button and speak, up to {seconds} seconds. The microphone is on only while you hold it.'**
  String messagesRecordHint(int seconds);

  /// No description provided for @messagesHoldToRecord.
  ///
  /// In en, this message translates to:
  /// **'Hold to record'**
  String get messagesHoldToRecord;

  /// No description provided for @messagesRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording… let go to finish'**
  String get messagesRecording;

  /// No description provided for @messagesListenTake.
  ///
  /// In en, this message translates to:
  /// **'Listen ({seconds} s)'**
  String messagesListenTake(int seconds);

  /// No description provided for @messagesName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get messagesName;

  /// No description provided for @messagesNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Parcel at the gate'**
  String get messagesNameHint;

  /// No description provided for @messagesSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved \"{name}\"'**
  String messagesSaved(String name);

  /// No description provided for @messagesFull.
  ///
  /// In en, this message translates to:
  /// **'The hub keeps {count} messages. Delete one to record another.'**
  String messagesFull(int count);

  /// No description provided for @messagesDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String messagesDeleteTitle(String name);

  /// No description provided for @messagesDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It is removed from the hub for everyone.'**
  String get messagesDeleteBody;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @activityTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activityTitle;

  /// No description provided for @activityTileHint.
  ///
  /// In en, this message translates to:
  /// **'Who watched, who changed what, new phones'**
  String get activityTileHint;

  /// No description provided for @activityIntro.
  ///
  /// In en, this message translates to:
  /// **'What happened in your home over the last 90 days. Only the owner and admins see this.'**
  String get activityIntro;

  /// No description provided for @activityEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet'**
  String get activityEmpty;

  /// No description provided for @activityOlder.
  ///
  /// In en, this message translates to:
  /// **'Show older'**
  String get activityOlder;

  /// No description provided for @activitySomeone.
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get activitySomeone;

  /// No description provided for @activityRemovedCamera.
  ///
  /// In en, this message translates to:
  /// **'a removed camera'**
  String get activityRemovedCamera;

  /// No description provided for @actLive.
  ///
  /// In en, this message translates to:
  /// **'{who} watched {camera} live'**
  String actLive(String who, String camera);

  /// No description provided for @actLiveRemote.
  ///
  /// In en, this message translates to:
  /// **'{who} watched {camera} live from outside home'**
  String actLiveRemote(String who, String camera);

  /// No description provided for @actTalked.
  ///
  /// In en, this message translates to:
  /// **'{who} talked through {camera}'**
  String actTalked(String who, String camera);

  /// No description provided for @actSiren.
  ///
  /// In en, this message translates to:
  /// **'{who} sounded the siren on {camera}'**
  String actSiren(String who, String camera);

  /// No description provided for @actMessagePlayed.
  ///
  /// In en, this message translates to:
  /// **'{who} played \"{name}\" on {camera}'**
  String actMessagePlayed(String who, String name, String camera);

  /// No description provided for @actPrivacyOn.
  ///
  /// In en, this message translates to:
  /// **'{who} turned {camera} off'**
  String actPrivacyOn(String who, String camera);

  /// No description provided for @actPrivacyOff.
  ///
  /// In en, this message translates to:
  /// **'{who} turned {camera} back on'**
  String actPrivacyOff(String who, String camera);

  /// No description provided for @actCameraRenamed.
  ///
  /// In en, this message translates to:
  /// **'{who} renamed a camera to {name}'**
  String actCameraRenamed(String who, String name);

  /// No description provided for @actAlertsChanged.
  ///
  /// In en, this message translates to:
  /// **'{who} changed alerts for {camera}'**
  String actAlertsChanged(String who, String camera);

  /// No description provided for @actZonesChanged.
  ///
  /// In en, this message translates to:
  /// **'{who} changed activity zones for {camera}'**
  String actZonesChanged(String who, String camera);

  /// No description provided for @actModeChanged.
  ///
  /// In en, this message translates to:
  /// **'{who} switched the home to {mode}'**
  String actModeChanged(String who, String mode);

  /// No description provided for @actModesChanged.
  ///
  /// In en, this message translates to:
  /// **'{who} changed which cameras alert in {mode}'**
  String actModesChanged(String who, String mode);

  /// No description provided for @actHubRenamed.
  ///
  /// In en, this message translates to:
  /// **'{who} renamed the home to {name}'**
  String actHubRenamed(String who, String name);

  /// No description provided for @actMessageAdded.
  ///
  /// In en, this message translates to:
  /// **'{who} recorded \"{name}\"'**
  String actMessageAdded(String who, String name);

  /// No description provided for @actMessageRemoved.
  ///
  /// In en, this message translates to:
  /// **'{who} deleted \"{name}\"'**
  String actMessageRemoved(String who, String name);

  /// No description provided for @actMemberJoined.
  ///
  /// In en, this message translates to:
  /// **'{who} joined the home'**
  String actMemberJoined(String who);

  /// No description provided for @actMemberRole.
  ///
  /// In en, this message translates to:
  /// **'{who} is now {role}'**
  String actMemberRole(String who, String role);

  /// No description provided for @actMemberLeft.
  ///
  /// In en, this message translates to:
  /// **'{who} left the home'**
  String actMemberLeft(String who);

  /// No description provided for @actNewPhone.
  ///
  /// In en, this message translates to:
  /// **'{who} signed in on a new phone'**
  String actNewPhone(String who);

  /// No description provided for @actOther.
  ///
  /// In en, this message translates to:
  /// **'{who} changed something'**
  String actOther(String who);

  /// No description provided for @notifSimData.
  ///
  /// In en, this message translates to:
  /// **'SIM data running out'**
  String get notifSimData;

  /// No description provided for @evSimData.
  ///
  /// In en, this message translates to:
  /// **'SIM data running out'**
  String get evSimData;

  /// No description provided for @simTitle.
  ///
  /// In en, this message translates to:
  /// **'Mobile data'**
  String get simTitle;

  /// No description provided for @simIntro.
  ///
  /// In en, this message translates to:
  /// **'Your hub uses its SIM only when the home internet is down. This counts what it used this month, so the data pack does not run out by surprise.'**
  String get simIntro;

  /// No description provided for @simUsedOf.
  ///
  /// In en, this message translates to:
  /// **'{used} of {limit}'**
  String simUsedOf(String used, String limit);

  /// No description provided for @simUsedNoLimit.
  ///
  /// In en, this message translates to:
  /// **'{used} used'**
  String simUsedNoLimit(String used);

  /// No description provided for @simPeriod.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String simPeriod(String start, String end);

  /// No description provided for @simNoLimitHint.
  ///
  /// In en, this message translates to:
  /// **'Set your data pack\'s size below to be warned before it runs out.'**
  String get simNoLimitHint;

  /// No description provided for @simDaily.
  ///
  /// In en, this message translates to:
  /// **'Each day'**
  String get simDaily;

  /// No description provided for @simByUse.
  ///
  /// In en, this message translates to:
  /// **'What used it'**
  String get simByUse;

  /// No description provided for @simUseLive.
  ///
  /// In en, this message translates to:
  /// **'Live view and clips'**
  String get simUseLive;

  /// No description provided for @simUseAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts and pictures'**
  String get simUseAlerts;

  /// No description provided for @simUseControl.
  ///
  /// In en, this message translates to:
  /// **'Staying connected'**
  String get simUseControl;

  /// No description provided for @simUseOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get simUseOther;

  /// No description provided for @simSettings.
  ///
  /// In en, this message translates to:
  /// **'Your data pack'**
  String get simSettings;

  /// No description provided for @simLimit.
  ///
  /// In en, this message translates to:
  /// **'Monthly data'**
  String get simLimit;

  /// No description provided for @simNoLimit.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get simNoLimit;

  /// No description provided for @simWarnAt.
  ///
  /// In en, this message translates to:
  /// **'Warn me at {percent}%'**
  String simWarnAt(int percent);

  /// No description provided for @simResetDay.
  ///
  /// In en, this message translates to:
  /// **'Renews on day {day} of the month'**
  String simResetDay(int day);

  /// No description provided for @simSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get simSaved;

  /// No description provided for @simAdminOnly.
  ///
  /// In en, this message translates to:
  /// **'The owner or an admin can set the data pack.'**
  String get simAdminOnly;

  /// No description provided for @updTitle.
  ///
  /// In en, this message translates to:
  /// **'Software updates'**
  String get updTitle;

  /// No description provided for @updTileAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get updTileAvailable;

  /// No description provided for @updTileCurrent.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get updTileCurrent;

  /// No description provided for @updHub.
  ///
  /// In en, this message translates to:
  /// **'Hub'**
  String get updHub;

  /// No description provided for @updVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String updVersion(String version);

  /// No description provided for @updNew.
  ///
  /// In en, this message translates to:
  /// **'{current}, new: {next}'**
  String updNew(String current, String next);

  /// No description provided for @updAllCurrent.
  ///
  /// In en, this message translates to:
  /// **'Everything is up to date.'**
  String get updAllCurrent;

  /// No description provided for @updNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updNow;

  /// No description provided for @updConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Update now?'**
  String get updConfirmTitle;

  /// No description provided for @updConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'It takes a few minutes. Cameras update first, then the hub restarts. Keep everything plugged in. Alerts pause while a device restarts.'**
  String get updConfirmBody;

  /// No description provided for @updDoNotUnplug.
  ///
  /// In en, this message translates to:
  /// **'Do not unplug the hub or cameras until this says done.'**
  String get updDoNotUnplug;

  /// No description provided for @updUpdating.
  ///
  /// In en, this message translates to:
  /// **'Updating {name} ({n} of {total})'**
  String updUpdating(String name, int n, int total);

  /// No description provided for @updDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading… {percent}%'**
  String updDownloading(int percent);

  /// No description provided for @updInstalling.
  ///
  /// In en, this message translates to:
  /// **'Installing…'**
  String get updInstalling;

  /// No description provided for @updRestarting.
  ///
  /// In en, this message translates to:
  /// **'Restarting… this can take a minute'**
  String get updRestarting;

  /// No description provided for @updDone.
  ///
  /// In en, this message translates to:
  /// **'Done. Everything is up to date.'**
  String get updDone;

  /// No description provided for @updFailed.
  ///
  /// In en, this message translates to:
  /// **'The update did not finish: {error}. Your devices kept the old version.'**
  String updFailed(String error);

  /// No description provided for @updAdminOnly.
  ///
  /// In en, this message translates to:
  /// **'The owner or an admin can start updates.'**
  String get updAdminOnly;

  /// No description provided for @smsTitle.
  ///
  /// In en, this message translates to:
  /// **'Text messages'**
  String get smsTitle;

  /// No description provided for @smsTileHint.
  ///
  /// In en, this message translates to:
  /// **'When the hub cannot reach the internet'**
  String get smsTileHint;

  /// No description provided for @smsIntro.
  ///
  /// In en, this message translates to:
  /// **'If the hub loses the internet but its SIM still has signal, it texts these numbers instead of sending notifications.'**
  String get smsIntro;

  /// No description provided for @smsEnabled.
  ///
  /// In en, this message translates to:
  /// **'Text me when notifications cannot get through'**
  String get smsEnabled;

  /// No description provided for @smsCost.
  ///
  /// In en, this message translates to:
  /// **'Texts are charged to the hub\'s SIM plan. To keep that small, the hub sends at most {cap} a day and the same kind of alert at most once an hour.'**
  String smsCost(int cap);

  /// No description provided for @smsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Texts are not encrypted, so they say only what happened, which camera and when.'**
  String get smsPrivacy;

  /// No description provided for @smsNumbers.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get smsNumbers;

  /// No description provided for @smsAddMine.
  ///
  /// In en, this message translates to:
  /// **'Add my number ({phone})'**
  String smsAddMine(String phone);

  /// No description provided for @smsAddEmergency.
  ///
  /// In en, this message translates to:
  /// **'Add {name} ({phone})'**
  String smsAddEmergency(String name, String phone);

  /// No description provided for @smsAddOther.
  ///
  /// In en, this message translates to:
  /// **'Add another number'**
  String get smsAddOther;

  /// No description provided for @smsMax.
  ///
  /// In en, this message translates to:
  /// **'Up to 3 numbers.'**
  String get smsMax;

  /// No description provided for @smsNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get smsNameLabel;

  /// No description provided for @smsPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get smsPhoneLabel;

  /// No description provided for @smsBadPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a 10-digit mobile number.'**
  String get smsBadPhone;

  /// No description provided for @smsTest.
  ///
  /// In en, this message translates to:
  /// **'Send a test text'**
  String get smsTest;

  /// No description provided for @smsTestSent.
  ///
  /// In en, this message translates to:
  /// **'Test sent to {count, plural, =1{1 number} other{{count} numbers}}'**
  String smsTestSent(int count);

  /// No description provided for @smsSentToday.
  ///
  /// In en, this message translates to:
  /// **'{sent} of {cap} texts sent today'**
  String smsSentToday(int sent, int cap);

  /// No description provided for @smsOwnerOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the owner can change text messages.'**
  String get smsOwnerOnly;

  /// No description provided for @errSmsLimit.
  ///
  /// In en, this message translates to:
  /// **'The hub already sent its 10 texts today. Try again tomorrow.'**
  String get errSmsLimit;

  /// No description provided for @errNoSimSignal.
  ///
  /// In en, this message translates to:
  /// **'The hub\'s SIM has no signal right now.'**
  String get errNoSimSignal;

  /// No description provided for @autoTitle.
  ///
  /// In en, this message translates to:
  /// **'Arm when everyone leaves'**
  String get autoTitle;

  /// No description provided for @autoTileOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get autoTileOn;

  /// No description provided for @autoTileOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get autoTileOff;

  /// No description provided for @autoIntro.
  ///
  /// In en, this message translates to:
  /// **'When every phone taking part has left home, Sconce switches to Away. Each person chooses whether their phone takes part.'**
  String get autoIntro;

  /// No description provided for @autoEnabled.
  ///
  /// In en, this message translates to:
  /// **'Switch to Away when everyone has left'**
  String get autoEnabled;

  /// No description provided for @autoAsks.
  ///
  /// In en, this message translates to:
  /// **'The first {count, plural, =1{time} other{{count} times}}, it asks before switching.'**
  String autoAsks(int count);

  /// No description provided for @autoNoMoreAsks.
  ///
  /// In en, this message translates to:
  /// **'It now switches without asking.'**
  String get autoNoMoreAsks;

  /// No description provided for @autoDisarm.
  ///
  /// In en, this message translates to:
  /// **'Switch to Home when someone arrives'**
  String get autoDisarm;

  /// No description provided for @autoDisarmHint.
  ///
  /// In en, this message translates to:
  /// **'Only after Sconce itself switched to Away. A mode you chose stays.'**
  String get autoDisarmHint;

  /// No description provided for @autoPhones.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No phones take part yet} =1{1 phone takes part} other{{count} phones take part}}'**
  String autoPhones(int count);

  /// No description provided for @autoThisPhone.
  ///
  /// In en, this message translates to:
  /// **'Use this phone\'s location'**
  String get autoThisPhone;

  /// No description provided for @autoThisPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Turn on while you are at home. Your location stays on this phone; only \"left\" or \"arrived\" is sent.'**
  String get autoThisPhoneHint;

  /// No description provided for @autoWhy.
  ///
  /// In en, this message translates to:
  /// **'To notice when you leave, even with the app closed, Sconce needs your location \"all the time\". It never sends your location anywhere.'**
  String get autoWhy;

  /// No description provided for @autoAllowAlways.
  ///
  /// In en, this message translates to:
  /// **'On the next screen, choose \"Allow all the time\".'**
  String get autoAllowAlways;

  /// No description provided for @autoDenied.
  ///
  /// In en, this message translates to:
  /// **'Without location \"all the time\", this phone cannot take part. You can change this in your phone\'s settings.'**
  String get autoDenied;

  /// No description provided for @autoAdminOnly.
  ///
  /// In en, this message translates to:
  /// **'The owner or an admin can turn this on for the home.'**
  String get autoAdminOnly;

  /// No description provided for @evEveryoneLeft.
  ///
  /// In en, this message translates to:
  /// **'Everyone has left home'**
  String get evEveryoneLeft;

  /// No description provided for @evAutoMode.
  ///
  /// In en, this message translates to:
  /// **'Mode changed by location'**
  String get evAutoMode;

  /// No description provided for @notifEveryoneLeft.
  ///
  /// In en, this message translates to:
  /// **'Everyone has left home'**
  String get notifEveryoneLeft;

  /// No description provided for @notifAutoMode.
  ///
  /// In en, this message translates to:
  /// **'Mode changed by location'**
  String get notifAutoMode;

  /// No description provided for @noticeSwitchAway.
  ///
  /// In en, this message translates to:
  /// **'Switch to Away'**
  String get noticeSwitchAway;

  /// No description provided for @shortcutAway.
  ///
  /// In en, this message translates to:
  /// **'Switch to Away'**
  String get shortcutAway;

  /// No description provided for @shortcutHome.
  ///
  /// In en, this message translates to:
  /// **'Switch to Home'**
  String get shortcutHome;

  /// No description provided for @shortcutLastEvent.
  ///
  /// In en, this message translates to:
  /// **'Last alert'**
  String get shortcutLastEvent;

  /// No description provided for @shortcutModeDone.
  ///
  /// In en, this message translates to:
  /// **'Switched to {mode}'**
  String shortcutModeDone(String mode);

  /// No description provided for @shortcutViewer.
  ///
  /// In en, this message translates to:
  /// **'Only the owner or an admin can change the mode.'**
  String get shortcutViewer;

  /// No description provided for @widgetNoAlerts.
  ///
  /// In en, this message translates to:
  /// **'No alerts yet'**
  String get widgetNoAlerts;

  /// No description provided for @widgetLast.
  ///
  /// In en, this message translates to:
  /// **'Last: {what} at {time}'**
  String widgetLast(String what, String time);

  /// No description provided for @gridTitle.
  ///
  /// In en, this message translates to:
  /// **'All cameras'**
  String get gridTitle;

  /// No description provided for @gridOpen.
  ///
  /// In en, this message translates to:
  /// **'See all cameras'**
  String get gridOpen;

  /// No description provided for @gridHintLocal.
  ///
  /// In en, this message translates to:
  /// **'Pictures refresh every 2 seconds. Tap a camera for live video.'**
  String get gridHintLocal;

  /// No description provided for @gridHintRemote.
  ///
  /// In en, this message translates to:
  /// **'Away from home, pictures refresh every 10 seconds to save data. Tap a camera for live video.'**
  String get gridHintRemote;

  /// No description provided for @labelPerson.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get labelPerson;

  /// No description provided for @labelVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get labelVehicle;

  /// No description provided for @labelAnimal.
  ///
  /// In en, this message translates to:
  /// **'Animal'**
  String get labelAnimal;

  /// No description provided for @notifLabelsTitle.
  ///
  /// In en, this message translates to:
  /// **'What movement alerts you'**
  String get notifLabelsTitle;

  /// No description provided for @notifLabelsHint.
  ///
  /// In en, this message translates to:
  /// **'Your hub can tell what moved. Movement it cannot name still alerts.'**
  String get notifLabelsHint;

  /// No description provided for @notifLabelAnimalHint.
  ///
  /// In en, this message translates to:
  /// **'Off at first: pets and street dogs cause many alerts.'**
  String get notifLabelAnimalHint;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup'**
  String get backupTitle;

  /// No description provided for @backupTileHint.
  ///
  /// In en, this message translates to:
  /// **'Keep important clips if the hub is lost'**
  String get backupTileHint;

  /// No description provided for @backupIntro.
  ///
  /// In en, this message translates to:
  /// **'Clips you mark important are copied to the cloud, so they survive if the hub is stolen or its card fails. They are locked with your home\'s key before they leave the house: nobody else, not even Sconce, can watch them.'**
  String get backupIntro;

  /// No description provided for @backupEnabled.
  ///
  /// In en, this message translates to:
  /// **'Back up important clips'**
  String get backupEnabled;

  /// No description provided for @backupOwnerOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the owner can turn this on or off.'**
  String get backupOwnerOnly;

  /// No description provided for @backupUsage.
  ///
  /// In en, this message translates to:
  /// **'{clips, plural, =0{No clips yet} =1{1 clip} other{{clips} clips}} · {used} of {limit}'**
  String backupUsage(int clips, String used, String limit);

  /// No description provided for @backupFull.
  ///
  /// In en, this message translates to:
  /// **'Backup space is full. Un-mark some important clips to make room.'**
  String get backupFull;

  /// No description provided for @backupOffNote.
  ///
  /// In en, this message translates to:
  /// **'Turning this off deletes every copy in the cloud.'**
  String get backupOffNote;

  /// No description provided for @backupOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn off cloud backup?'**
  String get backupOffTitle;

  /// No description provided for @backupOffAction.
  ///
  /// In en, this message translates to:
  /// **'Turn off and delete copies'**
  String get backupOffAction;

  /// No description provided for @backupInCloud.
  ///
  /// In en, this message translates to:
  /// **'In the cloud'**
  String get backupInCloud;

  /// No description provided for @backupSave.
  ///
  /// In en, this message translates to:
  /// **'Save to phone'**
  String get backupSave;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to your photos'**
  String get backupSaved;

  /// No description provided for @backupNoKey.
  ///
  /// In en, this message translates to:
  /// **'This phone does not have the key for that clip yet. Open the app at home once, then try again.'**
  String get backupNoKey;

  /// No description provided for @evDetailBackup.
  ///
  /// In en, this message translates to:
  /// **'Cloud copy'**
  String get evDetailBackup;

  /// No description provided for @criticalTitle.
  ///
  /// In en, this message translates to:
  /// **'Break through silent mode'**
  String get criticalTitle;

  /// No description provided for @criticalHint.
  ///
  /// In en, this message translates to:
  /// **'Security alerts while your home is in Away or Night sound even when your phone is on silent or Do Not Disturb.'**
  String get criticalHint;

  /// No description provided for @errMessageLimit.
  ///
  /// In en, this message translates to:
  /// **'The hub keeps 6 messages. Delete one to record another.'**
  String get errMessageLimit;

  /// No description provided for @errUpdateRunning.
  ///
  /// In en, this message translates to:
  /// **'An update is already running. Wait until it says done.'**
  String get errUpdateRunning;

  /// No description provided for @errStorageFull.
  ///
  /// In en, this message translates to:
  /// **'The hub\'s card is full and cannot free space. Unmark some important clips.'**
  String get errStorageFull;

  /// No description provided for @errCameraLimit.
  ///
  /// In en, this message translates to:
  /// **'This hub already has as many cameras as it can take.'**
  String get errCameraLimit;

  /// No description provided for @errNotFound.
  ///
  /// In en, this message translates to:
  /// **'That is no longer there. It may have been removed.'**
  String get errNotFound;

  /// No description provided for @errConflict.
  ///
  /// In en, this message translates to:
  /// **'Something changed meanwhile. Pull down to refresh and try again.'**
  String get errConflict;

  /// No description provided for @errRecentLogin.
  ///
  /// In en, this message translates to:
  /// **'For safety, sign in again and then try once more.'**
  String get errRecentLogin;

  /// No description provided for @errEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email first: open the link we sent you.'**
  String get errEmailNotVerified;

  /// No description provided for @errUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Your hub cannot do this yet. A software update may add it.'**
  String get errUnsupported;

  /// No description provided for @errCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sign-in was cancelled.'**
  String get errCancelled;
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
