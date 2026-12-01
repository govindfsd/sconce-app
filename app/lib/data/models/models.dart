// Wire types from docs/api-contract.md. Field names match the JSON exactly.
// Unknown JSON fields are ignored, so the hub can add fields without breaking the app.
import 'package:freezed_annotation/freezed_annotation.dart';

part 'models.freezed.dart';
part 'models.g.dart';

// ---- hub (7.1) ----

@freezed
abstract class Features with _$Features {
  const factory Features({
    @Default(false) bool person,
    @Default(false) bool ble,
    @Default(false) bool talk,
    @Default(false) bool siren,
    @Default(false) bool zones,

    /// What the hub can recognise in movement: person, vehicle, animal (Phase 3).
    @Default(<String>[]) List<String> labels,
  }) = _Features;
  factory Features.fromJson(Map<String, dynamic> json) => _$FeaturesFromJson(json);
}

@freezed
abstract class Limits with _$Limits {
  const factory Limits({@Default(3) int maxCameras, @Default(2) int maxLiveSessions}) = _Limits;
  factory Limits.fromJson(Map<String, dynamic> json) => _$LimitsFromJson(json);
}

@freezed
abstract class SimInfo with _$SimInfo {
  const factory SimInfo({
    @Default(false) bool present,
    int? signal,
    String? operator,
    @Default(0) int dataUsedThisMonthBytes,
  }) = _SimInfo;
  factory SimInfo.fromJson(Map<String, dynamic> json) => _$SimInfoFromJson(json);
}

@freezed
abstract class Internet with _$Internet {
  const factory Internet({
    /// broadband | sim | none
    @Default('broadband') String path,
    @Default(false) bool relayConnected,
    @Default(SimInfo()) SimInfo sim,
  }) = _Internet;
  factory Internet.fromJson(Map<String, dynamic> json) => _$InternetFromJson(json);
}

@freezed
abstract class Power with _$Power {
  const factory Power({
    /// mains | battery
    @Default('mains') String source,
    @Default(100) int batteryPercent,
    int? minutesLeft,
  }) = _Power;
  factory Power.fromJson(Map<String, dynamic> json) => _$PowerFromJson(json);
}

@freezed
abstract class StorageSummary with _$StorageSummary {
  const factory StorageSummary({@Default(0) int totalBytes, @Default(0) int usedBytes}) = _StorageSummary;
  factory StorageSummary.fromJson(Map<String, dynamic> json) => _$StorageSummaryFromJson(json);
}

@freezed
abstract class Hub with _$Hub {
  const factory Hub({
    required String id,
    required String name,
    @Default(1) int apiVersion,
    @Default('') String firmware,
    @Default('Asia/Kolkata') String timezone,
    @Default(Features()) Features features,
    @Default(Limits()) Limits limits,
    @Default('home') String mode,
    @Default(Internet()) Internet internet,
    @Default(Power()) Power power,
    @Default(StorageSummary()) StorageSummary storage,
    @Default(0) int cameraCount,
  }) = _Hub;
  factory Hub.fromJson(Map<String, dynamic> json) => _$HubFromJson(json);
}

// ---- cameras (7.2) ----

@freezed
abstract class Battery with _$Battery {
  const factory Battery({@Default(false) bool onBattery, @Default(100) int percent}) = _Battery;
  factory Battery.fromJson(Map<String, dynamic> json) => _$BatteryFromJson(json);
}

@freezed
abstract class WifiLink with _$WifiLink {
  const factory WifiLink({@Default(0) int rssi, @Default('good') String quality}) = _WifiLink;
  factory WifiLink.fromJson(Map<String, dynamic> json) => _$WifiLinkFromJson(json);
}

