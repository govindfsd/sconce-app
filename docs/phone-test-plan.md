# Phone test plan (Phases 1–3, against the mock hub)

Everything here is built and passes its tests on a computer, but these parts have **never run on
a phone**: the native plugins (camera, WebRTC video and audio, Bluetooth, Wi-Fi joining,
microphone recording, geofencing, notifications, the home-screen widget) and the Android build
with all of them together. This list walks through each one once.

**Set-up:** VS Code, **Sconce (emulator + mock)** (or **phone + mock**), mock debug page at
http://localhost:8099/debug on the computer. Write down anything that looks wrong with a
screenshot: the screen, what you did, what you expected.

Legend: **[E]** works on the emulator, **[P]** needs a real phone.

**Already checked automatically:** `app/test/e2e/plan_mock_test.dart` walks sections 1–8 through
the real screens against the real mock (with the phone-only plugins replaced): labels, privacy,
siren, spoken messages, zones, activity, SIM data, updates, cloud backup, arming by location,
quick actions and text messages. It runs with `flutter test`. What it cannot check is listed
with **[P]**: the camera, microphone, speaker, real location, notifications and the widget.

## 1. Account and app lock
- [ ] [E] Create an account; the app offers app lock; set a PIN.
- [ ] [E] Close and reopen the app: it asks for the PIN. Wrong PIN 5 times: wait 30 s.
- [ ] [P] Fingerprint or face unlock works.

## 2. Add the hub and a camera
- [ ] [E] Add hub › Type the code instead (codes from the debug page) › Kumar Home › any password
  (`wrongpass` shows the wrong-password screen) › name the home.
- [ ] [P] Scan the hub's QR code from the debug page with the phone camera.
- [ ] [E] Add a camera with its code; the "Check the view" screen shows moving pictures.
- [ ] [E] Allow notifications when asked (after the first camera, not before).

## 3. Home, live view, events
- [ ] [E] Home shows the camera, Online, Alerts on; switch Home / Away / Night.
- [ ] [E] Tap the camera: video within about 3 s; quality sheet; snapshot saves to Photos.
- [ ] [E] Record 15 s: a clip appears in Events.
- [ ] [E] Debug page › Motion: the banner "Front door · Movement" appears; tap it: the event and
  its clip play.
- [ ] [E] Debug page › Vehicle and Animal: the banner says Vehicle; Animal does not alert
  (animals start off).
- [ ] [E] Events: filter by camera, day, Vehicle.

## 4. Sound (Phase 2)
- [ ] [E/P] Live view › Listen and talk: video restarts (now WebRTC) and keeps playing.
- [ ] [P] Hold to talk: the phone asks for the microphone once, with the reason first.
- [ ] [E] Siren asks first; "Siren playing · Stop" shows; Stop works.
- [ ] [P] Settings › Hub › Spoken messages: hold to record, Listen, name, Save; then Live view ›
  Message plays it (the mock only records that it played).

## 5. Privacy, zones, alerts
- [ ] [E] Camera settings › Camera on: off. Home tile goes dark "Off for privacy"; its live screen
  says it is off and offers Turn camera on.
- [ ] [E] Camera alerts › Activity zones: add a zone, drag a corner, add a corner, make one
  "Ignore here", Save; leaving without saving asks first.
- [ ] [E] Notifications: types, What movement alerts you, Quiet hours.

## 6. Hub settings (Phase 2 and 3)
- [ ] [E] Activity: entries for what you just did, in plain sentences.
- [ ] [E] Hub status › Mobile data; debug page › **+500 MB SIM data** a few times with a 1 GB pack
  set: the "SIM data running out" alert arrives at 80 % and at the limit.
- [ ] [E] Software updates › Update now: "Do not unplug" and progress, then Done.
- [ ] [E] Text messages: add a number, turn on, Send a test text; then debug page › No internet ›
  Motion: the debug page lists the texts the hub "sent".
- [ ] [E] Cloud backup: turn on; mark a clip important in Events; it shows in the cloud list
  within seconds; Save to phone puts the video in Photos; un-mark it: it leaves the list.
- [ ] [E] Home › See all cameras (needs 2 cameras): pictures refresh.

## 7. Arm by location (Phase 2) [P]
- [ ] Settings › Hub › Arm when everyone leaves: turn on; Use this phone's location: the app says
  why, then the phone asks for location; choose "Allow all the time".
- [ ] Walk or drive more than 150 m away: within a few minutes "Everyone has left home" arrives
  with **Switch to Away**; tap it. Repeat on two more days; the fourth time it switches by itself.
- [ ] Close the app completely before leaving: it must still work.

## 8. Quick actions and widget (Phase 2) [P]
- [ ] Long-press the app icon: Switch to Away, Switch to Home, Last alert. With app lock on, the
  PIN comes first, then the change.
- [ ] Android: add the Sconce widget to the home screen; it shows the mode and last alert; its
  buttons open the app and change the mode after unlock.

## 9. Firebase (when the project exists) [P]
- [ ] Sign up with email (verification email arrives), sign in with Google.
- [ ] With the app closed, debug page › Motion: a system notification with the picture, View live
  and Snooze; tap opens the event.

## 10. Run the automated journey on the device
```bash
flutter test integration_test/e2e_test.dart -d emulator-5554 --dart-define=MOCK_HOST=10.0.2.2
```
