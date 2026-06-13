import 'package:flutter/material.dart';

/// DM chat bubble colors (light / dark).
@immutable
class DmChatBubbleTheme extends ThemeExtension<DmChatBubbleTheme> {
  const DmChatBubbleTheme({
    required this.peerBackground,
    required this.mineGradient,
    required this.quoteBackground,
    required this.quoteTextColor,
    required this.quoteDividerColor,
    this.quoteDividerWidth = 1.2,
  });

  final Color peerBackground;
  final Gradient mineGradient;
  final Color quoteBackground;
  final Color quoteTextColor;
  final Color quoteDividerColor;
  final double quoteDividerWidth;

  static const DmChatBubbleTheme light = DmChatBubbleTheme(
    peerBackground: Color(0xFFF1F1F1),
    quoteBackground: Color(0xFFF5F5F5),
    quoteTextColor: Color(0xFFA1A1A1),
    quoteDividerColor: Color(0xFFF1F1F1),
    mineGradient: LinearGradient(
      begin: Alignment(-0.998, -0.07),
      end: Alignment(0.998, 0.07),
      colors: [
        Color(0xCCA2F9F2),
        Color(0xCC7EE8FA),
      ],
    ),
  );

  static const DmChatBubbleTheme dark = DmChatBubbleTheme(
    peerBackground: Color(0xFF2A2A2A),
    quoteBackground: Color(0xFF2E2E2E),
    quoteTextColor: Color(0xFF8E8E8E),
    quoteDividerColor: Color(0xFF3D3D3D),
    mineGradient: LinearGradient(
      begin: Alignment(-0.998, -0.07),
      end: Alignment(0.998, 0.07),
      colors: [
        Color(0x99A2F9F2),
        Color(0x997EE8FA),
      ],
    ),
  );

  @override
  DmChatBubbleTheme copyWith({
    Color? peerBackground,
    Gradient? mineGradient,
    Color? quoteBackground,
    Color? quoteTextColor,
    Color? quoteDividerColor,
    double? quoteDividerWidth,
  }) {
    return DmChatBubbleTheme(
      peerBackground: peerBackground ?? this.peerBackground,
      mineGradient: mineGradient ?? this.mineGradient,
      quoteBackground: quoteBackground ?? this.quoteBackground,
      quoteTextColor: quoteTextColor ?? this.quoteTextColor,
      quoteDividerColor: quoteDividerColor ?? this.quoteDividerColor,
      quoteDividerWidth: quoteDividerWidth ?? this.quoteDividerWidth,
    );
  }

  @override
  DmChatBubbleTheme lerp(DmChatBubbleTheme? other, double t) {
    if (other == null) return this;
    return DmChatBubbleTheme(
      peerBackground: Color.lerp(peerBackground, other.peerBackground, t)!,
      mineGradient: t < 0.5 ? mineGradient : other.mineGradient,
      quoteBackground:
          Color.lerp(quoteBackground, other.quoteBackground, t)!,
      quoteTextColor: Color.lerp(quoteTextColor, other.quoteTextColor, t)!,
      quoteDividerColor:
          Color.lerp(quoteDividerColor, other.quoteDividerColor, t)!,
      quoteDividerWidth: quoteDividerWidth,
    );
  }
}

extension DmChatBubbleThemeContext on BuildContext {
  DmChatBubbleTheme get dmChatBubble =>
      Theme.of(this).extension<DmChatBubbleTheme>() ?? DmChatBubbleTheme.light;
}
