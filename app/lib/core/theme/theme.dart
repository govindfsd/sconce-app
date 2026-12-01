import 'package:material_ui/material_ui.dart';

/// Calm and plain, closer to a banking app than a gadget app.
///
/// PLACEHOLDER COLOURS: brand colours are not chosen yet (the brief says to ask first).
/// Change [_seed] and the two accent colours here; nothing else in the app hard-codes colour.
const _seed = Color(0xFF2F5D7C); // muted blue
const _armed = Color(0xFF2E7D4F); // calm green: alerts on
const _warning = Color(0xFFB35C00); // amber: needs attention

/// Colours with meaning that Material's scheme does not name.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({required this.armed, required this.warning, required this.offline});
  final Color armed, warning, offline;

  @override
  StatusColors copyWith({Color? armed, Color? warning, Color? offline}) =>
      StatusColors(armed: armed ?? this.armed, warning: warning ?? this.warning, offline: offline ?? this.offline);

  @override
  StatusColors lerp(StatusColors? other, double t) => other == null
      ? this
      : StatusColors(
          armed: Color.lerp(armed, other.armed, t)!,
          warning: Color.lerp(warning, other.warning, t)!,
          offline: Color.lerp(offline, other.offline, t)!,
        );
}

ThemeData _build(Brightness b) {
  final scheme = ColorScheme.fromSeed(seedColor: _seed, brightness: b);
  final dark = b == Brightness.dark;
  final base = ThemeData(colorScheme: scheme, useMaterial3: true, brightness: b);
  return base.copyWith(
    // Readable in sunlight: slightly larger body text, strong contrast.
    textTheme: base.textTheme.copyWith(
      bodyLarge: base.textTheme.bodyLarge?.copyWith(fontSize: 17, height: 1.4),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(fontSize: 15, height: 1.4),
    ),
    scaffoldBackgroundColor: dark ? scheme.surface : const Color(0xFFF7F8FA),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      backgroundColor: dark ? scheme.surface : const Color(0xFFF7F8FA),
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: dark ? scheme.surfaceContainerHigh : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: scheme.outlineVariant)),
    ),
    // Large touch targets for one-handed use.
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56), textStyle: base.textTheme.labelLarge?.copyWith(fontSize: 17, fontWeight: FontWeight.w600)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56), textStyle: base.textTheme.labelLarge?.copyWith(fontSize: 17)),
    ),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(minimumSize: const Size(48, 48))),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      filled: true,
      fillColor: dark ? scheme.surfaceContainerHighest : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    ),
    extensions: [
      StatusColors(
        armed: dark ? const Color(0xFF6BC48F) : _armed,
        warning: dark ? const Color(0xFFFFB86B) : _warning,
        offline: scheme.outline,
      ),
    ],
  );
}

final lightTheme = _build(Brightness.light);
final darkTheme = _build(Brightness.dark);

extension StatusColorsX on BuildContext {
  StatusColors get status => Theme.of(this).extension<StatusColors>()!;
}