@freezed
abstract class Camera with _$Camera {
  const factory Camera({
    required String id,
    required String name,
    @Default('custom') String place,
    String? placeLabel,
    @Default('online') String setupState,
    String? setupError,
    @Default(false) bool online,
    DateTime? lastSeenAt,
    @Default(false) bool armed,
    @Default(false) bool nightVision,

    /// Turned off from the app: no video, snapshots, recording or alerts (contract 7.2).
    @Default(false) bool privacy,

    /// What the camera's speaker is playing (siren or message), and whether someone talks (7.6a).
    CameraSound? sound,
    @Default(false) bool talking,
    @Default(Battery()) Battery battery,
    @JsonKey(name: 'wifi') @Default(WifiLink()) WifiLink wifi,
    @Default('') String firmware,
    DateTime? lastSnapshotAt,
  }) = _Camera;
  factory Camera.fromJson(Map<String, dynamic> json) => _$CameraFromJson(json);
}

@freezed
abstract class CameraSound with _$CameraSound {
  const factory CameraSound({required String sound, String? messageId, required DateTime until, String? startedBy}) = _CameraSound;
  factory CameraSound.fromJson(Map<String, dynamic> json) => _$CameraSoundFromJson(json);
}

/// Cloud backup of important clips (contract 5.6, 7.13).
@freezed
abstract class BackupSettings with _$BackupSettings {
  const factory BackupSettings({@Default(false) bool enabled, @Default(false) bool full, @Default(0) int clips, @Default(0) int usedBytes, @Default(1073741824) int limitBytes}) =
      _BackupSettings;
  factory BackupSettings.fromJson(Map<String, dynamic> json) => _$BackupSettingsFromJson(json);
}

@freezed
abstract class CloudClip with _$CloudClip {
  const factory CloudClip({required String id, required String eventId, required String keyId, @Default(0) int sizeBytes, required DateTime startedAt}) = _CloudClip;
  factory CloudClip.fromJson(Map<String, dynamic> json) => _$CloudClipFromJson(json);
}

/// Arming by location (contract 7.12).
@freezed
abstract class AutoArm with _$AutoArm {
  const factory AutoArm({@Default(false) bool enabled, @Default(false) bool disarmOnArrival, @Default(3) int confirmationsLeft, @Default(0) int phones}) = _AutoArm;
  factory AutoArm.fromJson(Map<String, dynamic> json) => _$AutoArmFromJson(json);
}

/// SMS fallback (contract 7.11).
@freezed
abstract class SmsNumber with _$SmsNumber {
  const factory SmsNumber({@Default('') String name, required String phone}) = _SmsNumber;
  factory SmsNumber.fromJson(Map<String, dynamic> json) => _$SmsNumberFromJson(json);
}

@freezed
abstract class SmsSettings with _$SmsSettings {
  const factory SmsSettings({
    @Default(false) bool enabled,
    @Default(<SmsNumber>[]) List<SmsNumber> numbers,
    @Default(10) int dailyCap,
    @Default(0) int sentToday,
  }) = _SmsSettings;
  factory SmsSettings.fromJson(Map<String, dynamic> json) => _$SmsSettingsFromJson(json);
}

/// Firmware updates (contract 7.10).
@freezed
abstract class FirmwareVersion with _$FirmwareVersion {
  const factory FirmwareVersion({required String version, @Default('') String notes, @Default(0) int sizeBytes}) = _FirmwareVersion;
  factory FirmwareVersion.fromJson(Map<String, dynamic> json) => _$FirmwareVersionFromJson(json);
}

@freezed
abstract class UpdateTarget with _$UpdateTarget {
  const factory UpdateTarget({required String target, @Default('') String name, @Default('') String current, FirmwareVersion? available}) = _UpdateTarget;
  factory UpdateTarget.fromJson(Map<String, dynamic> json) => _$UpdateTargetFromJson(json);
}

@freezed
abstract class Updates with _$Updates {
  const Updates._();
  const factory Updates({
    @Default('idle') String state,
    String? current,
    @Default(0) int percent,
    @Default(<String>[]) List<String> queue,
    @Default(0) int done,
    String? error,
    @Default(<UpdateTarget>[]) List<UpdateTarget> targets,
  }) = _Updates;
  factory Updates.fromJson(Map<String, dynamic> json) => _$UpdatesFromJson(json);

