// What a system notification says and where it leads, worked out on the phone from the
// decrypted push. Kept free of plugins so it can be tested.
import 'dart:convert';
import 'dart:typed_data';

import 'package:intl/intl.dart';

import '../../l10n/gen/app_localizations.dart';
import '../events/event_text.dart';
import 'push.dart';

enum NoticeChannel { alerts, hub }

class SystemNoticeContent {
  const SystemNoticeContent({
    required this.id,
    required this.title,
    required this.body,
    required this.channel,
    required this.payload,
    this.image,
    this.actions = false,
  });

  /// Same alert, same ID: a repeat replaces it rather than stacking.
  final int id;
  final String title, body;
  final NoticeChannel channel;

  /// JSON for [NotificationTarget.parse].
  final String payload;
  final Uint8List? image;

  /// View live and Snooze buttons (events from a known camera).
  final bool actions;

  /// A "Switch to Away" button (everyone has left, contract 7.12).
  bool get awayAction => payload.contains('"ask":"away"');
}

/// Where tapping a notification (or one of its buttons) goes.
class NotificationTarget {
  const NotificationTarget({required this.route, this.hubId, this.cameraId, this.action, this.askAway = false});
  final String route;
  final String? hubId, cameraId;

  /// Offer "Switch to Away" (everyone has left, contract 7.12).
  final bool askAway;

  /// null (the notification itself), `live` or `snooze`.
  final String? action;

  String toJson() => jsonEncode({'route': route, 'hubId': ?hubId, 'cameraId': ?cameraId, if (askAway) 'ask': 'away'});

  static NotificationTarget? parse(String? payload, {String? action}) {
    if (payload == null || payload.isEmpty) return null;
    try {
      final j = jsonDecode(payload) as Map<String, dynamic>;
      final route = j['route'] as String?;
      if (route == null || !route.startsWith('/')) return null;
      return NotificationTarget(route: route, hubId: j['hubId'] as String?, cameraId: j['cameraId'] as String?, action: action, askAway: j['ask'] == 'away');
    } catch (_) {
      return null;
    }
  }

  /// The screen to open: live view for "View live", otherwise [route].
  String get destination => action == 'live' && hubId != null && cameraId != null ? '/live/$hubId/$cameraId' : route;
}

/// "9:04 PM" in the phone's language (date names for it loaded by the caller), else English.
String _time(DateTime t, String locale) {
  try {
    return DateFormat.jm(locale).format(t.toLocal());
  } catch (_) {
    return DateFormat.jm().format(t.toLocal());
  }
}

/// Text for a push this phone could read, or the plain fallback that reveals nothing.
SystemNoticeContent systemNoticeContent(Notice? n, AppLocalizations l, {Map<String, String> data = const {}}) {
  int idOf(String s) => s.hashCode & 0x7fffffff;
  switch (n) {
    case EventNotice(type: 'everyone_left' || 'auto_mode'):
      return SystemNoticeContent(
        id: idOf('${n.hubId}|${n.eventId}'),
        title: eventTypeText(l, n.type),
        body: l.noticeAt(_time(n.startedAt, l.localeName)),
        channel: NoticeChannel.hub,
        payload: NotificationTarget(route: '/home', hubId: n.hubId, askAway: n.type == 'everyone_left').toJson(),
      );
    case EventNotice():
      return SystemNoticeContent(
        id: idOf('${n.hubId}|${n.eventId}'),
        title: l.noticeTitle(n.cameraName ?? l.evHub, eventWhat(l, n.type, n.labels)),
        body: l.noticeAt(_time(n.startedAt, l.localeName)),
        channel: NoticeChannel.alerts,
        payload: NotificationTarget(route: '/event/${n.hubId}/${n.eventId}', hubId: n.hubId, cameraId: n.cameraId).toJson(),
        image: n.thumbnail,
        actions: n.cameraId != null,
      );
    case HubOnlineNotice(:final online):
      return SystemNoticeContent(
        id: idOf('${n.hubId}|hub'),
        title: online ? l.noticeHubOnline : l.noticeHubOffline,
        body: online ? '' : l.noticeHubOfflineBody,
        channel: NoticeChannel.hub,
        payload: NotificationTarget(route: '/home', hubId: n.hubId).toJson(),
      );
    case null:
      // Could not decrypt (no key on this phone yet, or tampered with): say only that something
      // happened. Tapping opens the event when the push named one.
      final hubId = data['hubId'], eventId = data['eventId'];
      final route = hubId != null && eventId != null ? '/event/$hubId/$eventId' : '/events';
      return SystemNoticeContent(
        id: idOf('${hubId ?? ''}|${eventId ?? 'unknown'}'),
        title: l.pushFallbackTitle,
        body: l.pushFallbackBody,
        channel: NoticeChannel.alerts,
        payload: NotificationTarget(route: route, hubId: hubId).toJson(),
      );
  }
}
