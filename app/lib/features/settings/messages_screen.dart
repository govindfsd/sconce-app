// Spoken messages: short recordings kept on the hub that a camera can play ("Please leave the
// parcel at the gate"). Owner and admins record and delete; everyone can play them from live view.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../app/providers.dart';
import '../../core/util/messages.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../home/home_controller.dart';
import '../onboarding/onboarding_providers.dart';
import '../onboarding/setup_platform.dart';
import 'device_settings_screens.dart' show confirmDialog, say;

const maxMessages = 6;
const maxMessageSeconds = 15;

/// Records one message. The microphone is open only between [start] and [stop].
abstract class MessageRecorder {
  Future<void> start();

  /// The recording (AAC in MP4) and how long it is, or null if nothing was recorded.
  Future<({Uint8List audio, double seconds})?> stop();
  Future<void> dispose();
}

class PlatformMessageRecorder implements MessageRecorder {
  final _rec = AudioRecorder();
  final _clock = Stopwatch();
  String? _path;

  @override
  Future<void> start() async {
    final dir = await getTemporaryDirectory();
    _path = '${dir.path}/sconce-message.m4a';
    _clock
      ..reset()
      ..start();
    await _rec.start(const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 48000, sampleRate: 22050, numChannels: 1), path: _path!);
  }

  @override
  Future<({Uint8List audio, double seconds})?> stop() async {
    _clock.stop();
    final path = await _rec.stop() ?? _path;
    if (path == null) return null;
    final f = File(path);
    if (!f.existsSync()) return null;
    final bytes = await f.readAsBytes();
    await f.delete();
    return (audio: bytes, seconds: _clock.elapsedMilliseconds / 1000);
  }

  @override
  Future<void> dispose() => _rec.dispose();
}

/// Plays a recording on the phone (to check it before saving, or to hear a saved one).
abstract class AudioPreview {
  Future<void> play(Uint8List audio);
  Future<void> stop();
}

class PlatformAudioPreview implements AudioPreview {
  final _player = AudioPlayer();
  @override
  Future<void> play(Uint8List audio) => _player.play(BytesSource(audio, mimeType: 'audio/mp4'));
  @override
  Future<void> stop() => _player.stop();
}

final messageRecorderProvider = Provider<MessageRecorder Function()>((ref) => PlatformMessageRecorder.new);
final audioPreviewProvider = Provider<AudioPreview>((ref) => PlatformAudioPreview());

final spokenMessagesProvider = FutureProvider.autoDispose.family<List<SpokenMessage>, String>((ref, hubId) async {
  final c = await ref.watch(hubClientProvider(hubId).future);
  return c.messages();
});

