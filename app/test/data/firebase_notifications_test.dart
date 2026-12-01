// The Firebase pieces that run without a phone: error words, notification text and targets,
// and home keys kept ahead of time (and forgotten on sign-out).
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:sconce/data/auth/auth_service.dart';
import 'package:sconce/data/auth/firebase_auth_service.dart';
import 'package:sconce/data/storage/secure_store.dart';
import 'package:sconce/features/notifications/push.dart';
import 'package:sconce/features/notifications/system_notice.dart';
import 'package:sconce/l10n/gen/app_localizations.dart';

void main() {
  final l = lookupAppLocalizations(const Locale('en'));

  test('Firebase errors become the words the screens know', () {
    expect(authErrorCode('invalid-credential'), AuthError.wrongPassword);
    expect(authErrorCode('wrong-password'), AuthError.wrongPassword);
    expect(authErrorCode('email-already-in-use'), AuthError.emailInUse);
    expect(authErrorCode('weak-password'), AuthError.weakPassword);
    expect(authErrorCode('network-request-failed'), AuthError.network);
    expect(authErrorCode('too-many-requests'), AuthError.tooManyRequests);
    expect(authErrorCode('operation-not-allowed'), AuthError.notAvailable);
    expect(authErrorCode('something-new'), 'something-new');
  });

  group('notification text', () {
    final event = EventNotice(
      hubId: 'HUB-1',
      eventId: 'evt_9',
      type: 'motion',
      cameraId: 'CAM-1',
      cameraName: 'Front door',
      startedAt: DateTime(2026, 12, 1, 21, 4),
      thumbnail: Uint8List.fromList([1, 2, 3]),
    );

    test('an event names the camera and what happened, with its picture and buttons', () {
      final c = systemNoticeContent(event, l);
      expect(c.title, 'Front door · Movement');
      expect(c.body.replaceAll('\u202f', ' '), 'at 9:04 PM'); // intl puts a narrow space before PM
      expect(c.channel, NoticeChannel.alerts);
      expect(c.image, [1, 2, 3]);
      expect(c.actions, isTrue);
      final t = NotificationTarget.parse(c.payload)!;
      expect(t.destination, '/event/HUB-1/evt_9');
      expect(NotificationTarget.parse(c.payload, action: 'live')!.destination, '/live/HUB-1/CAM-1');
      expect(c.id, systemNoticeContent(event, l).id, reason: 'a repeat replaces, not stacks');
    });

    test('unreadable pushes say only that something happened', () {
      final c = systemNoticeContent(null, l, data: {'hubId': 'HUB-1', 'eventId': 'evt_9', 'enc': 'xx'});
      expect(c.title, 'Sconce');
      expect(c.body, 'New activity at home');
      expect(c.image, isNull);
      expect(c.actions, isFalse);
      expect(NotificationTarget.parse(c.payload)!.destination, '/event/HUB-1/evt_9');
      expect(NotificationTarget.parse(systemNoticeContent(null, l).payload)!.destination, '/events');
    });

    test('hub offline and back', () {
      final off = systemNoticeContent(const HubOnlineNotice('HUB-1', online: false), l);
      expect(off.title, 'Your hub is offline');
      expect(off.channel, NoticeChannel.hub);
      expect(systemNoticeContent(const HubOnlineNotice('HUB-1', online: true), l).body, isEmpty);
    });

    test('everyone has left: asks to switch to Away, opens home', () {
      final c = systemNoticeContent(
        EventNotice(hubId: 'HUB-1', eventId: 'evt_2', type: 'everyone_left', cameraId: null, cameraName: null, startedAt: DateTime(2026, 12, 1, 9)),
        l,
      );
      expect(c.title, 'Everyone has left home');
      expect(c.awayAction, isTrue);
      expect(c.actions, isFalse);
      final t = NotificationTarget.parse(c.payload, action: 'away')!;
      expect((t.destination, t.askAway, t.hubId), ('/home', true, 'HUB-1'));
    });

    test('what the hub recognised names the alert', () {
      final c = systemNoticeContent(
        EventNotice(hubId: 'H', eventId: 'e', type: 'motion', labels: const ['vehicle'], cameraId: 'C', cameraName: 'Gate', startedAt: DateTime(2026, 12, 1, 9)),
        l,
      );
      expect(c.title, 'Gate · Vehicle');
    });

    test('a payload that is not ours opens nothing', () {
      expect(NotificationTarget.parse('not json'), isNull);
      expect(NotificationTarget.parse(jsonEncode({'route': 'https://evil.example'})), isNull);
      expect(NotificationTarget.parse(null), isNull);
    });
  });

  test('home keys are saved ahead of time and forgotten on sign-out', () async {
    final store = MemorySecureStore();
    var fetches = 0;
    final keys = HomeKeys(store, (hubId) async {
      fetches++;
      return (keyId: 'k2', key: [2], all: {'k2': [2], 'k1': [1]});
    });
    await keys.refresh('HUB-1');
    expect(await keys.key('HUB-1', 'k1'), [1]);
    expect(await keys.key('HUB-1', 'k2'), [2]);
    expect(fetches, 1, reason: 'both read from this phone');

    // The background isolate: saved keys only, no hub.
    final offline = HomeKeys(store, (_) async => throw StateError('no hub'));
    expect(await offline.key('HUB-1', 'k2'), [2]);

    await keys.clear();
    expect(store.data.keys.where((k) => k.startsWith('homekey')), isEmpty);
    await expectLater(offline.key('HUB-1', 'k2'), throwsStateError);
  });
}
