import 'package:flutter/material.dart';

import 'package:cluemap/shared/theme/dm_chat_bubble_theme.dart';
import 'light_theme.dart';

// Minimal Editorial Palette (Dark)
const Color _darkPrimary = Color(0xFFEEEEEE);
const Color _darkSecondary = Color(0xFFA0A0A0);
const Color _darkError = Color(0xFFE57373);
final ColorScheme darkAppColorScheme = ColorScheme.fromSeed(
  seedColor: _darkPrimary,
  brightness: Brightness.dark,
  dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
).copyWith(
  primary: brandPrimary,
  onPrimary: black,
  secondary: _darkSecondary,
  onSecondary: black,
  error: _darkError,
  onError: black,
  surface: black,
  onSurface: const Color(0xFFEEEEEE),
  onSurfaceVariant: const Color(0xFFA0A0A0),
  surfaceContainerLowest: black,
  surfaceContainerLow: const Color(0xFF1A1A1A),
  surfaceContainer: const Color(0xFF222222),
  surfaceContainerHigh: const Color(0xFF2A2A2A),
  surfaceContainerHighest: black,
  outline: const Color(0xFF444444),
  outlineVariant: const Color(0xFF2A2A2A),
);

final ThemeData darkTheme = applySharedChrome(
  ThemeData(
    useMaterial3: true,
    colorScheme: darkAppColorScheme,
    scaffoldBackgroundColor: darkAppColorScheme.surfaceContainerLowest,
    fontFamily: 'DMSans',
    fontFamilyFallback: const ['sans-serif'],
    textTheme: createAppTextTheme(darkAppColorScheme),
    iconTheme: const IconThemeData(
      fill: 0,
      grade: 0,
    ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    textSelectionTheme: TextSelectionThemeData(
      // TextField や TextField 系のキャレット/ハンドル色を統一する
      cursorColor: gray,
      selectionColor: brandPrimary,
      selectionHandleColor: gray,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: darkAppColorScheme.surfaceContainerLowest,
      foregroundColor: darkAppColorScheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: darkAppColorScheme.onSurfaceVariant,
        shape: const CircleBorder(),
        iconSize: 26,
        fixedSize: const Size(48, 48),
        overlayColor: darkAppColorScheme.onSurface.withValues(alpha: 0.08),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: false,
      contentPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
      hintStyle: TextStyle(
        color: darkAppColorScheme.onSurfaceVariant,
        fontSize: 16.0,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      border: InputBorder.none,
    ),
    extensions: const [DmChatBubbleTheme.dark],
  ),
  darkAppColorScheme,
);
