// Hub setup over Bluetooth LE (docs/api-contract.md section 4.2).
//
// NOT YET TESTED AGAINST HARDWARE: the hub image may not have Bluetooth (open item 2), and the
// mock cannot emulate it. The frame codec and encryption below are unit-tested; the GATT part
// follows flutter_blue_plus's documented use. The temporary-Wi-Fi path is the tested fallback.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../crypto/crypto.dart';
import '../errors.dart';
import 'setup_client.dart';

final setupServiceUuid = Guid('5c0e0001-6b1a-4c55-9a3d-1f0c5e7a0001');
final setupRpcUuid = Guid('5c0e0002-6b1a-4c55-9a3d-1f0c5e7a0001');

/// Builds and splits length-prefixed frames: 2-byte big-endian length, then the payload.
class FrameCodec {
  static Uint8List encode(List<int> payload) {
    if (payload.length > 0xffff) throw ArgumentError('frame too large');
    return Uint8List.fromList([payload.length >> 8, payload.length & 0xff, ...payload]);
  }

  /// Splits a frame into chunks that fit one BLE write.
  static List<Uint8List> chunk(Uint8List frame, int size) => [
        for (var i = 0; i < frame.length; i += size) Uint8List.sublistView(frame, i, i + size > frame.length ? frame.length : i + size),
      ];
}

/// Reassembles frames from notification chunks.
class FrameAssembler {
  final _buf = BytesBuilder(copy: false);

  /// Adds a chunk; returns every complete payload now available.
  List<Uint8List> add(List<int> chunk) {
    _buf.add(chunk);
    final out = <Uint8List>[];
    var bytes = _buf.takeBytes();
    while (bytes.length >= 2) {
      final len = (bytes[0] << 8) | bytes[1];
      if (bytes.length < 2 + len) break;
      out.add(Uint8List.sublistView(bytes, 2, 2 + len));
      bytes = Uint8List.sublistView(bytes, 2 + len);
    }
    if (bytes.isNotEmpty) _buf.add(bytes);
    return out;
  }
}

/// Encodes requests and decodes responses, sealed once the session key is known.
class SetupFrames {
  List<int>? _key;
  String? _setupId;

  void secure(List<int> key, String setupId) {
    _key = key;
    _setupId = setupId;
  }

  Future<Uint8List> request(String op, Map<String, dynamic> body) async {
    final json = utf8.encode(jsonEncode({'op': op, 'body': body}));
    final payload = _key == null ? json : await seal(_key!, json, _setupId!);
    return FrameCodec.encode(payload);
  }

  /// Returns the response body, or throws [ApiError] for a non-2xx status.
  Future<Map<String, dynamic>?> response(Uint8List payload) async {
    final json = _key == null ? payload : await openSealed(_key!, payload, _setupId!);
    final m = jsonDecode(utf8.decode(json)) as Map<String, dynamic>;
    final status = (m['status'] as num?)?.toInt() ?? 500;
    if (status >= 300) throw ApiError.fromResponse(status, jsonEncode(m['body']));
    return m['body'] as Map<String, dynamic>?;
  }
}

/// Finds the hub by its advertised name (`Sconce-<last 4 of hub ID>`) and talks to it.
class BleSetupTransport implements SetupTransport {
  BleSetupTransport._(this._device, this._rpc, this._mtu);

  final BluetoothDevice _device;
  final BluetoothCharacteristic _rpc;
  final int _mtu;
  final _frames = SetupFrames();
  final _assembler = FrameAssembler();
  StreamSubscription<List<int>>? _sub;
  Completer<Uint8List>? _pending;

  /// Scans for the hub for up to [timeout]. Returns null if Bluetooth is off, refused,
  /// unsupported, or the hub is not found: the caller then offers the temporary Wi-Fi path.
  static Future<BleSetupTransport?> find(String hubId, {Duration timeout = const Duration(seconds: 15)}) async {
    try {
      if (!await FlutterBluePlus.isSupported) return null;
      final state = await FlutterBluePlus.adapterState.firstWhere((s) => s != BluetoothAdapterState.unknown).timeout(const Duration(seconds: 3));
      if (state != BluetoothAdapterState.on) return null;
      final name = 'Sconce-${hubId.length < 4 ? hubId : hubId.substring(hubId.length - 4)}';
      final found = Completer<BluetoothDevice>();
      final scan = FlutterBluePlus.scanResults.listen((results) {
        for (final r in results) {
          if (r.advertisementData.advName == name && !found.isCompleted) found.complete(r.device);
        }
      });
      await FlutterBluePlus.startScan(withServices: [setupServiceUuid], timeout: timeout);
      final device = await found.future.timeout(timeout);
      await scan.cancel();
      await FlutterBluePlus.stopScan();
      await device.connect(timeout: const Duration(seconds: 10));
      var mtu = 23;
      try {
        mtu = await device.requestMtu(247);
      } catch (_) {}
      final services = await device.discoverServices();
      final rpc = services.firstWhere((s) => s.uuid == setupServiceUuid).characteristics.firstWhere((c) => c.uuid == setupRpcUuid);
      final t = BleSetupTransport._(device, rpc, mtu);
      t._sub = rpc.onValueReceived.listen(t._onChunk);
      await rpc.setNotifyValue(true);
      return t;
    } catch (_) {
      try {
        await FlutterBluePlus.stopScan();
      } catch (_) {}
      return null;
    }
  }

  void _onChunk(List<int> chunk) {
    for (final payload in _assembler.add(chunk)) {
      final p = _pending;
      _pending = null;
      p?.complete(payload);
    }
  }

  @override
  String? get seenCertSha256 => null;

  @override
  void secure(List<int> sessionKey, String setupId) => _frames.secure(sessionKey, setupId);

  @override
  Future<Map<String, dynamic>?> call(String op, Map<String, dynamic> body) async {
    final frame = await _frames.request(op, body);
    final reply = Completer<Uint8List>();
    _pending = reply;
    try {
      for (final c in FrameCodec.chunk(frame, _mtu - 3)) {
        await _rpc.write(c, withoutResponse: false);
      }
      return await _frames.response(await reply.future.timeout(const Duration(seconds: 10)));
    } on ApiError {
      rethrow;
    } catch (_) {
      throw ApiError(ApiError.network);
    }
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    try {
      await _device.disconnect();
    } catch (_) {}
  }
}
