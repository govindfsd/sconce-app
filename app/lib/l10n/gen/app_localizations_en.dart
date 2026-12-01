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

  @override
  String get setupStopTitle => 'Stop setting up?';

  @override
  String get setupStopBody => 'You can start again from the home screen.';

  @override
  String get setupStop => 'Stop';

  @override
  String get setupKeepGoing => 'Keep going';

  @override
  String get scanCameraWhy =>
      'We use your camera only to read the code. Nothing is recorded.';

  @override
  String get scanAllowCamera => 'Allow camera';

  @override
  String get scanDenied => 'Camera access is off for Sconce.';

  @override
  String get scanOpenSettings => 'Open settings';

  @override
  String get scanTypeInstead => 'Type the code instead';

  @override
  String get scanUseScanner => 'Scan the code instead';

  @override
  String get hubAddTitle => 'Add hub';

  @override
  String get hubScanHint => 'Point at the code on the bottom of the hub.';

  @override
  String get hubTypeId => 'Hub ID (for example HUB-7Q3K9X)';

  @override
  String get hubTypeCode => 'Code (26 letters and numbers)';

  @override
  String get hubInvalidCode =>
      'That is not a Sconce hub code. Check you are scanning the code on the hub.';

  @override
  String get hubFindTitle => 'Finding your hub';

  @override
  String get hubFindBody =>
      'Keep your phone near the hub. Its light should be blinking blue.';

  @override
  String get hubBluetoothWhy =>
      'We use Bluetooth to give your hub your Wi-Fi details.';

  @override
  String get hubUseTempWifi => 'Use the hub\'s Wi-Fi instead';

  @override
  String get hubTempTitle => 'Connect to your hub';

  @override
  String get hubTempBody =>
      'Your phone will join the hub\'s own Wi-Fi for a minute. You will not have internet during this step.';

  @override
  String get hubTempNetwork => 'Network';

  @override
  String get hubTempPasswordAuto => 'Password filled in for you';

  @override
  String get hubTempJoin => 'Join';

  @override
  String hubTempFailed(String ssid, String password) {
    return 'Your phone did not join the hub\'s Wi-Fi. Open Wi-Fi settings, join $ssid with password $password, then come back and tap Join.';
  }

  @override
  String get hubTryBluetooth => 'Try Bluetooth again';

  @override
  String get hubNotOurHub =>
      'This is not the hub on your sticker. For your safety we stopped. Check you scanned the right hub.';

  @override
  String get hubAlreadySetUp =>
      'This hub already belongs to someone. To set it up again, press and hold its reset button for 10 seconds.';

  @override
  String get hubWifiTitle => 'Your home Wi-Fi';

  @override
  String get hubWifiPick => 'Choose the Wi-Fi network the hub should use.';

  @override
  String get hubWifiNotListed => 'My network is not listed';

  @override
  String get hubWifiName => 'Network name';

  @override
  String get hubWifiPassword => 'Wi-Fi password';

  @override
  String get hubWifi24 =>
      'The hub works with 2.4 GHz Wi-Fi only. If you do not see your network, move the hub closer to your router.';

  @override
  String get hubWifiConnect => 'Connect';

  @override
  String get hubWifiRefresh => 'Look again';

  @override
  String get hubWifiOpen => 'Open network';

  @override
  String get hubWifiNoneFound =>
      'The hub cannot see any Wi-Fi. Move it closer to your router and tap Look again.';

  @override
  String get hubConnectingTitle => 'Connecting your hub';

  @override
  String hubStepJoining(String ssid) {
    return 'Joining $ssid';
  }

  @override
  String get hubStepAddress => 'Getting an address';

  @override
  String get hubStepInternet => 'Checking the internet';

  @override
  String get hubStepSconce => 'Reaching Sconce';

  @override
  String get hubStepClaim => 'Adding the hub to your account';

  @override
  String get hubFailWrongPassword =>
      'The Wi-Fi password is not right. Check it and try again.';

  @override
  String get hubFailNotFound =>
      'The hub cannot find this network. Check the name, or move the hub closer to your router.';

  @override
  String get hubFailNoAddress =>
      'Your router did not let the hub join. Restart the router and try again.';

  @override
  String get hubFailNoInternet =>
      'This Wi-Fi has no internet right now. Check your router, then try again.';

  @override
  String get hubFailRelay =>
      'The hub is online but cannot reach Sconce. Wait a minute and try again.';

  @override
  String get hubFailTimeout =>
      'This is taking too long. Check the hub has power and try again.';

  @override
  String get hubFailEmail =>
      'Confirm your email address first, then try again.';

  @override
  String get hubChangeWifi => 'Change Wi-Fi details';

  @override
  String get hubReadyTitle => 'Your hub is ready';

  @override
  String get hubReadyBody =>
      'Give your home a name. Family members will see it.';

  @override
  String get hubReadyName => 'Home name';

  @override
  String get hubReadySim =>
      'Your home internet is not working, so the hub is using its SIM for now.';

  @override
  String get hubAddCamera => 'Add a camera';

  @override
  String get camAddTitle => 'Add camera';

  @override
  String get camScanHint =>
      'Put the camera where you want it and switch it on. Then scan the code on its back.';

  @override
  String get camTypeId => 'Camera ID (for example CAM-4F2A1C)';

  @override
  String get camTypeKey => 'Code';

  @override
  String get camInvalidCode => 'That is not a Sconce camera code.';

  @override
  String get camWrongCode =>
      'This code does not match the camera. Scan the code on the camera\'s back again.';

  @override
  String get camHubFull =>
      'Your hub already has as many cameras as it can handle.';

  @override
  String get camAlreadyAdded => 'This camera is already added to a hub.';

  @override
  String get camForbidden => 'Only the owner or an admin can add cameras.';

  @override
  String get camSettingUpTitle => 'Setting up the camera';

  @override
  String get camStepWifi => 'Giving it your Wi-Fi';

  @override
  String get camStepJoining => 'Camera joining Wi-Fi';

  @override
  String get camStepHub => 'Connecting to your hub';

  @override
  String get camSettingUpHint =>
      'Keep your phone near the camera. This takes about a minute.';

  @override
  String get camFailWifi =>
      'The camera could not join your Wi-Fi. Check the camera is within reach of your router.';

  @override
  String get camFailHub =>
      'The camera joined Wi-Fi but cannot find your hub. Check both are on the same network.';

  @override
  String get camFailTimeout =>
      'The camera did not connect within 3 minutes. Check it has power and try again.';

  @override
  String get camFailProvisioning =>
      'Setting up real cameras is not available in this test version yet.';

  @override
  String get camNameTitle => 'Name this camera';

  @override
  String get camPlaceFront => 'Front door';

  @override
  String get camPlaceGate => 'Gate';

  @override
  String get camPlaceGarden => 'Garden';

  @override
  String get camPlaceOther => 'Other';

  @override
  String get camName => 'Camera name';

  @override
  String get camNameHint => 'The name appears in your notifications.';

  @override
  String get camPlaceLabel => 'Where is it?';

  @override
  String get camAimTitle => 'Check the view';

  @override
  String get camAimBody =>
      'Turn the camera by hand until the door or gate fills the picture.';

  @override
  String get camAimDone => 'Looks good';

  @override
  String get camAwayNote =>
      'Your home is in Away mode, so this camera will alert you. Switch to Home on the home screen when you are in.';

  @override
  String get camNotifyTitle => 'Get alerts';

  @override
  String get camNotifyHead => 'Want to know when someone comes?';

  @override
  String get camNotifyBody =>
      'We will tell you when a camera sees movement while you are away.';

  @override
  String get camNotifyAllow => 'Allow notifications';

  @override
  String get camNotifyLater => 'Not now';

  @override
  String get camDoneTitle => 'Camera added';

  @override
  String camDoneBody(String name) {
    return '$name is watching.';
  }

  @override
  String get camAddAnother => 'Add another camera';

  @override
  String get camGoHome => 'Go to home';

  @override
  String get liveVideo => 'Live video';

  @override
  String get liveConnecting => 'Connecting to the camera…';

  @override
  String get liveFailed => 'The video did not start.';

  @override
  String get liveReconnecting => 'Reconnecting…';

  @override
  String get livePaused => 'Paused';

  @override
  String get liveSnapshot => 'Snapshot';

  @override
  String get liveRecord => 'Record 15 s';

  @override
  String get liveRecording => 'Recording…';

  @override
  String get liveFullScreen => 'Full screen';

  @override
  String get liveExitFullScreen => 'Exit full screen';

  @override
  String get liveSaved => 'Saved to your photos';

  @override
  String get liveSaveDenied =>
      'Sconce cannot save to your photos. Allow it in your phone\'s settings.';

  @override
  String get liveClipSaved => 'Clip saved to your photos';

  @override
  String get liveBusy =>
      'Two live views are already open. Try again in a moment.';

  @override
  String get liveCameraOffline => 'This camera is offline. Check it has power.';

  @override
  String get liveQuality => 'Picture quality';

  @override
  String get liveQualityLow => 'Low';

  @override
  String get liveQualityMedium => 'Medium';

  @override
  String get liveQualityHigh => 'High';

  @override
  String liveQualityPerMinute(String quality, String mb) {
    return '$quality · about $mb MB a minute';
  }

  @override
  String get liveQualityNote =>
      'On mobile data we start at Low. Your choice is remembered for Wi-Fi and mobile data separately.';

  @override
  String liveMobileData(String mb) {
    return 'On mobile data · about $mb MB a minute';
  }

  @override
  String liveDataUsed(String mb) {
    return '$mb MB used while watching';
  }

  @override
  String get liveSnapshotsOnly =>
      'Slow connection: showing a new picture every 2 seconds.';

  @override
  String get liveTryFullVideo => 'Try video again';

  @override
  String get liveSlow => 'Slow connection';

  @override
  String get navHome => 'Home';

  @override
  String get navEvents => 'Events';

  @override
  String get eventsTitle => 'Events';

  @override
  String get eventsEmptyTitle => 'Nothing has happened yet';

  @override
  String get eventsEmptyBody =>
      'When a camera sees movement, it will show here with a short clip.';

  @override
  String get eventsNoMatchTitle => 'No events match these filters';

  @override
  String get eventsNoMatchBody => 'Try another camera, day or kind of event.';

  @override
  String get eventsClearFilters => 'Clear filters';

  @override
  String get eventsLoadMoreFailed => 'Could not load older events.';

  @override
  String get eventsToday => 'Today';

  @override
  String get eventsYesterday => 'Yesterday';

  @override
  String get eventsLast7 => 'Last 7 days';

  @override
  String get eventsAnyDay => 'Any day';

  @override
  String get eventsPickDay => 'Pick a day';

  @override
  String get eventsAllCameras => 'All cameras';

  @override
  String get eventsAllKinds => 'All kinds';

  @override
  String get eventsImportantOnly => 'Important';

  @override
  String get eventsGroupMotion => 'Movement';

  @override
  String get eventsGroupPerson => 'People';

  @override
  String get eventsGroupCamera => 'Camera alerts';

  @override
  String get eventsGroupHub => 'Hub alerts';

  @override
  String get eventsGroupManual => 'Your recordings';

  @override
  String get eventsStorage => 'Storage';

  @override
  String get evMotion => 'Movement';

  @override
  String get evPerson => 'Person';

  @override
  String get evTamper => 'Camera moved or covered';

  @override
  String get evManual => 'Recorded by you';

  @override
  String get evCameraOffline => 'Camera went offline';

  @override
  String get evCameraBatteryLow => 'Camera battery low';

  @override
  String get evHubOnBattery => 'Hub on backup power';

  @override
  String get evHubInternetLost => 'Hub lost home internet';

  @override
  String get evStorageLow => 'Storage problem';

  @override
  String get evUnknown => 'Activity';

  @override
  String get evHub => 'Hub';

  @override
  String get evRemovedCamera => 'Removed camera';

  @override
  String evSeconds(int n) {
    return '$n s';
  }

  @override
  String get evImportant => 'Important';

  @override
  String get evDetailType => 'What happened';

  @override
  String get evDetailCamera => 'Camera';

  @override
  String get evDetailTime => 'When';

  @override
  String get evDetailLength => 'Length';

  @override
  String get evDetailMode => 'Mode at the time';

  @override
  String get evDetailAlert => 'Alert sent';

  @override
  String get evYes => 'Yes';

  @override
  String get evNo => 'No';

  @override
  String get evDownload => 'Download';

  @override
  String get evShare => 'Share';

  @override
  String get evMarkImportant => 'Mark important';

  @override
  String get evUnmarkImportant => 'Not important';

  @override
  String get evDelete => 'Delete';

  @override
  String get evDeleteTitle => 'Delete this event?';

  @override
  String get evDeleteBody =>
      'The clip is removed from your hub for everyone in your home.';

  @override
  String get evDeleted => 'Event deleted';

  @override
  String get evWatchLive => 'Watch live';

  @override
  String get evNoClip => 'There is no clip for this event.';

  @override
  String get evClipFailed => 'The clip did not play.';

  @override
  String get evImportantLimit =>
      'Too many clips are marked important. Unmark some to keep this one.';

  @override
  String evShareText(String camera, String time) {
    return '$camera, $time';
  }

  @override
  String get storageTitle => 'Storage';

  @override
  String storageDays(int days) {
    return 'About $days days of recordings fit';
  }

  @override
  String get storageDaysUnknown =>
      'We will know how many days fit after a day of recording';

  @override
  String storagePolicy(int at, int to) {
    return 'When the card is $at% full, the oldest clips are removed until it is $to% full. Clips marked important are kept.';
  }

  @override
  String get storageUsed => 'Used';

  @override
  String storageUsedValue(String used, String total) {
    return '$used of $total GB';
  }

  @override
  String get storageOldest => 'Oldest clip';

  @override
  String get storageImportant => 'Important clips';

  @override
  String get storageHealth => 'Memory card';

  @override
  String get storageHealthGood => 'Working normally';

  @override
  String get storageHealthFailing => 'Failing: replace the memory card soon';

  @override
  String get storageWhere =>
      'Your recordings stay on the memory card in your hub, at home. They are not stored on the internet.';

  @override
  String get navSettings => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationsSub =>
      'What you are told about, and quiet hours';

  @override
  String get settingsModes => 'Home, Away and Night';

  @override
  String get settingsModesSub => 'Which cameras alert in each mode';

  @override
  String get settingsCameras => 'Cameras';

  @override
  String get settingsCameraSub => 'Alerts, sensitivity and times';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get settingsSignOutTitle => 'Sign out of Sconce?';

  @override
  String get settingsSignOutBody =>
      'You will stop getting alerts on this phone until you sign in again.';

  @override
  String get settingsSaveFailed =>
      'That change was not saved. Check your connection and try again.';

  @override
  String get settingsOnlyAdmins =>
      'Only the owner or an admin can change these settings.';

  @override
  String get notifTitle => 'Notifications';

  @override
  String get notifIntro =>
      'These choices are yours. They do not change what others in your home are told.';

  @override
  String get notifMotion => 'Movement';

  @override
  String get notifPerson => 'Person';

  @override
  String get notifTamper => 'Camera moved or covered';

  @override
  String get notifCameraOffline => 'Camera offline';

  @override
  String get notifCameraBattery => 'Camera battery low';

  @override
  String get notifHubBattery => 'Hub on backup power';

  @override
  String get notifHubInternet => 'Hub lost home internet';

  @override
  String get notifStorage => 'Storage problem';

  @override
  String get notifQuietHours => 'Quiet hours';

  @override
  String get notifQuietHoursSub =>
      'No movement or person alerts during these hours';

  @override
  String get notifQuietFrom => 'From';

  @override
  String get notifQuietTo => 'To';

  @override
  String get notifQuietStillAlerts =>
      'Even during quiet hours you are still told if a camera is moved, covered or goes offline, or if the hub loses power or internet.';

  @override
  String camAlertsTitle(String name) {
    return '$name alerts';
  }

  @override
  String get camAlertsSwitch => 'Alerts from this camera';

  @override
  String get camAlertsSensitivity => 'Sensitivity';

  @override
  String get camAlertsSensitivityHint =>
      'Lower it if leaves or passing cars cause alerts.';

  @override
  String get camSensLow => 'Low';

  @override
  String get camSensMedium => 'Medium';

  @override
  String get camSensHigh => 'High';

  @override
  String get camAlertsWhen => 'When';

  @override
  String get camAlertsSnooze => 'Snooze for me';

  @override
  String get camAlertsSnoozeHint =>
      'Only you stop getting alerts from this camera for a while.';

  @override
  String get camSnoozeOff => 'Off';

  @override
  String get camSnooze30 => '30 minutes';

  @override
  String get camSnooze60 => '1 hour';

  @override
  String get camSnooze120 => '2 hours';

  @override
  String get camSnooze480 => '8 hours';

  @override
  String camSnoozedUntil(String time) {
    return 'Until $time';
  }

  @override
  String get statusOn => 'This camera alerts right now.';

  @override
  String get statusOffline => 'This camera is offline, so it cannot alert.';

  @override
  String get statusSwitchedOff => 'Alerts from this camera are off.';

  @override
  String statusNotInMode(String mode) {
    return 'Not alerting now: this camera is not chosen for $mode mode.';
  }

  @override
  String get statusOutsideSchedule =>
      'Not alerting now: outside the times you chose.';

  @override
  String statusSnoozed(String time) {
    return 'You snoozed this camera until $time.';
  }

  @override
  String get schedAlways => 'All the time';

  @override
  String get schedNight => 'Every night, 10 pm to 6 am';

  @override
  String get schedWeekdays => 'Weekdays, 9 am to 6 pm';

  @override
  String get schedCustom => 'Choose times';

  @override
  String get schedTitle => 'When to alert';

  @override
  String get schedIntro =>
      'This camera alerts only during these times. Times are in India time.';

  @override
  String get schedAddRange => 'Add another time';

  @override
  String get schedRemove => 'Remove';

  @override
  String get schedFrom => 'From';

  @override
  String get schedTo => 'To';

  @override
  String get schedOvernight => 'Ends the next morning';

  @override
  String get schedNoDays => 'Choose at least one day.';

  @override
  String get schedSameTimes => 'Start and end cannot be the same.';

  @override
  String schedSummaryCustom(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count time ranges',
      one: '1 time range',
    );
    return '$_temp0';
  }

  @override
  String get dayMon => 'Mon';

  @override
  String get dayTue => 'Tue';

  @override
  String get dayWed => 'Wed';

  @override
  String get dayThu => 'Thu';

  @override
  String get dayFri => 'Fri';

  @override
  String get daySat => 'Sat';

  @override
  String get daySun => 'Sun';

  @override
  String get modesTitle => 'Home, Away and Night';

  @override
  String get modesIntro =>
      'Choose which cameras alert in each mode. Events are recorded in every mode.';

  @override
  String get modesHomeHint =>
      'When someone is at home, for example during the day.';

  @override
  String get modesAwayHint => 'When everyone is out.';

  @override
  String get modesNightHint => 'When everyone is asleep.';

  @override
  String get modesNow => 'Now';

  @override
  String get modesNoCameras => 'Add a camera first.';

  @override
  String get settingsPeople => 'People';

  @override
  String get settingsPeopleSub => 'Who can see this home';

  @override
  String get peopleTitle => 'People';

  @override
  String get peopleIntro =>
      'Everyone here can watch the cameras and get alerts.';

  @override
  String peopleYou(String name) {
    return '$name (you)';
  }

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleViewer => 'Viewer';

  @override
  String get roleAdminHint => 'Can watch, get alerts and change settings';

  @override
  String get roleViewerHint => 'Can watch and get alerts';

  @override
  String get peopleInvited => 'Invited';

  @override
  String peopleInvitedUntil(String date) {
    return 'Invited · link works until $date';
  }

  @override
  String get peopleInvite => 'Invite someone';

  @override
  String get peopleMakeAdmin => 'Make admin';

  @override
  String get peopleMakeViewer => 'Make viewer';

  @override
  String get peopleRemove => 'Remove from this home';

  @override
  String peopleRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get peopleRemoveBody =>
      'They stop seeing the cameras and getting alerts straight away.';

  @override
  String peopleRemoved(String name) {
    return '$name no longer has access';
  }

  @override
  String get peopleLeave => 'Leave this home';

  @override
  String peopleLeaveTitle(String home) {
    return 'Leave $home?';
  }

  @override
  String get peopleLeaveBody =>
      'You stop seeing the cameras and getting alerts. Someone will need to invite you again.';

  @override
  String get peopleCancelInvite => 'Cancel invite';

  @override
  String get peopleShareAgain => 'Share link again';

  @override
  String get inviteTitle => 'Invite someone';

  @override
  String get inviteEmail => 'Their email';

  @override
  String get inviteEmailHint => 'They must sign in with this email to join.';

  @override
  String get inviteRole => 'What can they do?';

  @override
  String get inviteShare => 'Share invite';

  @override
  String get inviteHow =>
      'Opens WhatsApp, SMS or email on your phone with a link to join.';

  @override
  String inviteMessage(String name, String home, String email, String link) {
    return '$name invited you to see the cameras at $home on Sconce. Install the app, sign in with $email, then open this link: $link';
  }

  @override
  String get inviteAlreadyMember => 'This person is already in your home.';

  @override
  String get inviteTooMany => 'Too many invites today. Try again tomorrow.';

  @override
  String get inviteCreated => 'Invite created. Share the link with them.';

  @override
  String invitedCardTitle(String name, String home) {
    return '$name invited you to $home';
  }

  @override
  String get invitedCardBodyViewer =>
      'You will be able to watch the cameras and get alerts.';

  @override
  String get invitedCardBodyAdmin =>
      'You will be able to watch, get alerts and change settings.';

  @override
  String get invitedJoin => 'Join';

  @override
  String get invitedDecline => 'Decline';

  @override
  String invitedJoined(String home) {
    return 'You joined $home';
  }

  @override
  String get invitedWrongEmail =>
      'This invite is for a different email address. Sign in with the email it was sent to.';

  @override
  String get invitedOpenTitle => 'Opening your invite';

  @override
  String get invitedNotFound =>
      'This invite has expired or was cancelled. Ask for a new one.';

  @override
  String get lostAccess => 'You no longer have access to this home.';

  @override
  String get lockReason => 'Unlock Sconce';

  @override
  String get lockTitle => 'Sconce is locked';

  @override
  String get lockHintBio => 'Use your fingerprint or face, or enter your PIN';

  @override
  String get lockHintPin => 'Enter your PIN';

  @override
  String get lockUseBio => 'Use fingerprint or face';

  @override
  String get lockForgot => 'Forgot PIN? Sign in again';

  @override
  String get lockWrongPin => 'That PIN is not right.';

  @override
  String lockWait(int seconds) {
    return 'Too many tries. Try again in $seconds s.';
  }

  @override
  String get lockWaitShort => 'Too many tries. Wait a moment.';

  @override
  String get lockSetupTitle => 'Lock the app';

  @override
  String get lockSetupHead => 'Use your fingerprint or face to open Sconce';

  @override
  String get lockSetupHeadPin => 'Use a PIN to open Sconce';

  @override
  String get lockSetupBody =>
      'Anyone who picks up your phone will not see your cameras.';

  @override
  String get lockTurnOn => 'Turn on';

  @override
  String get lockNotNow => 'Not now';

  @override
  String get lockChoosePin =>
      'Choose a 4-digit PIN. You can use it if your fingerprint or face does not work.';

  @override
  String get lockRepeatPin => 'Enter the same PIN again.';

  @override
  String get lockPinsDiffer => 'The PINs did not match. Choose a PIN again.';

  @override
  String get lockCurrentPin => 'Enter your current PIN.';

  @override
  String get lockPinChanged => 'PIN changed';

  @override
  String get settingsProfile => 'Profile';

  @override
  String get settingsHub => 'Hub';

  @override
  String get settingsHubSub => 'Name, status, offline alerts';

  @override
  String get settingsSecurity => 'Security';

  @override
  String get settingsSecuritySub => 'App lock, password, signed-in phones';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsPrivacySub => 'What we keep and where';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileName => 'Your name';

  @override
  String get profilePhone => 'Phone number';

  @override
  String get profilePhoneHint => 'For example +91 98765 43210';

  @override
  String get profileEmergency => 'Emergency contact';

  @override
  String get profileEmergencyHint =>
      'Told by SMS if your hub cannot reach the internet (coming later).';

  @override
  String get profileEmergencyName => 'Their name';

  @override
  String get profileEmergencyPhone => 'Their phone number';

  @override
  String get profileBadPhone =>
      'Enter the number with the country code, for example +91 98765 43210.';

  @override
  String get profileSaved => 'Saved';

  @override
  String get profileChangePhoto => 'Change photo';

  @override
  String get profileRemovePhoto => 'Remove photo';

  @override
  String get profilePhotoTooBig => 'That photo is too large. Choose another.';

  @override
  String get securityTitle => 'Security';

  @override
  String get securityLock => 'App lock';

  @override
  String get securityLockSub => 'Fingerprint, face or PIN to open Sconce';

  @override
  String get securityBio => 'Use fingerprint or face';

  @override
  String get securityChangePin => 'Change PIN';

  @override
  String get securityChangePassword => 'Change password';

  @override
  String get securityCurrentPassword => 'Current password';

  @override
  String get securityNewPassword => 'New password';

  @override
  String get securityPasswordChanged => 'Password changed';

  @override
  String get securitySignOutAll => 'Sign out of all phones';

  @override
  String get securitySignOutAllSub =>
      'Ends every sign-in, including this one, within a minute';

  @override
  String get securitySignOutAllTitle => 'Sign out of all phones?';

  @override
  String get securitySignOutAllBody =>
      'Every phone signed in to your account stops seeing your cameras and getting alerts. You will need to sign in again here too.';

  @override
  String camSettingsTitle(String name) {
    return '$name';
  }

  @override
  String get camSettingsNamePlace => 'Name and place';

  @override
  String get camSettingsAlerts => 'Alerts';

  @override
  String get camSettingsSignal => 'Wi-Fi signal';

  @override
  String get camSignalGood => 'Good';

  @override
  String get camSignalFair => 'Fair';

  @override
  String get camSignalPoor => 'Weak: move the camera or router closer';

  @override
  String get camSettingsPower => 'Power';

  @override
  String camPowerMains(int percent) {
    return 'Mains · backup cell $percent%';
  }

  @override
  String camPowerBattery(int percent) {
    return 'On backup cell · $percent%';
  }

  @override
  String get camSettingsFirmware => 'Software version';

  @override
  String get camSettingsRemove => 'Remove camera';

  @override
  String camRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get camRemoveBody =>
      'The camera stops recording and alerting. Its past events stay until they are cleaned up. You can add it again by scanning its code.';

  @override
  String camRemoved(String name) {
    return '$name removed';
  }

  @override
  String get camRename => 'Save';

  @override
  String get hubSettingsTitle => 'Hub';

  @override
  String get hubSettingsName => 'Home name';

  @override
  String get hubSettingsStatus => 'Hub status';

  @override
  String get hubSettingsOffline => 'Tell me if the hub goes offline';

  @override
  String get hubSettingsOfflineSub => 'After 3 minutes without contact';

  @override
  String get hubSettingsReset =>
      'To give this hub to someone else, press and hold the reset button on the hub for 10 seconds.';

  @override
  String get hubSettingsRelease => 'Remove hub from my account';

  @override
  String hubReleaseTitle(String home) {
    return 'Remove $home?';
  }

  @override
  String get hubReleaseBody =>
      'All recordings on the hub are deleted, and everyone you invited loses access. This cannot be undone.';

  @override
  String get hubReleaseConfirm => 'Remove and delete recordings';

  @override
  String get hubReleased => 'The hub was removed from your account.';

  @override
  String get hubSettingsNameSaved => 'Name saved';

  @override
  String get hubStatusTitle2 => 'Hub status';

  @override
  String get hubStatusInternet => 'Internet';

  @override
  String get hubStatusSim => 'SIM';

  @override
  String hubStatusSimValue(String operator, int bars) {
    return '$operator · signal $bars of 4';
  }

  @override
  String get hubStatusNoSim => 'No SIM';

  @override
  String get hubStatusData => 'Mobile data this month';

  @override
  String hubStatusDataValue(String size) {
    return '$size';
  }

  @override
  String get hubStatusPower => 'Power';

  @override
  String get hubStatusBackup => 'Backup battery';

  @override
  String get hubStatusStorage => 'Storage';

  @override
  String get hubStatusFirmware => 'Software version';

  @override
  String get hubStatusCameras => 'Cameras';

  @override
  String get hubStatusConnection => 'Your phone reaches it';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacyRecordingsHead => 'Your recordings stay at home';

  @override
  String get privacyRecordings =>
      'Video, snapshots and clips stay on the memory card in your hub. Our servers pass video between your phone and your hub without being able to see it.';

  @override
  String get privacyKeepHead => 'What we keep';

  @override
  String get privacyKeepAccount =>
      'Your account: name, email, phone number, photo and emergency contact.';

  @override
  String get privacyKeepHomes =>
      'Which homes you belong to and your role in each.';

  @override
  String get privacyKeepPhones => 'Your phones, so we can send alerts to them.';

  @override
  String get privacyNoTracking =>
      'We do not use analytics, advertising or tracking. Crash reports are not collected in this version.';

  @override
  String get privacyDelete => 'Delete my account';

  @override
  String get deleteTitle => 'Delete account';

  @override
  String get deleteWarning =>
      'This deletes your account. For homes you own, all recordings on the hub are deleted and everyone you invited loses access. This cannot be undone.';

  @override
  String get deleteConfirmPassword => 'Enter your password to confirm.';

  @override
  String get deleteButton => 'Delete everything';

  @override
  String get deleteNeedsGoogle =>
      'Sign in again with Google, then delete your account.';

  @override
  String get deleteDone => 'Your account was deleted.';

  @override
  String noticeTitle(String camera, String what) {
    return '$camera · $what';
  }

  @override
  String noticeAt(String time) {
    return 'at $time';
  }

  @override
  String get noticeViewLive => 'View live';

  @override
  String get noticeSnooze => 'Snooze 30 min';

  @override
  String noticeSnoozed(String camera) {
    return '$camera snoozed for 30 minutes';
  }

  @override
  String get noticeHubOffline => 'Your hub is offline';

  @override
  String get noticeHubOfflineBody => 'Check it has power and internet.';

  @override
  String get noticeHubOnline => 'Your hub is back online';

  @override
  String get noticeDismiss => 'Dismiss';

  @override
  String get pushFallbackTitle => 'Sconce';

  @override
  String get pushFallbackBody => 'New activity at home';

  @override
  String get channelAlerts => 'Camera alerts';

  @override
  String get channelAlertsDescription =>
      'Movement and other alerts from your cameras';

  @override
  String get channelHub => 'Hub status';

  @override
  String get channelHubDescription =>
      'When your hub goes offline or comes back';

  @override
  String get privacyCameraOn => 'Camera on';

  @override
  String get privacyCameraOnBody => 'Recording, live view and alerts';

  @override
  String get privacyCameraOffBody =>
      'Off: not recording, streaming or alerting';

  @override
  String get privacyTurnedOff => 'Turned off';

  @override
  String get privacyOffChip => 'Off for privacy';

  @override
  String get privacyLiveOff => 'This camera is turned off for privacy.';

  @override
  String privacyLiveTitle(String camera) {
    return '$camera is turned off';
  }

  @override
  String get privacyLiveBody =>
      'It is not recording, streaming or sending alerts.';

  @override
  String get privacyTurnOn => 'Turn camera on';

  @override
  String get privacyAskAdmin => 'The owner or an admin can turn it back on.';

  @override
  String privacyTurnedOffSaid(String camera) {
    return '$camera is off';
  }

  @override
  String privacyTurnedOnSaid(String camera) {
    return '$camera is on';
  }

  @override
  String get statusPrivate => 'No alerts: the camera is turned off';

  @override
  String get zonesTitle => 'Activity zones';

  @override
  String get zonesTileNone => 'Whole picture';

  @override
  String zonesTileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zones',
      one: '1 zone',
    );
    return '$_temp0';
  }

  @override
  String get zonesNone =>
      'Movement anywhere in the picture can alert. Add a zone to choose where.';

  @override
  String get zonesExplainAlert =>
      'Only movement inside the green areas alerts. Grey areas are always ignored.';

  @override
  String get zonesExplainIgnore =>
      'Movement in the grey areas is ignored. Everywhere else can alert.';

  @override
  String get zonesDragHint =>
      'Drag the white dots to change the shape. Press and hold a dot to remove it.';

  @override
  String get zonesNoPicture =>
      'No picture from the camera right now. You can still draw the zones.';

  @override
  String get zoneAdd => 'Add zone';

  @override
  String zonesMax(int count) {
    return 'At most $count zones';
  }

  @override
  String zoneDefaultName(int n) {
    return 'Zone $n';
  }

  @override
  String get zoneKindAlert => 'Alert here';

  @override
  String get zoneKindIgnore => 'Ignore here';

  @override
  String get zoneAddCorner => 'Add a corner';

  @override
  String get zoneRename => 'Rename zone';

  @override
  String get zoneDelete => 'Delete zone';

  @override
  String zoneCorner(int n) {
    return 'Corner $n';
  }

  @override
  String get zonesDiscardTitle => 'Leave without saving the zones?';

  @override
  String get zonesKeepEditing => 'Keep editing';

  @override
  String get zonesDiscard => 'Leave';

  @override
  String get soundTitle => 'Sound';

  @override
  String get soundTurnOn => 'Listen and talk';

  @override
  String get soundListening =>
      'You can hear the camera. Hold the button to talk through it.';

  @override
  String get soundHoldToTalk => 'Hold to talk';

  @override
  String get soundTalking => 'Talking…';

  @override
  String get soundTalkBusy =>
      'Someone else is talking through this camera. Try again when they stop.';

  @override
  String get soundSomeoneTalking =>
      'Someone in your home is talking through this camera.';

  @override
  String get soundMicDenied =>
      'To talk, allow the microphone for Sconce in your phone\'s settings.';

  @override
  String get soundSiren => 'Siren';

  @override
  String soundSirenTitle(String camera) {
    return 'Sound the siren on $camera?';
  }

  @override
  String get soundSirenBody =>
      'It plays loudly for 30 seconds. You can stop it sooner.';

  @override
  String get soundSirenPlay => 'Sound siren';

  @override
  String get soundSirenPlaying => 'Siren playing';

  @override
  String get soundMessage => 'Message';

  @override
  String get soundMessagePlaying => 'Message playing';

  @override
  String get soundStop => 'Stop';

  @override
  String get soundPlayMessage => 'Play a message';

  @override
  String get soundNoMessages =>
      'No messages yet. Record one in Settings › Hub › Spoken messages.';

  @override
  String soundSeconds(int n) {
    return '$n s';
  }

  @override
  String get messagesTitle => 'Spoken messages';

  @override
  String get messagesTileHint => 'Short recordings a camera can play';

  @override
  String get messagesIntro =>
      'Record a short message, like \"Please leave the parcel at the gate\". Anyone in your home can play it through a camera from live view.';

  @override
  String get messagesNone => 'No messages yet.';

  @override
  String get messagesListen => 'Listen';

  @override
  String get messagesRecordTitle => 'Record a message';

  @override
  String messagesRecordHint(int seconds) {
    return 'Hold the button and speak, up to $seconds seconds. The microphone is on only while you hold it.';
  }

  @override
  String get messagesHoldToRecord => 'Hold to record';

  @override
  String get messagesRecording => 'Recording… let go to finish';

  @override
  String messagesListenTake(int seconds) {
    return 'Listen ($seconds s)';
  }

  @override
  String get messagesName => 'Name';

  @override
  String get messagesNameHint => 'For example: Parcel at the gate';

  @override
  String messagesSaved(String name) {
    return 'Saved \"$name\"';
  }

  @override
  String messagesFull(int count) {
    return 'The hub keeps $count messages. Delete one to record another.';
  }

  @override
  String messagesDeleteTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get messagesDeleteBody => 'It is removed from the hub for everyone.';

  @override
  String get commonDelete => 'Delete';

  @override
  String get activityTitle => 'Activity';

  @override
  String get activityTileHint => 'Who watched, who changed what, new phones';

  @override
  String get activityIntro =>
      'What happened in your home over the last 90 days. Only the owner and admins see this.';

  @override
  String get activityEmpty => 'Nothing yet';

  @override
  String get activityOlder => 'Show older';

  @override
  String get activitySomeone => 'Someone';

  @override
  String get activityRemovedCamera => 'a removed camera';

  @override
  String actLive(String who, String camera) {
    return '$who watched $camera live';
  }

  @override
  String actLiveRemote(String who, String camera) {
    return '$who watched $camera live from outside home';
  }

  @override
  String actTalked(String who, String camera) {
    return '$who talked through $camera';
  }

  @override
  String actSiren(String who, String camera) {
    return '$who sounded the siren on $camera';
  }

  @override
  String actMessagePlayed(String who, String name, String camera) {
    return '$who played \"$name\" on $camera';
  }

  @override
  String actPrivacyOn(String who, String camera) {
    return '$who turned $camera off';
  }

  @override
  String actPrivacyOff(String who, String camera) {
    return '$who turned $camera back on';
  }

  @override
  String actCameraRenamed(String who, String name) {
    return '$who renamed a camera to $name';
  }

  @override
  String actAlertsChanged(String who, String camera) {
    return '$who changed alerts for $camera';
  }

  @override
  String actZonesChanged(String who, String camera) {
    return '$who changed activity zones for $camera';
  }

  @override
  String actModeChanged(String who, String mode) {
    return '$who switched the home to $mode';
  }

  @override
  String actModesChanged(String who, String mode) {
    return '$who changed which cameras alert in $mode';
  }

  @override
  String actHubRenamed(String who, String name) {
    return '$who renamed the home to $name';
  }

  @override
  String actMessageAdded(String who, String name) {
    return '$who recorded \"$name\"';
  }

  @override
  String actMessageRemoved(String who, String name) {
    return '$who deleted \"$name\"';
  }

  @override
  String actMemberJoined(String who) {
    return '$who joined the home';
  }

  @override
  String actMemberRole(String who, String role) {
    return '$who is now $role';
  }

  @override
  String actMemberLeft(String who) {
    return '$who left the home';
  }

  @override
  String actNewPhone(String who) {
    return '$who signed in on a new phone';
  }

  @override
  String actOther(String who) {
    return '$who changed something';
  }

  @override
  String get notifSimData => 'SIM data running out';

  @override
  String get evSimData => 'SIM data running out';

  @override
  String get simTitle => 'Mobile data';

  @override
  String get simIntro =>
      'Your hub uses its SIM only when the home internet is down. This counts what it used this month, so the data pack does not run out by surprise.';

  @override
  String simUsedOf(String used, String limit) {
    return '$used of $limit';
  }

  @override
  String simUsedNoLimit(String used) {
    return '$used used';
  }

  @override
  String simPeriod(String start, String end) {
    return '$start to $end';
  }

  @override
  String get simNoLimitHint =>
      'Set your data pack\'s size below to be warned before it runs out.';

  @override
  String get simDaily => 'Each day';

  @override
  String get simByUse => 'What used it';

  @override
  String get simUseLive => 'Live view and clips';

  @override
  String get simUseAlerts => 'Alerts and pictures';

  @override
  String get simUseControl => 'Staying connected';

  @override
  String get simUseOther => 'Other';

  @override
  String get simSettings => 'Your data pack';

  @override
  String get simLimit => 'Monthly data';

  @override
  String get simNoLimit => 'No limit';

  @override
  String simWarnAt(int percent) {
    return 'Warn me at $percent%';
  }

  @override
  String simResetDay(int day) {
    return 'Renews on day $day of the month';
  }

  @override
  String get simSaved => 'Saved';

  @override
  String get simAdminOnly => 'The owner or an admin can set the data pack.';

  @override
  String get updTitle => 'Software updates';

  @override
  String get updTileAvailable => 'Update available';

  @override
  String get updTileCurrent => 'Up to date';

  @override
  String get updHub => 'Hub';

  @override
  String updVersion(String version) {
    return 'Version $version';
  }

  @override
  String updNew(String current, String next) {
    return '$current, new: $next';
  }

  @override
  String get updAllCurrent => 'Everything is up to date.';

  @override
  String get updNow => 'Update now';

  @override
  String get updConfirmTitle => 'Update now?';

  @override
  String get updConfirmBody =>
      'It takes a few minutes. Cameras update first, then the hub restarts. Keep everything plugged in. Alerts pause while a device restarts.';

  @override
  String get updDoNotUnplug =>
      'Do not unplug the hub or cameras until this says done.';

  @override
  String updUpdating(String name, int n, int total) {
    return 'Updating $name ($n of $total)';
  }

  @override
  String updDownloading(int percent) {
    return 'Downloading… $percent%';
  }

  @override
  String get updInstalling => 'Installing…';

  @override
  String get updRestarting => 'Restarting… this can take a minute';

  @override
  String get updDone => 'Done. Everything is up to date.';

  @override
  String updFailed(String error) {
    return 'The update did not finish: $error. Your devices kept the old version.';
  }

  @override
  String get updAdminOnly => 'The owner or an admin can start updates.';

  @override
  String get smsTitle => 'Text messages';

  @override
  String get smsTileHint => 'When the hub cannot reach the internet';

  @override
  String get smsIntro =>
      'If the hub loses the internet but its SIM still has signal, it texts these numbers instead of sending notifications.';

  @override
  String get smsEnabled => 'Text me when notifications cannot get through';

  @override
  String smsCost(int cap) {
    return 'Texts are charged to the hub\'s SIM plan. To keep that small, the hub sends at most $cap a day and the same kind of alert at most once an hour.';
  }

  @override
  String get smsPrivacy =>
      'Texts are not encrypted, so they say only what happened, which camera and when.';

  @override
  String get smsNumbers => 'Numbers';

  @override
  String smsAddMine(String phone) {
    return 'Add my number ($phone)';
  }

  @override
  String smsAddEmergency(String name, String phone) {
    return 'Add $name ($phone)';
  }

  @override
  String get smsAddOther => 'Add another number';

  @override
  String get smsMax => 'Up to 3 numbers.';

  @override
  String get smsNameLabel => 'Name';

  @override
  String get smsPhoneLabel => 'Mobile number';

  @override
  String get smsBadPhone => 'Enter a 10-digit mobile number.';

  @override
  String get smsTest => 'Send a test text';

  @override
  String smsTestSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count numbers',
      one: '1 number',
    );
    return 'Test sent to $_temp0';
  }

  @override
  String smsSentToday(int sent, int cap) {
    return '$sent of $cap texts sent today';
  }

  @override
  String get smsOwnerOnly => 'Only the owner can change text messages.';

  @override
  String get errSmsLimit =>
      'The hub already sent its 10 texts today. Try again tomorrow.';

  @override
  String get errNoSimSignal => 'The hub\'s SIM has no signal right now.';

  @override
  String get autoTitle => 'Arm when everyone leaves';

  @override
  String get autoTileOn => 'On';

  @override
  String get autoTileOff => 'Off';

  @override
  String get autoIntro =>
      'When every phone taking part has left home, Sconce switches to Away. Each person chooses whether their phone takes part.';

  @override
  String get autoEnabled => 'Switch to Away when everyone has left';

  @override
  String autoAsks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: 'time',
    );
    return 'The first $_temp0, it asks before switching.';
  }

  @override
  String get autoNoMoreAsks => 'It now switches without asking.';

  @override
  String get autoDisarm => 'Switch to Home when someone arrives';

  @override
  String get autoDisarmHint =>
      'Only after Sconce itself switched to Away. A mode you chose stays.';

  @override
  String autoPhones(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phones take part',
      one: '1 phone takes part',
      zero: 'No phones take part yet',
    );
    return '$_temp0';
  }

  @override
  String get autoThisPhone => 'Use this phone\'s location';

  @override
  String get autoThisPhoneHint =>
      'Turn on while you are at home. Your location stays on this phone; only \"left\" or \"arrived\" is sent.';

  @override
  String get autoWhy =>
      'To notice when you leave, even with the app closed, Sconce needs your location \"all the time\". It never sends your location anywhere.';

  @override
  String get autoAllowAlways =>
      'On the next screen, choose \"Allow all the time\".';

  @override
  String get autoDenied =>
      'Without location \"all the time\", this phone cannot take part. You can change this in your phone\'s settings.';

  @override
  String get autoAdminOnly =>
      'The owner or an admin can turn this on for the home.';

  @override
  String get evEveryoneLeft => 'Everyone has left home';

  @override
  String get evAutoMode => 'Mode changed by location';

  @override
  String get notifEveryoneLeft => 'Everyone has left home';

  @override
  String get notifAutoMode => 'Mode changed by location';

  @override
  String get noticeSwitchAway => 'Switch to Away';

  @override
  String get shortcutAway => 'Switch to Away';

  @override
  String get shortcutHome => 'Switch to Home';

  @override
  String get shortcutLastEvent => 'Last alert';

  @override
  String shortcutModeDone(String mode) {
    return 'Switched to $mode';
  }

  @override
  String get shortcutViewer =>
      'Only the owner or an admin can change the mode.';

  @override
  String get widgetNoAlerts => 'No alerts yet';

  @override
  String widgetLast(String what, String time) {
    return 'Last: $what at $time';
  }

  @override
  String get gridTitle => 'All cameras';

  @override
  String get gridOpen => 'See all cameras';

  @override
  String get gridHintLocal =>
      'Pictures refresh every 2 seconds. Tap a camera for live video.';

  @override
  String get gridHintRemote =>
      'Away from home, pictures refresh every 10 seconds to save data. Tap a camera for live video.';

  @override
  String get labelPerson => 'Person';

  @override
  String get labelVehicle => 'Vehicle';

  @override
  String get labelAnimal => 'Animal';

  @override
  String get notifLabelsTitle => 'What movement alerts you';

  @override
  String get notifLabelsHint =>
      'Your hub can tell what moved. Movement it cannot name still alerts.';

  @override
  String get notifLabelAnimalHint =>
      'Off at first: pets and street dogs cause many alerts.';

  @override
  String get backupTitle => 'Cloud backup';

  @override
  String get backupTileHint => 'Keep important clips if the hub is lost';

  @override
  String get backupIntro =>
      'Clips you mark important are copied to the cloud, so they survive if the hub is stolen or its card fails. They are locked with your home\'s key before they leave the house: nobody else, not even Sconce, can watch them.';

  @override
  String get backupEnabled => 'Back up important clips';

  @override
  String get backupOwnerOnly => 'Only the owner can turn this on or off.';

  @override
  String backupUsage(int clips, String used, String limit) {
    String _temp0 = intl.Intl.pluralLogic(
      clips,
      locale: localeName,
      other: '$clips clips',
      one: '1 clip',
      zero: 'No clips yet',
    );
    return '$_temp0 · $used of $limit';
  }

  @override
  String get backupFull =>
      'Backup space is full. Un-mark some important clips to make room.';

  @override
  String get backupOffNote =>
      'Turning this off deletes every copy in the cloud.';

  @override
  String get backupOffTitle => 'Turn off cloud backup?';

  @override
  String get backupOffAction => 'Turn off and delete copies';

  @override
  String get backupInCloud => 'In the cloud';

  @override
  String get backupSave => 'Save to phone';

  @override
  String get backupSaved => 'Saved to your photos';

  @override
  String get backupNoKey =>
      'This phone does not have the key for that clip yet. Open the app at home once, then try again.';

  @override
  String get evDetailBackup => 'Cloud copy';

  @override
  String get criticalTitle => 'Break through silent mode';

  @override
  String get criticalHint =>
      'Security alerts while your home is in Away or Night sound even when your phone is on silent or Do Not Disturb.';

  @override
  String get errMessageLimit =>
      'The hub keeps 6 messages. Delete one to record another.';

  @override
  String get errUpdateRunning =>
      'An update is already running. Wait until it says done.';

  @override
  String get errStorageFull =>
      'The hub\'s card is full and cannot free space. Unmark some important clips.';

  @override
  String get errCameraLimit =>
      'This hub already has as many cameras as it can take.';

  @override
  String get errNotFound =>
      'That is no longer there. It may have been removed.';

  @override
  String get errConflict =>
      'Something changed meanwhile. Pull down to refresh and try again.';

  @override
  String get errRecentLogin =>
      'For safety, sign in again and then try once more.';

  @override
  String get errEmailNotVerified =>
      'Confirm your email first: open the link we sent you.';

  @override
  String get errUnsupported =>
      'Your hub cannot do this yet. A software update may add it.';

  @override
  String get errCancelled => 'Sign-in was cancelled.';
}
