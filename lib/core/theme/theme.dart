import 'package:fluent_ui/fluent_ui.dart';

class ObsidianFluxTheme {
  static const Color background = Color(0xFF131313);
  static const Color surface = Color(0xFF1A1A1A);
  static const Color surfaceContainer = Color(0xFF201F1F);
  static const Color primary = Color(0xFF8B5CF6);
  static const Color outline = Color(0xFF333333);
  static const Color onSurface = Color(0xFFE5E2E1);
  static const Color onSurfaceMuted = Color(0xFF9CA3AF);
  static const Color error = Color(0xFFFFB4AB);
  static const Color success = Color(0xFF10B981);

  static FluentThemeData get darkTheme {
    return FluentThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      accentColor: AccentColor.swatch({
        'normal': primary,
        'dark': const Color(0xFF7C3AED),
        'darker': const Color(0xFF6D28D9),
        'darkest': const Color(0xFF5B21B6),
        'light': const Color(0xFFA78BFA),
        'lighter': const Color(0xFFC4B5FD),
        'lightest': const Color(0xFFDDD6FE),
      }),
      activeColor: primary,
      cardColor: surface,
      typography: Typography.raw(
        title: const TextStyle(
          color: onSurface,
          fontFamily: 'Hanken Grotesk',
          fontSize: 32,
          fontWeight: FontWeight.w600,
        ),
        body: const TextStyle(
          color: onSurface,
          fontFamily: 'Inter',
          fontSize: 14,
          fontWeight: FontWeight.normal,
        ),
        caption: const TextStyle(
          color: onSurfaceMuted,
          fontFamily: 'Geist',
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