class MessagesScreen extends ConsumerStatefulWidget {
  const MessagesScreen({super.key, required this.hubId});
  final String hubId;
  @override
  ConsumerState<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends ConsumerState<MessagesScreen> {
  MessageRecorder? _recorder;
  Timer? _limit;
  bool _recording = false, _saving = false;

  /// The finger is on the button (the recording may not have started yet).
  bool _held = false;
  ({Uint8List audio, double seconds})? _take;
  final _name = TextEditingController();

  @override
  void dispose() {
    _limit?.cancel();
    unawaited(_recorder?.dispose());
    _name.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    final l = AppLocalizations.of(context);
    _held = true;
    final gate = ref.read(permissionGateProvider);
    if (await gate.status(AppPermission.microphone) != PermissionResult.granted) {
      // The system's question takes the finger away: ask, then let the person press again.
      _held = false;
      final r = await gate.request(AppPermission.microphone);
      if (r != PermissionResult.granted && mounted) say(context, l.soundMicDenied);
      return;
    }
    if (!mounted || !_held) return;
    _recorder ??= ref.read(messageRecorderProvider)();
    await _recorder!.start();
    if (!mounted) return;
    if (!_held) {
      // Let go while the microphone was opening: close it straight away.
      await _recorder!.stop();
      return;
    }
    setState(() {
      _recording = true;
      _take = null;
    });
    _limit = Timer(const Duration(seconds: maxMessageSeconds), _stopRecording);
  }

  Future<void> _stopRecording() async {
    _held = false;
    _limit?.cancel();
    if (!_recording) return;
    final take = await _recorder?.stop();
    if (!mounted) return;
    setState(() {
      _recording = false;
      // Very short presses are mistakes, not messages.
      _take = take != null && take.seconds >= 1 ? (audio: take.audio, seconds: take.seconds.clamp(1, maxMessageSeconds).toDouble()) : null;
    });
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final take = _take;
    if (take == null || _name.text.trim().isEmpty) return;
    setState(() => _saving = true);
    final app = ref.app; // refresh even if this screen closes meanwhile
    try {
      final c = await ref.read(hubClientProvider(widget.hubId).future);
      await c.addMessage(name: _name.text.trim(), durationS: take.seconds, audio: take.audio);
      app.invalidate(spokenMessagesProvider(widget.hubId));
      if (!mounted) return;
      say(context, l.messagesSaved(_name.text.trim()));
      setState(() {
        _take = null;
        _name.clear();
      });
    } catch (e) {
      if (mounted) say(context, errorMessage(l, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _play(SpokenMessage m) async {
    try {
      final c = await ref.read(hubClientProvider(widget.hubId).future);
      await ref.read(audioPreviewProvider).play(Uint8List.fromList(await c.messageAudio(m.id)));
    } catch (e) {
      if (mounted) say(context, errorMessage(AppLocalizations.of(context), e));
    }
  }

  Future<void> _delete(SpokenMessage m) async {
    final l = AppLocalizations.of(context);
    if (!await confirmDialog(context, l.messagesDeleteTitle(m.name), l.messagesDeleteBody, l.commonDelete)) return;
    final app = ref.app; // refresh even if this screen closes meanwhile
    try {
      await (await ref.read(hubClientProvider(widget.hubId).future)).deleteMessage(m.id);
      app.invalidate(spokenMessagesProvider(widget.hubId));
    } catch (e) {
      if (mounted) say(context, errorMessage(l, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final list = ref.watch(spokenMessagesProvider(widget.hubId));
    final admin = ref.watch(homeProvider(widget.hubId)).value?.canChangeMode ?? false;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l.messagesTitle)),
      body: switch (list) {
        AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(spokenMessagesProvider(widget.hubId))),
        AsyncData(:final value) => ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
            Text(l.messagesIntro, style: t.bodyLarge),
            const SizedBox(height: 12),
            if (value.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(l.messagesNone, style: t.bodyMedium)),
            for (final m in value)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  key: Key('saved-${m.id}'),
                  leading: IconButton(tooltip: l.messagesListen, onPressed: () => _play(m), icon: const Icon(Icons.play_circle_outline)),
                  title: Text(m.name),
                  subtitle: Text(l.soundSeconds(m.durationS.round())),
                  trailing: admin
                      ? IconButton(key: Key('delete-${m.id}'), tooltip: l.commonDelete, onPressed: () => _delete(m), icon: const Icon(Icons.delete_outline))
                      : null,
                ),
              ),
            if (admin) ...[
              const SizedBox(height: 16),
              Text(l.messagesRecordTitle, style: t.titleMedium),
              const SizedBox(height: 8),
              if (value.length >= maxMessages)
                Text(l.messagesFull(maxMessages), style: t.bodyMedium)
              else ...[
                Text(l.messagesRecordHint(maxMessageSeconds), style: t.bodyMedium),
                const SizedBox(height: 12),
                Listener(
                  onPointerDown: (_) => _startRecording(),
                  onPointerUp: (_) => _stopRecording(),
                  onPointerCancel: (_) => _stopRecording(),
                  child: Semantics(
                    button: true,
                    label: l.messagesHoldToRecord,
                    child: Container(
                      key: const Key('record-message'),
                      height: 72,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _recording ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(36),
                      ),
                      child: Text(
                        _recording ? l.messagesRecording : l.messagesHoldToRecord,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: _recording ? Theme.of(context).colorScheme.onError : Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ),
                ),
                if (_take != null) ...[
                  const SizedBox(height: 12),
                  Row(children: [
                    TextButton.icon(
                      key: const Key('listen-take'),
                      onPressed: () => ref.read(audioPreviewProvider).play(_take!.audio),
                      icon: const Icon(Icons.play_arrow),
                      label: Text(l.messagesListenTake(_take!.seconds.round())),
                    ),
                  ]),
                  TextField(
                    key: const Key('message-name'),
                    controller: _name,
                    maxLength: 30,
                    decoration: InputDecoration(labelText: l.messagesName, hintText: l.messagesNameHint),
                    onChanged: (_) => setState(() {}),
                  ),
                  FilledButton(
                    key: const Key('save-message'),
                    onPressed: _saving || _name.text.trim().isEmpty ? null : _save,
                    child: Text(l.commonSave),
                  ),
                ],
              ],
            ],
          ]),
        _ => const LoadingView(),
      },
    );
  }
}
