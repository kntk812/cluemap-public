import 'package:flutter/material.dart';

import 'package:cluemap/shared/theme/dm_chat_bubble_theme.dart';

const Color white = Color(0xFFFFFFFF);
const Color black = Color(0xFF111111);
const Color gray = Color(0xFF7F8A8A);
const Color lightGray = Color(0xFFF5F5F5);

const Color brandPrimary = Color(0xE65DC1B9);
const Color brandSecondary = Color(0xFFF98690);
const Color brandError = Color(0xFFF11C1C);

extension ColorOpacity on Color {
  Color get op00 => withValues(alpha: 0.00);
  Color get op02 => withValues(alpha: 0.02);
  Color get op04 => withValues(alpha: 0.04);
  Color get op05 => withValues(alpha: 0.05);
  Color get op08 => withValues(alpha: 0.08);
  Color get op10 => withValues(alpha: 0.10);
  Color get op15 => withValues(alpha: 0.15);
  Color get op20 => withValues(alpha: 0.20);
  Color get op30 => withValues(alpha: 0.30);
  Color get op50 => withValues(alpha: 0.50);
  Color get op90 => withValues(alpha: 0.90);
}

// Minimal Editorial Palette (Light)
const Color _lightPrimary = Color(0xFF111111);
const Color _lightSecondary = Color(0xFF757575);
const Color _lightError = Color(0xFFFF6E84);
/// Low Saturation Minimal Editorial UI (Light)
final ColorScheme lightAppColorScheme = ColorScheme.fromSeed(
  seedColor: _lightPrimary,
  brightness: Brightness.light,
  dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
).copyWith(
  primary: brandPrimary,
  onPrimary: white,
  secondary: _lightSecondary,
  onSecondary: white,
  error: _lightError,
  onError: white,
  surface: white,
  onSurface: black,
  onSurfaceVariant: gray,
  surfaceContainerLowest: white,
  surfaceContainerLow: const Color(0xFFF5F5F5),
  surfaceContainer: const Color(0xFFF0F0F0),
  surfaceContainerHigh: const Color(0xFFEBEBEB),
  surfaceContainerHighest: white,
  outline: const Color(0xFFD6D6D6),
  outlineVariant: lightGray,
);

TextTheme createAppTextTheme(ColorScheme cs) {
  return TextTheme(
    headlineLarge: TextStyle(
      fontSize: 28.0,
      color: cs.onSurface,
      fontWeight: FontWeight.w700,
      height: 1.2,
      letterSpacing: -0.5,
    ),
    bodyLarge: TextStyle(
      fontSize: 16.0,
      color: cs.onSurface,
      fontWeight: FontWeight.w400,
      height: 1.6,
      letterSpacing: 0.0,
    ),
    bodyMedium: TextStyle(
      color: cs.onSurfaceVariant,
      fontSize: 15.0,
      fontWeight: FontWeight.w400,
      height: 1.5,
      letterSpacing: 0.0,
    ),
    bodySmall: TextStyle(
      fontSize: 13.0,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.2,
      color: cs.onSurfaceVariant,
    ),
    labelLarge: TextStyle(
      fontSize: 14.0,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.1,
      color: cs.onSurface,
    ),
  );
}

/// Minimal Chrome: no elevation, subtle borders
ThemeData applySharedChrome(ThemeData base, ColorScheme cs) {
  const radius = 12.0;
  const sheetRadius = 16.0;
  return base.copyWith(
    appBarTheme: AppBarTheme(
      iconTheme: IconThemeData(
        color: cs.onSurface,
        size: 32,
        weight: 400,
        opticalSize: 40,
      ),
      titleTextStyle: TextStyle(
        fontSize: 20.0,
        fontWeight: FontWeight.w600,
        color: cs.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: cs.surfaceContainerHighest,
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
      ),
      clipBehavior: Clip.antiAlias,
    ),
    dividerTheme: DividerThemeData(
      color: cs.outlineVariant,
      thickness: 1,
      space: 1,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: cs.surfaceContainerHigh,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: cs.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(sheetRadius)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: cs.inverseSurface,
      contentTextStyle: TextStyle(
        color: cs.onInverseSurface,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: cs.onPrimary,
      indicatorColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return IconThemeData(
            color: cs.onSurface,
            size: 28,
          );
        }
        return IconThemeData(
          color: cs.onSurfaceVariant.withValues(alpha: 0.8),
          size: 28,
        );
      }),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
      elevation: 0,
    ),
  );
}

final ThemeData lightTheme = applySharedChrome(
  ThemeData(
    useMaterial3: true,
    colorScheme: lightAppColorScheme,
    scaffoldBackgroundColor: lightAppColorScheme.surfaceContainerLowest,
    fontFamily: 'DMSans',
    fontFamilyFallback: const ['sans-serif'],
    textTheme: createAppTextTheme(lightAppColorScheme),
    iconTheme: const IconThemeData(fill: 0, grade: 0),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: gray,
      selectionColor: brandPrimary,
      selectionHandleColor: gray,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: lightAppColorScheme.surfaceContainerLowest,
      foregroundColor: lightAppColorScheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: gray,
        shape: const CircleBorder(),
        iconSize: 26,
        fixedSize: const Size(48, 48),
        overlayColor: lightAppColorScheme.onSurface.withValues(alpha: 0.04),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: false,
      contentPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
      hintStyle: TextStyle(
        color: lightAppColorScheme.onSurfaceVariant,
        fontSize: 16.0,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      border: InputBorder.none,
    ),
    extensions: const [DmChatBubbleTheme.light],
  ),
  lightAppColorScheme,
);
