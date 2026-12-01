// Quick actions (long-press the app icon) and the Android home-screen widget: switch the mode
// and open the last alert. Both only open the app; the request runs once the app lock is passed,
// because changing the mode is a security action.
import 'dart:async';
import 'dart:io' show Platform;
import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';
import 'package:quick_actions/quick_actions.dart';

import '../../l10n/gen/app_localizations.dart';

/// What was asked for: `mode` (with [mode]), `last-event` or `open`.
class ShortcutRequest {
  const ShortcutRequest(this.action, {this.mode});
  final String action;
  final String? mode;
  @override
  bool operator ==(Object other) => other is ShortcutRequest && other.action == action && other.mode == mode;
  @override
  int get hashCode => Object.hash(action, mode);
  @override
  String toString() => 'ShortcutRequest($action, $mode)';
}

/// `sconce://mode/away`, `sconce://last-event`, `sconce://open`; anything else is ignored.
ShortcutRequest? parseShortcut(Uri? u) {
  if (u == null || u.scheme != 'sconce') return null;
  if (u.host == 'mode') {
    final m = u.pathSegments.firstOrNull;
    return const {'home', 'away', 'night'}.contains(m) ? ShortcutRequest('mode', mode: m) : null;
  }
  if (u.host == 'last-event') return const ShortcutRequest('last-event');
  if (u.host == 'open') return const ShortcutRequest('open');
  return null;
}

/// Platform side: registers the quick actions and listens to widget taps.
class AppShortcuts {
  final _requests = StreamController<ShortcutRequest>.broadcast();
  Stream<ShortcutRequest> get requests => _requests.stream;

  /// Hands a request to the app (the platform callbacks use it; so do tests).
  void add(ShortcutRequest r) => _requests.add(r);

  /// The request that started the app, if any.
  ShortcutRequest? launchedWith;

  Future<void> init() async {
    final l = _localizations();
    try {
      const qa = QuickActions();
      await qa.initialize((type) {
        final r = parseShortcut(Uri.tryParse('sconce://$type'));
        if (r != null) _requests.add(r);
      });
      await qa.setShortcutItems([
        ShortcutItem(type: 'mode/away', localizedTitle: l.shortcutAway),
        ShortcutItem(type: 'mode/home', localizedTitle: l.shortcutHome),
        ShortcutItem(type: 'last-event', localizedTitle: l.shortcutLastEvent),
      ]);
    } catch (_) {}
    if (Platform.isAndroid) {
      try {
        launchedWith = parseShortcut(await HomeWidget.initiallyLaunchedFromHomeWidget());
        HomeWidget.widgetClicked.listen((u) {
          final r = parseShortcut(u);
          if (r != null) _requests.add(r);
        });
      } catch (_) {}
    }
  }

  AppLocalizations _localizations() {
    final code = Platform.localeName.split(RegExp('[_-]')).first;
    return lookupAppLocalizations(AppLocalizations.supportedLocales.firstWhere((x) => x.languageCode == code, orElse: () => const Locale('en')));
  }
}

/// Set in main.dart; null in tests.
final appShortcutsProvider = Provider<AppShortcuts?>((ref) => null);

/// Puts the home's name, mode and last alert on the Android widget. Never fails the caller.
Future<void> syncHomeWidget({required String home, required String mode, required String modeLabel, DateTime? lastAt, String? lastText, required AppLocalizations l}) async {
  if (!Platform.isAndroid) return;
  try {
    await HomeWidget.saveWidgetData<String>('home', home);
    await HomeWidget.saveWidgetData<String>('mode', mode);
    await HomeWidget.saveWidgetData<String>('modeLabel', modeLabel);
    await HomeWidget.saveWidgetData<String>(
      'last',
      lastAt == null ? l.widgetNoAlerts : l.widgetLast(lastText ?? '', DateFormat.jm(l.localeName).format(lastAt.toLocal())),
    );
    await HomeWidget.updateWidget(androidName: 'SconceWidgetProvider');
  } catch (_) {}
}