  bool get running => state == 'downloading' || state == 'installing' || state == 'restarting';
  bool get anyAvailable => targets.any((t) => t.available != null);
}

/// SIM data use this billing month (contract 7.9).
@freezed
abstract class SimUsage with _$SimUsage {
  const factory SimUsage({
    required String periodStart,
    required String periodEnd,
    @Default(0) int usedBytes,
    int? limitBytes,
    @Default(80) int warnPercent,
    @Default(1) int resetDay,
    @Default(<DayBytes>[]) List<DayBytes> daily,
    @Default(<String, int>{}) Map<String, int> byUse,
  }) = _SimUsage;
  factory SimUsage.fromJson(Map<String, dynamic> json) => _$SimUsageFromJson(json);
}

@freezed
abstract class DayBytes with _$DayBytes {
  const factory DayBytes({required String date, @Default(0) int bytes}) = _DayBytes;
  factory DayBytes.fromJson(Map<String, dynamic> json) => _$DayBytesFromJson(json);
}

/// One line of the hub's activity log (contract 7.8).
@freezed
abstract class ActivityEntry with _$ActivityEntry {
  const factory ActivityEntry({
    required String id,
    required DateTime at,
    required String kind,
    required String uid,
    String? cameraId,
    @Default(<String, String>{}) Map<String, String> detail,
  }) = _ActivityEntry;
  factory ActivityEntry.fromJson(Map<String, dynamic> json) => _$ActivityEntryFromJson(json);
}

/// A recorded message kept on the hub, played on a camera's speaker (7.6a).
@freezed
abstract class SpokenMessage with _$SpokenMessage {
  const factory SpokenMessage({required String id, required String name, required double durationS, @Default(0) int sizeBytes, DateTime? createdAt}) =
      _SpokenMessage;
  factory SpokenMessage.fromJson(Map<String, dynamic> json) => _$SpokenMessageFromJson(json);
}

@freezed
abstract class Window with _$Window {
  const factory Window({required List<String> days, required String start, required String end}) = _Window;
  factory Window.fromJson(Map<String, dynamic> json) => _$WindowFromJson(json);
}

@freezed
abstract class Schedule with _$Schedule {
  const factory Schedule({@Default(false) bool enabled, @Default(<Window>[]) List<Window> windows}) = _Schedule;
  factory Schedule.fromJson(Map<String, dynamic> json) => _$ScheduleFromJson(json);
}

@freezed
abstract class Alerts with _$Alerts {
  const factory Alerts({
    @Default(true) bool enabled,
    @Default('medium') String sensitivity,
    @Default(Schedule()) Schedule schedule,
    @Default(<Zone>[]) List<Zone> zones,
  }) = _Alerts;
  factory Alerts.fromJson(Map<String, dynamic> json) => _$AlertsFromJson(json);
}

/// An activity zone drawn on the camera picture (contract 7.2). Points are fractions of the
/// picture's width and height.
@freezed
abstract class Zone with _$Zone {
  const factory Zone({
    required String id,
    @Default('') String name,
    @Default('alert') String kind, // alert | ignore
    required List<List<double>> points,
  }) = _Zone;
  factory Zone.fromJson(Map<String, dynamic> json) => _$ZoneFromJson(json);
}

// ---- modes and notification settings (7.3) ----

@freezed
abstract class ModeList with _$ModeList {
  const factory ModeList({@Default(<String>[]) List<String> cameraIds}) = _ModeList;
  factory ModeList.fromJson(Map<String, dynamic> json) => _$ModeListFromJson(json);
}

@freezed
abstract class Modes with _$Modes {
  const Modes._();
  const factory Modes({
    @Default(ModeList()) ModeList home,
    @Default(ModeList()) ModeList away,
    @Default(ModeList()) ModeList night,
  }) = _Modes;
  factory Modes.fromJson(Map<String, dynamic> json) => _$ModesFromJson(json);

