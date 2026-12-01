// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Features _$FeaturesFromJson(Map<String, dynamic> json) => _Features(
  person: json['person'] as bool? ?? false,
  ble: json['ble'] as bool? ?? false,
  talk: json['talk'] as bool? ?? false,
  siren: json['siren'] as bool? ?? false,
  zones: json['zones'] as bool? ?? false,
  labels:
      (json['labels'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
);

Map<String, dynamic> _$FeaturesToJson(_Features instance) => <String, dynamic>{
  'person': instance.person,
  'ble': instance.ble,
  'talk': instance.talk,
  'siren': instance.siren,
  'zones': instance.zones,
  'labels': instance.labels,
};

_Limits _$LimitsFromJson(Map<String, dynamic> json) => _Limits(
  maxCameras: (json['maxCameras'] as num?)?.toInt() ?? 3,
  maxLiveSessions: (json['maxLiveSessions'] as num?)?.toInt() ?? 2,
);

Map<String, dynamic> _$LimitsToJson(_Limits instance) => <String, dynamic>{
  'maxCameras': instance.maxCameras,
  'maxLiveSessions': instance.maxLiveSessions,
};

_SimInfo _$SimInfoFromJson(Map<String, dynamic> json) => _SimInfo(
  present: json['present'] as bool? ?? false,
  signal: (json['signal'] as num?)?.toInt(),
  operator: json['operator'] as String?,
  dataUsedThisMonthBytes:
      (json['dataUsedThisMonthBytes'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$SimInfoToJson(_SimInfo instance) => <String, dynamic>{
  'present': instance.present,
  'signal': instance.signal,
  'operator': instance.operator,
  'dataUsedThisMonthBytes': instance.dataUsedThisMonthBytes,
};

_Internet _$InternetFromJson(Map<String, dynamic> json) => _Internet(
  path: json['path'] as String? ?? 'broadband',
  relayConnected: json['relayConnected'] as bool? ?? false,
  sim: json['sim'] == null
      ? const SimInfo()
      : SimInfo.fromJson(json['sim'] as Map<String, dynamic>),
);

Map<String, dynamic> _$InternetToJson(_Internet instance) => <String, dynamic>{
  'path': instance.path,
  'relayConnected': instance.relayConnected,
  'sim': instance.sim.toJson(),
};

_Power _$PowerFromJson(Map<String, dynamic> json) => _Power(
  source: json['source'] as String? ?? 'mains',
  batteryPercent: (json['batteryPercent'] as num?)?.toInt() ?? 100,
  minutesLeft: (json['minutesLeft'] as num?)?.toInt(),
);

Map<String, dynamic> _$PowerToJson(_Power instance) => <String, dynamic>{
  'source': instance.source,
  'batteryPercent': instance.batteryPercent,
  'minutesLeft': instance.minutesLeft,
};

_StorageSummary _$StorageSummaryFromJson(Map<String, dynamic> json) =>
    _StorageSummary(
      totalBytes: (json['totalBytes'] as num?)?.toInt() ?? 0,
      usedBytes: (json['usedBytes'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$StorageSummaryToJson(_StorageSummary instance) =>
    <String, dynamic>{
      'totalBytes': instance.totalBytes,
      'usedBytes': instance.usedBytes,
    };

_Hub _$HubFromJson(Map<String, dynamic> json) => _Hub(
  id: json['id'] as String,
  name: json['name'] as String,
  apiVersion: (json['apiVersion'] as num?)?.toInt() ?? 1,
  firmware: json['firmware'] as String? ?? '',
  timezone: json['timezone'] as String? ?? 'Asia/Kolkata',
  features: json['features'] == null
      ? const Features()
      : Features.fromJson(json['features'] as Map<String, dynamic>),
  limits: json['limits'] == null
      ? const Limits()
      : Limits.fromJson(json['limits'] as Map<String, dynamic>),
  mode: json['mode'] as String? ?? 'home',
  internet: json['internet'] == null
      ? const Internet()
      : Internet.fromJson(json['internet'] as Map<String, dynamic>),
  power: json['power'] == null
      ? const Power()
      : Power.fromJson(json['power'] as Map<String, dynamic>),
  storage: json['storage'] == null
      ? const StorageSummary()
      : StorageSummary.fromJson(json['storage'] as Map<String, dynamic>),
  cameraCount: (json['cameraCount'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$HubToJson(_Hub instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'apiVersion': instance.apiVersion,
  'firmware': instance.firmware,
  'timezone': instance.timezone,
  'features': instance.features.toJson(),
  'limits': instance.limits.toJson(),
  'mode': instance.mode,
  'internet': instance.internet.toJson(),
  'power': instance.power.toJson(),
  'storage': instance.storage.toJson(),
  'cameraCount': instance.cameraCount,
};

_Battery _$BatteryFromJson(Map<String, dynamic> json) => _Battery(
  onBattery: json['onBattery'] as bool? ?? false,
  percent: (json['percent'] as num?)?.toInt() ?? 100,
);

Map<String, dynamic> _$BatteryToJson(_Battery instance) => <String, dynamic>{
  'onBattery': instance.onBattery,
  'percent': instance.percent,
};

_WifiLink _$WifiLinkFromJson(Map<String, dynamic> json) => _WifiLink(
  rssi: (json['rssi'] as num?)?.toInt() ?? 0,
  quality: json['quality'] as String? ?? 'good',
);

Map<String, dynamic> _$WifiLinkToJson(_WifiLink instance) => <String, dynamic>{
  'rssi': instance.rssi,
  'quality': instance.quality,
};

_Camera _$CameraFromJson(Map<String, dynamic> json) => _Camera(
  id: json['id'] as String,
  name: json['name'] as String,
  place: json['place'] as String? ?? 'custom',
  placeLabel: json['placeLabel'] as String?,
  setupState: json['setupState'] as String? ?? 'online',
  setupError: json['setupError'] as String?,
  online: json['online'] as bool? ?? false,
  lastSeenAt: json['lastSeenAt'] == null
      ? null
      : DateTime.parse(json['lastSeenAt'] as String),
  armed: json['armed'] as bool? ?? false,
  nightVision: json['nightVision'] as bool? ?? false,
  privacy: json['privacy'] as bool? ?? false,
  sound: json['sound'] == null
      ? null
      : CameraSound.fromJson(json['sound'] as Map<String, dynamic>),
  talking: json['talking'] as bool? ?? false,
  battery: json['battery'] == null
      ? const Battery()
      : Battery.fromJson(json['battery'] as Map<String, dynamic>),
  wifi: json['wifi'] == null
      ? const WifiLink()
      : WifiLink.fromJson(json['wifi'] as Map<String, dynamic>),
  firmware: json['firmware'] as String? ?? '',
  lastSnapshotAt: json['lastSnapshotAt'] == null
      ? null
      : DateTime.parse(json['lastSnapshotAt'] as String),
);

Map<String, dynamic> _$CameraToJson(_Camera instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'place': instance.place,
  'placeLabel': instance.placeLabel,
  'setupState': instance.setupState,
  'setupError': instance.setupError,
  'online': instance.online,
  'lastSeenAt': instance.lastSeenAt?.toIso8601String(),
  'armed': instance.armed,
  'nightVision': instance.nightVision,
  'privacy': instance.privacy,
  'sound': instance.sound?.toJson(),
  'talking': instance.talking,
  'battery': instance.battery.toJson(),
  'wifi': instance.wifi.toJson(),
  'firmware': instance.firmware,
  'lastSnapshotAt': instance.lastSnapshotAt?.toIso8601String(),
};

_CameraSound _$CameraSoundFromJson(Map<String, dynamic> json) => _CameraSound(
  sound: json['sound'] as String,
  messageId: json['messageId'] as String?,
  until: DateTime.parse(json['until'] as String),
  startedBy: json['startedBy'] as String?,
);

Map<String, dynamic> _$CameraSoundToJson(_CameraSound instance) =>
    <String, dynamic>{
      'sound': instance.sound,
      'messageId': instance.messageId,
      'until': instance.until.toIso8601String(),
      'startedBy': instance.startedBy,
    };

_BackupSettings _$BackupSettingsFromJson(Map<String, dynamic> json) =>
    _BackupSettings(
      enabled: json['enabled'] as bool? ?? false,
      full: json['full'] as bool? ?? false,
      clips: (json['clips'] as num?)?.toInt() ?? 0,
      usedBytes: (json['usedBytes'] as num?)?.toInt() ?? 0,
      limitBytes: (json['limitBytes'] as num?)?.toInt() ?? 1073741824,
    );

Map<String, dynamic> _$BackupSettingsToJson(_BackupSettings instance) =>
    <String, dynamic>{
      'enabled': instance.enabled,
      'full': instance.full,
      'clips': instance.clips,
      'usedBytes': instance.usedBytes,
      'limitBytes': instance.limitBytes,
    };

_CloudClip _$CloudClipFromJson(Map<String, dynamic> json) => _CloudClip(
  id: json['id'] as String,
  eventId: json['eventId'] as String,
  keyId: json['keyId'] as String,
  sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
  startedAt: DateTime.parse(json['startedAt'] as String),
);

Map<String, dynamic> _$CloudClipToJson(_CloudClip instance) =>
    <String, dynamic>{
      'id': instance.id,
      'eventId': instance.eventId,
      'keyId': instance.keyId,
      'sizeBytes': instance.sizeBytes,
      'startedAt': instance.startedAt.toIso8601String(),
    };

_AutoArm _$AutoArmFromJson(Map<String, dynamic> json) => _AutoArm(
  enabled: json['enabled'] as bool? ?? false,
  disarmOnArrival: json['disarmOnArrival'] as bool? ?? false,
  confirmationsLeft: (json['confirmationsLeft'] as num?)?.toInt() ?? 3,
  phones: (json['phones'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$AutoArmToJson(_AutoArm instance) => <String, dynamic>{
  'enabled': instance.enabled,
  'disarmOnArrival': instance.disarmOnArrival,
  'confirmationsLeft': instance.confirmationsLeft,
  'phones': instance.phones,
};

_SmsNumber _$SmsNumberFromJson(Map<String, dynamic> json) => _SmsNumber(
  name: json['name'] as String? ?? '',
  phone: json['phone'] as String,
);

Map<String, dynamic> _$SmsNumberToJson(_SmsNumber instance) =>
    <String, dynamic>{'name': instance.name, 'phone': instance.phone};

_SmsSettings _$SmsSettingsFromJson(Map<String, dynamic> json) => _SmsSettings(
  enabled: json['enabled'] as bool? ?? false,
  numbers:
      (json['numbers'] as List<dynamic>?)
          ?.map((e) => SmsNumber.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <SmsNumber>[],
  dailyCap: (json['dailyCap'] as num?)?.toInt() ?? 10,
  sentToday: (json['sentToday'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$SmsSettingsToJson(_SmsSettings instance) =>
    <String, dynamic>{
      'enabled': instance.enabled,
      'numbers': instance.numbers.map((e) => e.toJson()).toList(),
      'dailyCap': instance.dailyCap,
      'sentToday': instance.sentToday,
    };

_FirmwareVersion _$FirmwareVersionFromJson(Map<String, dynamic> json) =>
    _FirmwareVersion(
      version: json['version'] as String,
      notes: json['notes'] as String? ?? '',
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$FirmwareVersionToJson(_FirmwareVersion instance) =>
    <String, dynamic>{
      'version': instance.version,
      'notes': instance.notes,
      'sizeBytes': instance.sizeBytes,
    };

_UpdateTarget _$UpdateTargetFromJson(Map<String, dynamic> json) =>
    _UpdateTarget(
      target: json['target'] as String,
      name: json['name'] as String? ?? '',
      current: json['current'] as String? ?? '',
      available: json['available'] == null
          ? null
          : FirmwareVersion.fromJson(json['available'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$UpdateTargetToJson(_UpdateTarget instance) =>
    <String, dynamic>{
      'target': instance.target,
      'name': instance.name,
      'current': instance.current,
      'available': instance.available?.toJson(),
    };

_Updates _$UpdatesFromJson(Map<String, dynamic> json) => _Updates(
  state: json['state'] as String? ?? 'idle',
  current: json['current'] as String?,
  percent: (json['percent'] as num?)?.toInt() ?? 0,
  queue:
      (json['queue'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  done: (json['done'] as num?)?.toInt() ?? 0,
  error: json['error'] as String?,
  targets:
      (json['targets'] as List<dynamic>?)
          ?.map((e) => UpdateTarget.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <UpdateTarget>[],
);

Map<String, dynamic> _$UpdatesToJson(_Updates instance) => <String, dynamic>{
  'state': instance.state,
  'current': instance.current,
  'percent': instance.percent,
  'queue': instance.queue,
  'done': instance.done,
  'error': instance.error,
  'targets': instance.targets.map((e) => e.toJson()).toList(),
};

_SimUsage _$SimUsageFromJson(Map<String, dynamic> json) => _SimUsage(
  periodStart: json['periodStart'] as String,
  periodEnd: json['periodEnd'] as String,
  usedBytes: (json['usedBytes'] as num?)?.toInt() ?? 0,
  limitBytes: (json['limitBytes'] as num?)?.toInt(),
  warnPercent: (json['warnPercent'] as num?)?.toInt() ?? 80,
  resetDay: (json['resetDay'] as num?)?.toInt() ?? 1,
  daily:
      (json['daily'] as List<dynamic>?)
          ?.map((e) => DayBytes.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <DayBytes>[],
  byUse:
      (json['byUse'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toInt()),
      ) ??
      const <String, int>{},
);

Map<String, dynamic> _$SimUsageToJson(_SimUsage instance) => <String, dynamic>{
  'periodStart': instance.periodStart,
  'periodEnd': instance.periodEnd,
  'usedBytes': instance.usedBytes,
  'limitBytes': instance.limitBytes,
  'warnPercent': instance.warnPercent,
  'resetDay': instance.resetDay,
  'daily': instance.daily.map((e) => e.toJson()).toList(),
  'byUse': instance.byUse,
};

_DayBytes _$DayBytesFromJson(Map<String, dynamic> json) => _DayBytes(
  date: json['date'] as String,
  bytes: (json['bytes'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$DayBytesToJson(_DayBytes instance) => <String, dynamic>{
  'date': instance.date,
  'bytes': instance.bytes,
};

_ActivityEntry _$ActivityEntryFromJson(Map<String, dynamic> json) =>
    _ActivityEntry(
      id: json['id'] as String,
      at: DateTime.parse(json['at'] as String),
      kind: json['kind'] as String,
      uid: json['uid'] as String,
      cameraId: json['cameraId'] as String?,
      detail:
          (json['detail'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, e as String),
          ) ??
          const <String, String>{},
    );

Map<String, dynamic> _$ActivityEntryToJson(_ActivityEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'at': instance.at.toIso8601String(),
      'kind': instance.kind,
      'uid': instance.uid,
      'cameraId': instance.cameraId,
      'detail': instance.detail,
    };

_SpokenMessage _$SpokenMessageFromJson(Map<String, dynamic> json) =>
    _SpokenMessage(
      id: json['id'] as String,
      name: json['name'] as String,
      durationS: (json['durationS'] as num).toDouble(),
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$SpokenMessageToJson(_SpokenMessage instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'durationS': instance.durationS,
      'sizeBytes': instance.sizeBytes,
      'createdAt': instance.createdAt?.toIso8601String(),
    };

_Window _$WindowFromJson(Map<String, dynamic> json) => _Window(
  days: (json['days'] as List<dynamic>).map((e) => e as String).toList(),
  start: json['start'] as String,
  end: json['end'] as String,
);

Map<String, dynamic> _$WindowToJson(_Window instance) => <String, dynamic>{
  'days': instance.days,
  'start': instance.start,
  'end': instance.end,
};

_Schedule _$ScheduleFromJson(Map<String, dynamic> json) => _Schedule(
  enabled: json['enabled'] as bool? ?? false,
  windows:
      (json['windows'] as List<dynamic>?)
          ?.map((e) => Window.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <Window>[],
);

Map<String, dynamic> _$ScheduleToJson(_Schedule instance) => <String, dynamic>{
  'enabled': instance.enabled,
  'windows': instance.windows.map((e) => e.toJson()).toList(),
};

_Alerts _$AlertsFromJson(Map<String, dynamic> json) => _Alerts(
  enabled: json['enabled'] as bool? ?? true,
  sensitivity: json['sensitivity'] as String? ?? 'medium',
  schedule: json['schedule'] == null
      ? const Schedule()
      : Schedule.fromJson(json['schedule'] as Map<String, dynamic>),
  zones:
      (json['zones'] as List<dynamic>?)
          ?.map((e) => Zone.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <Zone>[],
);

Map<String, dynamic> _$AlertsToJson(_Alerts instance) => <String, dynamic>{
  'enabled': instance.enabled,
  'sensitivity': instance.sensitivity,
  'schedule': instance.schedule.toJson(),
  'zones': instance.zones.map((e) => e.toJson()).toList(),
};

_Zone _$ZoneFromJson(Map<String, dynamic> json) => _Zone(
  id: json['id'] as String,
  name: json['name'] as String? ?? '',
  kind: json['kind'] as String? ?? 'alert',
  points: (json['points'] as List<dynamic>)
      .map(
        (e) => (e as List<dynamic>).map((e) => (e as num).toDouble()).toList(),
      )
      .toList(),
);

Map<String, dynamic> _$ZoneToJson(_Zone instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'kind': instance.kind,
  'points': instance.points,
};

_ModeList _$ModeListFromJson(Map<String, dynamic> json) => _ModeList(
  cameraIds:
      (json['cameraIds'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
);

Map<String, dynamic> _$ModeListToJson(_ModeList instance) => <String, dynamic>{
  'cameraIds': instance.cameraIds,
};

_Modes _$ModesFromJson(Map<String, dynamic> json) => _Modes(
  home: json['home'] == null
      ? const ModeList()
      : ModeList.fromJson(json['home'] as Map<String, dynamic>),
  away: json['away'] == null
      ? const ModeList()
      : ModeList.fromJson(json['away'] as Map<String, dynamic>),
  night: json['night'] == null
      ? const ModeList()
      : ModeList.fromJson(json['night'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ModesToJson(_Modes instance) => <String, dynamic>{
  'home': instance.home.toJson(),
  'away': instance.away.toJson(),
  'night': instance.night.toJson(),
};

_QuietHours _$QuietHoursFromJson(Map<String, dynamic> json) => _QuietHours(
  enabled: json['enabled'] as bool? ?? false,
  start: json['start'] as String? ?? '23:00',
  end: json['end'] as String? ?? '06:00',
);

Map<String, dynamic> _$QuietHoursToJson(_QuietHours instance) =>
    <String, dynamic>{
      'enabled': instance.enabled,
      'start': instance.start,
      'end': instance.end,
    };

_NotificationPrefs _$NotificationPrefsFromJson(Map<String, dynamic> json) =>
    _NotificationPrefs(
      types:
          (json['types'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, e as bool),
          ) ??
          const <String, bool>{},
      quietHours: json['quietHours'] == null
          ? const QuietHours()
          : QuietHours.fromJson(json['quietHours'] as Map<String, dynamic>),
      labels:
          (json['labels'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, e as bool),
          ) ??
          const <String, bool>{},
      critical: json['critical'] as bool? ?? false,
    );

Map<String, dynamic> _$NotificationPrefsToJson(_NotificationPrefs instance) =>
    <String, dynamic>{
      'types': instance.types,
      'quietHours': instance.quietHours.toJson(),
      'labels': instance.labels,
      'critical': instance.critical,
    };

_Snooze _$SnoozeFromJson(Map<String, dynamic> json) => _Snooze(
  cameraId: json['cameraId'] as String,
  snoozedUntil: DateTime.parse(json['snoozedUntil'] as String),
);

Map<String, dynamic> _$SnoozeToJson(_Snooze instance) => <String, dynamic>{
  'cameraId': instance.cameraId,
  'snoozedUntil': instance.snoozedUntil.toIso8601String(),
};

_Clip _$ClipFromJson(Map<String, dynamic> json) => _Clip(
  available: json['available'] as bool? ?? false,
  durationS: (json['durationS'] as num?)?.toInt() ?? 0,
  sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$ClipToJson(_Clip instance) => <String, dynamic>{
  'available': instance.available,
  'durationS': instance.durationS,
  'sizeBytes': instance.sizeBytes,
};

_HubEvent _$HubEventFromJson(Map<String, dynamic> json) => _HubEvent(
  id: json['id'] as String,
  seq: (json['seq'] as num?)?.toInt() ?? 0,
  cameraId: json['cameraId'] as String?,
  cameraRemoved: json['cameraRemoved'] as bool? ?? false,
  type: json['type'] as String,
  labels:
      (json['labels'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  startedAt: DateTime.parse(json['startedAt'] as String),
  endedAt: json['endedAt'] == null
      ? null
      : DateTime.parse(json['endedAt'] as String),
  modeAtEvent: json['modeAtEvent'] as String? ?? 'home',
  alerted: json['alerted'] as bool? ?? false,
  backedUp: json['backedUp'] as bool? ?? false,
  important: json['important'] as bool? ?? false,
  thumbnail: json['thumbnail'] as bool? ?? false,
  clip: json['clip'] == null
      ? const Clip()
      : Clip.fromJson(json['clip'] as Map<String, dynamic>),
);

Map<String, dynamic> _$HubEventToJson(_HubEvent instance) => <String, dynamic>{
  'id': instance.id,
  'seq': instance.seq,
  'cameraId': instance.cameraId,
  'cameraRemoved': instance.cameraRemoved,
  'type': instance.type,
  'labels': instance.labels,
  'startedAt': instance.startedAt.toIso8601String(),
  'endedAt': instance.endedAt?.toIso8601String(),
  'modeAtEvent': instance.modeAtEvent,
  'alerted': instance.alerted,
  'backedUp': instance.backedUp,
  'important': instance.important,
  'thumbnail': instance.thumbnail,
  'clip': instance.clip.toJson(),
};

_Retention _$RetentionFromJson(Map<String, dynamic> json) => _Retention(
  estimatedDays: (json['estimatedDays'] as num?)?.toInt(),
  basis: json['basis'] as String? ?? 'last_7_days',
  oldestClipAt: json['oldestClipAt'] == null
      ? null
      : DateTime.parse(json['oldestClipAt'] as String),
);

Map<String, dynamic> _$RetentionToJson(_Retention instance) =>
    <String, dynamic>{
      'estimatedDays': instance.estimatedDays,
      'basis': instance.basis,
      'oldestClipAt': instance.oldestClipAt?.toIso8601String(),
    };

_StoragePolicy _$StoragePolicyFromJson(Map<String, dynamic> json) =>
    _StoragePolicy(
      cleanupAtPercent: (json['cleanupAtPercent'] as num?)?.toInt() ?? 90,
      cleanupToPercent: (json['cleanupToPercent'] as num?)?.toInt() ?? 85,
    );

Map<String, dynamic> _$StoragePolicyToJson(_StoragePolicy instance) =>
    <String, dynamic>{
      'cleanupAtPercent': instance.cleanupAtPercent,
      'cleanupToPercent': instance.cleanupToPercent,
    };

_Storage _$StorageFromJson(Map<String, dynamic> json) => _Storage(
  totalBytes: (json['totalBytes'] as num?)?.toInt() ?? 0,
  usedBytes: (json['usedBytes'] as num?)?.toInt() ?? 0,
  importantBytes: (json['importantBytes'] as num?)?.toInt() ?? 0,
  importantLimitBytes: (json['importantLimitBytes'] as num?)?.toInt() ?? 0,
  cardHealth: json['cardHealth'] as String? ?? 'good',
  retention: json['retention'] == null
      ? const Retention()
      : Retention.fromJson(json['retention'] as Map<String, dynamic>),
  policy: json['policy'] == null
      ? const StoragePolicy()
      : StoragePolicy.fromJson(json['policy'] as Map<String, dynamic>),
);

Map<String, dynamic> _$StorageToJson(_Storage instance) => <String, dynamic>{
  'totalBytes': instance.totalBytes,
  'usedBytes': instance.usedBytes,
  'importantBytes': instance.importantBytes,
  'importantLimitBytes': instance.importantLimitBytes,
  'cardHealth': instance.cardHealth,
  'retention': instance.retention.toJson(),
  'policy': instance.policy.toJson(),
};

_LiveSession _$LiveSessionFromJson(Map<String, dynamic> json) => _LiveSession(
  sessionId: json['sessionId'] as String,
  cameraId: json['cameraId'] as String,
  transport: json['transport'] as String,
  quality: json['quality'] as String,
  estKbps: (json['estKbps'] as num?)?.toInt() ?? 0,
  heartbeatIntervalS: (json['heartbeatIntervalS'] as num?)?.toInt() ?? 5,
  idleTimeoutS: (json['idleTimeoutS'] as num?)?.toInt() ?? 15,
  sdpAnswer: json['sdpAnswer'] as String?,
  mjpegUrl: json['mjpegUrl'] as String?,
  nightVision: json['nightVision'] as bool? ?? false,
);

Map<String, dynamic> _$LiveSessionToJson(_LiveSession instance) =>
    <String, dynamic>{
      'sessionId': instance.sessionId,
      'cameraId': instance.cameraId,
      'transport': instance.transport,
      'quality': instance.quality,
      'estKbps': instance.estKbps,
      'heartbeatIntervalS': instance.heartbeatIntervalS,
      'idleTimeoutS': instance.idleTimeoutS,
      'sdpAnswer': instance.sdpAnswer,
      'mjpegUrl': instance.mjpegUrl,
      'nightVision': instance.nightVision,
    };

_EmergencyContact _$EmergencyContactFromJson(Map<String, dynamic> json) =>
    _EmergencyContact(
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
    );

Map<String, dynamic> _$EmergencyContactToJson(_EmergencyContact instance) =>
    <String, dynamic>{'name': instance.name, 'phone': instance.phone};

_Profile _$ProfileFromJson(Map<String, dynamic> json) => _Profile(
  uid: json['uid'] as String,
  email: json['email'] as String? ?? '',
  emailVerified: json['emailVerified'] as bool? ?? false,
  displayName: json['displayName'] as String? ?? '',
  phone: json['phone'] as String? ?? '',
  photoUrl: json['photoUrl'] as String?,
  emergencyContact: json['emergencyContact'] == null
      ? null
      : EmergencyContact.fromJson(
          json['emergencyContact'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$ProfileToJson(_Profile instance) => <String, dynamic>{
  'uid': instance.uid,
  'email': instance.email,
  'emailVerified': instance.emailVerified,
  'displayName': instance.displayName,
  'phone': instance.phone,
  'photoUrl': instance.photoUrl,
  'emergencyContact': instance.emergencyContact?.toJson(),
};

_MyHub _$MyHubFromJson(Map<String, dynamic> json) => _MyHub(
  hubId: json['hubId'] as String,
  name: json['name'] as String? ?? '',
  role: json['role'] as String,
  online: json['online'] as bool? ?? false,
  lastSeenAt: json['lastSeenAt'] == null
      ? null
      : DateTime.parse(json['lastSeenAt'] as String),
  certSha256: json['certSha256'] as String? ?? '',
  notifyHubOffline: json['notifyHubOffline'] as bool? ?? true,
);

Map<String, dynamic> _$MyHubToJson(_MyHub instance) => <String, dynamic>{
  'hubId': instance.hubId,
  'name': instance.name,
  'role': instance.role,
  'online': instance.online,
  'lastSeenAt': instance.lastSeenAt?.toIso8601String(),
  'certSha256': instance.certSha256,
  'notifyHubOffline': instance.notifyHubOffline,
};

_Member _$MemberFromJson(Map<String, dynamic> json) => _Member(
  uid: json['uid'] as String,
  displayName: json['displayName'] as String? ?? '',
  email: json['email'] as String? ?? '',
  photoUrl: json['photoUrl'] as String?,
  role: json['role'] as String,
  joinedAt: json['joinedAt'] == null
      ? null
      : DateTime.parse(json['joinedAt'] as String),
);

Map<String, dynamic> _$MemberToJson(_Member instance) => <String, dynamic>{
  'uid': instance.uid,
  'displayName': instance.displayName,
  'email': instance.email,
  'photoUrl': instance.photoUrl,
  'role': instance.role,
  'joinedAt': instance.joinedAt?.toIso8601String(),
};

_InvitedBy _$InvitedByFromJson(Map<String, dynamic> json) =>
    _InvitedBy(displayName: json['displayName'] as String? ?? '');

Map<String, dynamic> _$InvitedByToJson(_InvitedBy instance) =>
    <String, dynamic>{'displayName': instance.displayName};

_Invite _$InviteFromJson(Map<String, dynamic> json) => _Invite(
  id: json['id'] as String,
  hubId: json['hubId'] as String,
  hubName: json['hubName'] as String? ?? '',
  email: json['email'] as String? ?? '',
  role: json['role'] as String,
  status: json['status'] as String? ?? 'pending',
  invitedBy: json['invitedBy'] == null
      ? const InvitedBy()
      : InvitedBy.fromJson(json['invitedBy'] as Map<String, dynamic>),
  expiresAt: json['expiresAt'] == null
      ? null
      : DateTime.parse(json['expiresAt'] as String),
  link: json['link'] as String? ?? '',
);

Map<String, dynamic> _$InviteToJson(_Invite instance) => <String, dynamic>{
  'id': instance.id,
  'hubId': instance.hubId,
  'hubName': instance.hubName,
  'email': instance.email,
  'role': instance.role,
  'status': instance.status,
  'invitedBy': instance.invitedBy.toJson(),
  'expiresAt': instance.expiresAt?.toIso8601String(),
  'link': instance.link,
};

_IceServer _$IceServerFromJson(Map<String, dynamic> json) => _IceServer(
  urls: (json['urls'] as List<dynamic>).map((e) => e as String).toList(),
  username: json['username'] as String?,
  credential: json['credential'] as String?,
);

Map<String, dynamic> _$IceServerToJson(_IceServer instance) =>
    <String, dynamic>{
      'urls': instance.urls,
      'username': instance.username,
      'credential': instance.credential,
    };

_WifiNetwork _$WifiNetworkFromJson(Map<String, dynamic> json) => _WifiNetwork(
  ssid: json['ssid'] as String,
  rssi: (json['rssi'] as num?)?.toInt() ?? 0,
  secure: json['secure'] as bool? ?? true,
  band: json['band'] as String?,
);

Map<String, dynamic> _$WifiNetworkToJson(_WifiNetwork instance) =>
    <String, dynamic>{
      'ssid': instance.ssid,
      'rssi': instance.rssi,
      'secure': instance.secure,
      'band': instance.band,
    };
