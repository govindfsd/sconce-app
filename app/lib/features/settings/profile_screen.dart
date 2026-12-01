import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/util/messages.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/models.dart';
import '../../l10n/gen/app_localizations.dart';

final profileProvider = FutureProvider.autoDispose<Profile>((ref) => ref.watch(relayApiProvider).me());

/// Photo bytes for a photo URL (the relay needs sign-in to serve them).
final photoProvider = FutureProvider.autoDispose.family<Uint8List, String>((ref, url) async => Uint8List.fromList(await ref.watch(relayApiProvider).photo(url)));

/// Picks a photo, already small (max 512 px). Tests replace it.
typedef PhotoPicker = Future<List<int>?> Function();
final photoPickerProvider = Provider<PhotoPicker>((ref) => () async {
      final f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 512, maxHeight: 512, imageQuality: 80);
      return f?.readAsBytes();
    });

/// Indian numbers can be typed with spaces; we store a plus sign and digits.
String? normalisePhone(String s) {
  final t = s.replaceAll(RegExp(r'[\s\-()]'), '');
  if (t.isEmpty) return '';
  if (RegExp(r'^\d{10}$').hasMatch(t)) return '+91$t';
  if (RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(t)) return t; // E.164, as the hub checks it
  return null;
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final p = ref.watch(profileProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.profileTitle)),
      body: switch (p) {
        AsyncData(:final value) => _Form(profile: value),
        AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(profileProvider)),
        _ => const LoadingView(),
      },
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.profile});
  final Profile profile;
  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late final _name = TextEditingController(text: widget.profile.displayName);
  late final _phone = TextEditingController(text: widget.profile.phone);
  late final _eName = TextEditingController(text: widget.profile.emergencyContact?.name ?? '');
  late final _ePhone = TextEditingController(text: widget.profile.emergencyContact?.phone ?? '');
  String? _phoneError, _ePhoneError;
  bool _busy = false;
  late String? _photo = widget.profile.photoUrl;

  @override
  void dispose() {
    for (final c in [_name, _phone, _eName, _ePhone]) {
      c.dispose();
    }
    super.dispose();
  }

  void _say(String t) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(t)));

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final phone = normalisePhone(_phone.text), ePhone = normalisePhone(_ePhone.text);
    setState(() {
      _phoneError = phone == null ? l.profileBadPhone : null;
      _ePhoneError = ePhone == null ? l.profileBadPhone : null;
    });
    if (phone == null || ePhone == null || _name.text.trim().isEmpty) return;
    setState(() => _busy = true);
    try {
      await ref.read(relayApiProvider).updateMe(
            displayName: _name.text.trim(),
            phone: phone,
            emergencyContact: EmergencyContact(name: _eName.text.trim(), phone: ePhone),
          );
      ref.invalidate(profileProvider);
      _say(l.profileSaved);
    } catch (e) {
      _say(errorMessage(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickPhoto() async {
    final l = AppLocalizations.of(context);
    final bytes = await ref.read(photoPickerProvider)();
    if (bytes == null) return;
    if (bytes.length > 1 << 20) {
      _say(l.profilePhotoTooBig);
      return;
    }
    try {
      final url = await ref.read(relayApiProvider).uploadPhoto(bytes);
      if (mounted) setState(() => _photo = url);
    } catch (e) {
      _say(errorMessage(l, e));
    }
  }

  Future<void> _removePhoto() async {
    try {
      await ref.read(relayApiProvider).deletePhoto();
      if (mounted) setState(() => _photo = null);
    } catch (e) {
      if (mounted) _say(errorMessage(AppLocalizations.of(context), e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final initial = (_name.text.isNotEmpty ? _name.text : widget.profile.email).characters.first.toUpperCase();
    return ListView(padding: const EdgeInsets.all(16), children: [
      Center(
        child: Builder(builder: (context) {
          final bytes = _photo == null ? null : ref.watch(photoProvider(_photo!)).value;
          return CircleAvatar(
            radius: 44,
            backgroundImage: bytes == null ? null : MemoryImage(bytes),
            child: bytes == null ? Text(initial, style: const TextStyle(fontSize: 32)) : null,
          );
        }),
      ),
      Wrap(alignment: WrapAlignment.center, children: [
        TextButton(key: const Key('change-photo'), onPressed: _pickPhoto, child: Text(l.profileChangePhoto)),
        if (_photo != null) TextButton(onPressed: _removePhoto, child: Text(l.profileRemovePhoto)),
      ]),
      Text(widget.profile.email, textAlign: TextAlign.center, style: t.bodyMedium),
      const SizedBox(height: 16),
      TextField(key: const Key('profile-name'), controller: _name, textCapitalization: TextCapitalization.words, decoration: InputDecoration(labelText: l.profileName)),
      const SizedBox(height: 16),
      TextField(
        key: const Key('profile-phone'),
        controller: _phone,
        keyboardType: TextInputType.phone,
        decoration: InputDecoration(labelText: l.profilePhone, hintText: l.profilePhoneHint, errorText: _phoneError),
      ),
      const SizedBox(height: 24),
      Text(l.profileEmergency, style: t.titleMedium),
      const SizedBox(height: 4),
      Text(l.profileEmergencyHint, style: t.bodyMedium),
      const SizedBox(height: 12),
      TextField(key: const Key('emergency-name'), controller: _eName, textCapitalization: TextCapitalization.words, decoration: InputDecoration(labelText: l.profileEmergencyName)),
      const SizedBox(height: 16),
      TextField(
        key: const Key('emergency-phone'),
        controller: _ePhone,
        keyboardType: TextInputType.phone,
        decoration: InputDecoration(labelText: l.profileEmergencyPhone, hintText: l.profilePhoneHint, errorText: _ePhoneError),
      ),
      const SizedBox(height: 24),
      FilledButton(key: const Key('profile-save'), onPressed: _busy ? null : _save, child: Text(l.commonSave)),
    ]);
  }
}