  ModeList? of(String mode) => switch (mode) { 'home' => home, 'away' => away, 'night' => night, _ => null };
}

@freezed
abstract class QuietHours with _$QuietHours {
  const factory QuietHours({@Default(false) bool enabled, @Default('23:00') String start, @Default('06:00') String end}) =
      _QuietHours;
  factory QuietHours.fromJson(Map<String, dynamic> json) => _$QuietHoursFromJson(json);
}

/// User-switchable notification types, in the order the settings screen shows them.
const notificationTypes = [
  'motion',
  'person',
  'tamper',
  'camera_offline',
  'camera_battery_low',
  'hub_on_battery',
  'hub_internet_lost',
  'storage_low',
  'sim_data_high',
  'everyone_left',
  'auto_mode',
];

@freezed
abstract class NotificationPrefs with _$NotificationPrefs {
  const factory NotificationPrefs({
    @Default(<String, bool>{}) Map<String, bool> types,
    @Default(QuietHours()) QuietHours quietHours,

    /// Which recognised things alert (person, vehicle, animal); missing means yes.
    @Default(<String, bool>{}) Map<String, bool> labels,

    /// Security alerts while Away or Night break through silent mode (iPhone, Phase 3).
    @Default(false) bool critical,
  }) = _NotificationPrefs;
  factory NotificationPrefs.fromJson(Map<String, dynamic> json) => _$NotificationPrefsFromJson(json);
}

@freezed
abstract class Snooze with _$Snooze {
  const factory Snooze({required String cameraId, required DateTime snoozedUntil}) = _Snooze;
  factory Snooze.fromJson(Map<String, dynamic> json) => _$SnoozeFromJson(json);
}

// ---- events (7.4) and storage (7.5) ----

@freezed
abstract class Clip with _$Clip {
  const factory Clip({@Default(false) bool available, @Default(0) int durationS, @Default(0) int sizeBytes}) = _Clip;
  factory Clip.fromJson(Map<String, dynamic> json) => _$ClipFromJson(json);
}

@freezed
abstract class HubEvent with _$HubEvent {
  const factory HubEvent({
    required String id,
    @Default(0) int seq,
    String? cameraId,
    @Default(false) bool cameraRemoved,
    required String type,
    @Default(<String>[]) List<String> labels,
    required DateTime startedAt,
    DateTime? endedAt,
    @Default('home') String modeAtEvent,
    @Default(false) bool alerted,

    /// An encrypted copy is in the cloud (Phase 3, contract 7.13).
    @Default(false) bool backedUp,
    @Default(false) bool important,
    @Default(false) bool thumbnail,
    @Default(Clip()) Clip clip,
  }) = _HubEvent;
  factory HubEvent.fromJson(Map<String, dynamic> json) => _$HubEventFromJson(json);
}

@freezed
abstract class Retention with _$Retention {
  const factory Retention({int? estimatedDays, @Default('last_7_days') String basis, DateTime? oldestClipAt}) =
      _Retention;
  factory Retention.fromJson(Map<String, dynamic> json) => _$RetentionFromJson(json);
}

@freezed
abstract class StoragePolicy with _$StoragePolicy {
  const factory StoragePolicy({@Default(90) int cleanupAtPercent, @Default(85) int cleanupToPercent}) = _StoragePolicy;
  factory StoragePolicy.fromJson(Map<String, dynamic> json) => _$StoragePolicyFromJson(json);
}

@freezed
abstract class Storage with _$Storage {
  const factory Storage({
    @Default(0) int totalBytes,
    @Default(0) int usedBytes,
    @Default(0) int importantBytes,
    @Default(0) int importantLimitBytes,
    @Default('good') String cardHealth,
    @Default(Retention()) Retention retention,
    @Default(StoragePolicy()) StoragePolicy policy,
  }) = _Storage;
  factory Storage.fromJson(Map<String, dynamic> json) => _$StorageFromJson(json);
}

