import 'package:flutter/material.dart';

// ─── App Theme ────────────────────────────────────────────────────────────────
// Usage in MaterialApp:
//   theme: AppTheme.light,
//   darkTheme: AppTheme.dark,
//   themeMode: context.watch<ThemeProvider>().themeMode,

class AppTheme {
  AppTheme._();

  static const _primary = Color(0xFF0F6E56);
  static const _primaryLight = Color(0xFF1D9E75);
  static const _red = Color(0xFFE24B4A);

  // ── Light ──────────────────────────────────────────────────────────────────
  static final ThemeData light = ThemeData(
    useMaterial3: false,
    brightness: Brightness.light,
    primaryColor: _primary,
    scaffoldBackgroundColor: const Color(0xFFF4F3EE),
    colorScheme: const ColorScheme.light(
      primary: _primary,
      secondary: _primaryLight,
      error: _red,
      surface: Colors.white,
      onPrimary: Colors.white,
      onSurface: Color(0xFF1A1A18),
    ),
    cardColor: Colors.white,
    dividerColor: const Color(0xFFECEBE4),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFF4F3EE),
      elevation: 0,
      iconTheme: IconThemeData(color: Color(0xFF1A1A18)),
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: Color(0xFF1A1A18),
        letterSpacing: -0.3,
      ),
    ),
    bottomAppBarTheme: const BottomAppBarThemeData(
      color: Colors.white,
      elevation: 8,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: _primary,
      foregroundColor: Colors.white,
    ),
    extensions: const [AppColors.light],
  );

  // ── Dark ───────────────────────────────────────────────────────────────────
  static final ThemeData dark = ThemeData(
    useMaterial3: false,
    brightness: Brightness.dark,
    primaryColor: _primary,
    scaffoldBackgroundColor: const Color(0xFF111211),
    colorScheme: const ColorScheme.dark(
      primary: _primary,
      secondary: _primaryLight,
      error: _red,
      surface: Color(0xFF1E1F1E),
      onPrimary: Colors.white,
      onSurface: Color(0xFFF0EFE9),
    ),
    cardColor: const Color(0xFF1E1F1E),
    dividerColor: const Color(0xFF2C2C2C),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF111211),
      elevation: 0,
      iconTheme: IconThemeData(color: Color(0xFFF0EFE9)),
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: Color(0xFFF0EFE9),
        letterSpacing: -0.3,
      ),
    ),
    bottomAppBarTheme: const BottomAppBarThemeData(
      color: Color(0xFF1E1F1E),
      elevation: 8,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: _primary,
      foregroundColor: Colors.white,
    ),
    extensions: const [AppColors.dark],
  );
}

// ─── AppColors ThemeExtension ─────────────────────────────────────────────────
// Access anywhere: Theme.of(context).appColors
//
// IMPORTANT: Do NOT use AppColors.light / AppColors.dark directly in widgets.
// Always use Theme.of(context).appColors so dark mode works correctly.
class AppColors extends ThemeExtension<AppColors> {
  final Color cardBg;
  final Color pageBg;
  final Color borderColor;
  final Color labelColor;
  final Color textColor;
  final Color inputFill;
  final Color chipBg;
  final Color summaryTileBg;
  final Color iconContainerBg;

  // Brand colors — same in both themes, safe to use directly
  static const primary = Color(0xFF0F6E56);
  static const primaryLight = Color(0xFF1D9E75);
  static const red = Color(0xFFE24B4A);
  static const white = Colors.white;

  const AppColors({
    required this.cardBg,
    required this.pageBg,
    required this.borderColor,
    required this.labelColor,
    required this.textColor,
    required this.inputFill,
    required this.chipBg,
    required this.summaryTileBg,
    required this.iconContainerBg,
  });

  static const light = AppColors(
    cardBg: Colors.white,
    pageBg: Color(0xFFF4F3EE),
    borderColor: Color(0xFFD3D1C7),
    labelColor: Color(0xFF888780),
    textColor: Color(0xFF1A1A18),
    inputFill: Colors.white,
    chipBg: Colors.white,
    summaryTileBg: Color(0xFFF4F3EE),
    iconContainerBg: Color(0xFFF4F3EE),
  );

  static const dark = AppColors(
    cardBg: Color(0xFF1E1F1E),
    pageBg: Color(0xFF111211),
    borderColor: Color(0xFF2C2C2C),
    labelColor: Color(0xFF6E6E6E),
    textColor: Color(0xFFF0EFE9),
    inputFill: Color(0xFF1E1F1E),
    chipBg: Color(0xFF2A2B2A),
    summaryTileBg: Color(0xFF2A2B2A),
    iconContainerBg: Color(0xFF2A2B2A),
  );

  @override
  AppColors copyWith({
    Color? cardBg,
    Color? pageBg,
    Color? borderColor,
    Color? labelColor,
    Color? textColor,
    Color? inputFill,
    Color? chipBg,
    Color? summaryTileBg,
    Color? iconContainerBg,
  }) {
    return AppColors(
      cardBg: cardBg ?? this.cardBg,
      pageBg: pageBg ?? this.pageBg,
      borderColor: borderColor ?? this.borderColor,
      labelColor: labelColor ?? this.labelColor,
      textColor: textColor ?? this.textColor,
      inputFill: inputFill ?? this.inputFill,
      chipBg: chipBg ?? this.chipBg,
      summaryTileBg: summaryTileBg ?? this.summaryTileBg,
      iconContainerBg: iconContainerBg ?? this.iconContainerBg,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      cardBg: Color.lerp(cardBg, other.cardBg, t)!,
      pageBg: Color.lerp(pageBg, other.pageBg, t)!,
      borderColor: Color.lerp(borderColor, other.borderColor, t)!,
      labelColor: Color.lerp(labelColor, other.labelColor, t)!,
      textColor: Color.lerp(textColor, other.textColor, t)!,
      inputFill: Color.lerp(inputFill, other.inputFill, t)!,
      chipBg: Color.lerp(chipBg, other.chipBg, t)!,
      summaryTileBg: Color.lerp(summaryTileBg, other.summaryTileBg, t)!,
      iconContainerBg:
          Color.lerp(iconContainerBg, other.iconContainerBg, t)!,
    );
  }
}

// ─── Convenience extension ────────────────────────────────────────────────────
extension ThemeDataX on ThemeData {
  AppColors get appColors => extension<AppColors>() ?? AppColors.light;
}