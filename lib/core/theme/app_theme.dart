import 'package:material_ui/material_ui.dart';

abstract final class TdpColors {
  static const background = Color(0xFF09080E);
  static const surface = Color(0xFF14111B);
  static const surfaceRaised = Color(0xFF201A2A);
  static const border = Color(0xFF332B40);
  static const accent = Color(0xFFC18DFF);
  static const accentDeep = Color(0xFF8452D4);
  static const lime = Color(0xFF7FD49A);
  static const cyan = Color(0xFF80B9FF);
  static const amber = Color(0xFFF3CF7A);
  static const bronze = Color(0xFFE59A67);
  static const text = Color(0xFFF7F4FC);
  static const muted = Color(0xFFA69EAF);
  static const danger = Color(0xFFEF626D);
}

ThemeData buildTdpTheme() {
  final colorScheme =
      ColorScheme.fromSeed(
        seedColor: TdpColors.accent,
        brightness: Brightness.dark,
        surface: TdpColors.surface,
      ).copyWith(
        primary: TdpColors.accent,
        onPrimary: const Color(0xFF17101F),
        secondary: const Color(0xFFD1B9FF),
        onSecondary: const Color(0xFF1B1425),
        surface: TdpColors.surface,
        surfaceContainerHighest: TdpColors.surfaceRaised,
        error: TdpColors.danger,
      );

  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(11),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: TdpColors.background,
    fontFamily: 'Segoe UI',
    visualDensity: VisualDensity.standard,
    cardTheme: const CardThemeData(
      color: TdpColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        side: BorderSide(color: TdpColors.border),
      ),
    ),
    dividerTheme: const DividerThemeData(color: TdpColors.border, thickness: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF0F0D15),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: TdpColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: TdpColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: TdpColors.accent, width: 1.5),
      ),
      labelStyle: const TextStyle(color: TdpColors.muted),
      hintStyle: const TextStyle(color: Color(0xFF81798D)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: TdpColors.accent,
        foregroundColor: const Color(0xFF17101F),
        disabledBackgroundColor: TdpColors.surfaceRaised,
        disabledForegroundColor: TdpColors.muted,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: buttonShape,
        elevation: 1,
        textStyle: const TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: 13,
          letterSpacing: .15,
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: TdpColors.accentDeep,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: buttonShape,
        elevation: 1,
        textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style:
          OutlinedButton.styleFrom(
            foregroundColor: TdpColors.text,
            side: const BorderSide(color: Color(0xFF51455F)),
            backgroundColor: const Color(0xFF191521),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            shape: buttonShape,
            textStyle: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ).copyWith(
            overlayColor: WidgetStatePropertyAll(
              TdpColors.accent.withValues(alpha: .10),
            ),
          ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: TdpColors.accent,
        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
        shape: buttonShape,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        foregroundColor: const WidgetStatePropertyAll(Color(0xFFD6C8E8)),
        backgroundColor: const WidgetStatePropertyAll(Color(0xFF191521)),
        side: const WidgetStatePropertyAll(
          BorderSide(color: Color(0xFF3D334A)),
        ),
        shape: WidgetStatePropertyAll(buttonShape),
        overlayColor: WidgetStatePropertyAll(
          TdpColors.accent.withValues(alpha: .10),
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: TdpColors.accentDeep,
      contentTextStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w700,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: TdpColors.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: const BorderSide(color: TdpColors.border),
      ),
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w900,
        letterSpacing: -0.9,
      ),
      headlineMedium: TextStyle(
        fontSize: 27,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
      ),
      titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      bodyLarge: TextStyle(fontSize: 15, color: TdpColors.text),
      bodyMedium: TextStyle(fontSize: 14, color: TdpColors.muted),
      labelLarge: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
    ),
  );
}