// ---- live view (7.6) ----

@freezed
abstract class LiveSession with _$LiveSession {
  const factory LiveSession({
    required String sessionId,
    required String cameraId,
    required String transport,
    required String quality,
    @Default(0) int estKbps,
    @Default(5) int heartbeatIntervalS,
    @Default(15) int idleTimeoutS,
    String? sdpAnswer,
    String? mjpegUrl,
    @Default(false) bool nightVision,
  }) = _LiveSession;
  factory LiveSession.fromJson(Map<String, dynamic> json) => _$LiveSessionFromJson(json);
}

// ---- relay (5) ----

@freezed
abstract class EmergencyContact with _$EmergencyContact {
  const factory EmergencyContact({@Default('') String name, @Default('') String phone}) = _EmergencyContact;
  factory EmergencyContact.fromJson(Map<String, dynamic> json) => _$EmergencyContactFromJson(json);
}

@freezed
abstract class Profile with _$Profile {
  const factory Profile({
    required String uid,
    @Default('') String email,
    @Default(false) bool emailVerified,
    @Default('') String displayName,
    @Default('') String phone,
    String? photoUrl,
    EmergencyContact? emergencyContact,
  }) = _Profile;
  factory Profile.fromJson(Map<String, dynamic> json) => _$ProfileFromJson(json);
}

@freezed
abstract class MyHub with _$MyHub {
  const factory MyHub({
    required String hubId,
    @Default('') String name,
    required String role,
    @Default(false) bool online,
    DateTime? lastSeenAt,
    @Default('') String certSha256,
    @Default(true) bool notifyHubOffline,
  }) = _MyHub;
  factory MyHub.fromJson(Map<String, dynamic> json) => _$MyHubFromJson(json);
}

@freezed
abstract class Member with _$Member {
  const factory Member({
    required String uid,
    @Default('') String displayName,
    @Default('') String email,
    String? photoUrl,
    required String role,
    DateTime? joinedAt,
  }) = _Member;
  factory Member.fromJson(Map<String, dynamic> json) => _$MemberFromJson(json);
}

@freezed
abstract class InvitedBy with _$InvitedBy {
  const factory InvitedBy({@Default('') String displayName}) = _InvitedBy;
  factory InvitedBy.fromJson(Map<String, dynamic> json) => _$InvitedByFromJson(json);
}

@freezed
abstract class Invite with _$Invite {
  const factory Invite({
    required String id,
    required String hubId,
    @Default('') String hubName,
    @Default('') String email,
    required String role,
    @Default('pending') String status,
    @Default(InvitedBy()) InvitedBy invitedBy,
    DateTime? expiresAt,
    @Default('') String link,
  }) = _Invite;
  factory Invite.fromJson(Map<String, dynamic> json) => _$InviteFromJson(json);
}

@freezed
abstract class IceServer with _$IceServer {
  const factory IceServer({required List<String> urls, String? username, String? credential}) = _IceServer;
  factory IceServer.fromJson(Map<String, dynamic> json) => _$IceServerFromJson(json);
}

// ---- setup (4.3) ----

@freezed
abstract class WifiNetwork with _$WifiNetwork {
  const factory WifiNetwork({required String ssid, @Default(0) int rssi, @Default(true) bool secure, String? band}) =
      _WifiNetwork;
  factory WifiNetwork.fromJson(Map<String, dynamic> json) => _$WifiNetworkFromJson(json);
}

/// Message on the real-time channel (7.7).
class HubMessage {
  HubMessage({required this.type, this.seq = 0, required this.data});
  final String type;
  final int seq;
  final Map<String, dynamic> data;

  factory HubMessage.fromJson(Map<String, dynamic> json) => HubMessage(
        type: json['type'] as String? ?? '',
        seq: (json['seq'] as num?)?.toInt() ?? 0,
        data: (json['data'] as Map<String, dynamic>?) ?? const {},
      );
}
