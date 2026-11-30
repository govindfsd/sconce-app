/// The hub's time zone. Schedules and quiet hours are in hub time, not phone time.
///
/// Only fixed-offset zones are supported, which covers India (no daylight saving). An unknown
/// zone name falls back to the phone's current offset. If the product ships to a country with
/// daylight saving, swap this for the `timezone` package.
class HubZone {
  const HubZone._(this.name, this.offset);

  final String name;
  final Duration offset;

  static const _known = {
    'Asia/Kolkata': Duration(hours: 5, minutes: 30),
    'Asia/Calcutta': Duration(hours: 5, minutes: 30),
    'UTC': Duration.zero,
    'Etc/UTC': Duration.zero,
  };

  factory HubZone.named(String name) {
    final off = _known[name];
    return HubZone._(name, off ?? DateTime.now().timeZoneOffset);
  }

  static const india = HubZone._('Asia/Kolkata', Duration(hours: 5, minutes: 30));

  HubTime toLocal(DateTime instant) => HubTime._(instant.toUtc().add(offset));
}

/// A wall-clock time in the hub's zone. Wraps a UTC DateTime shifted by the offset, so
/// weekday and hour read as hub-local values.
class HubTime {
  const HubTime._(this._shifted);
  final DateTime _shifted;

  /// 1 = Monday … 7 = Sunday.
  int get weekday => _shifted.weekday;
  int get hour => _shifted.hour;
  int get minute => _shifted.minute;
  int get minuteOfDay => hour * 60 + minute;
}
