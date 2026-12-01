import 'dart:async';

/// Cancels [sub], ignoring the error a network stream can report while closing
/// ("Connection closed while receiving data"): the stream is being thrown away anyway.
Future<void> cancelQuietly(StreamSubscription<Object?>? sub) async {
  try {
    await sub?.cancel();
  } catch (_) {}
}
