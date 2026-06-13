import 'package:flutter/widgets.dart';

/// BottomNavigationBar（Material 3 `NavigationBar`）の高さ計算を共通化するためのユーティリティ。
///
/// このアプリでは、見た目の「総高さ」を約84pxに揃えつつ、
/// デバイスの下部SafeArea（home indicatorなど）を考慮して
/// コンテンツ領域の高さを調整している。
const double kBottomNavBarDesignTotalHeight = 84.0;
const double kBottomNavBarMinContentHeight = 56.0;
const double kBottomNavBarMaxContentHeight = 84.0;

/// `NavigationBar.height` に渡す「コンテンツ領域」の高さ。
double bottomNavBarContentHeight(BuildContext context) {
  final systemBottomInset = MediaQuery.of(context).viewPadding.bottom;
  return (kBottomNavBarDesignTotalHeight - systemBottomInset)
      .clamp(kBottomNavBarMinContentHeight, kBottomNavBarMaxContentHeight);
}

/// SafeAreaを含めた「総高さ」。
/// `NavigationBar.height` + `MediaQuery.viewPadding.bottom` 相当。
double bottomNavBarTotalHeight(BuildContext context) {
  final systemBottomInset = MediaQuery.of(context).viewPadding.bottom;
  return bottomNavBarContentHeight(context) + systemBottomInset;
}

/// キーボードまたはNavigationBarの高さに応じて、適切なボトムパディングを計算する。
///
/// InputAreaなど、画面最下部に固定される要素のボトムパディングとして利用する。
double bottomPaddingWithKeyboard(
  BuildContext context, {
  double keyboardClosedPadding = 24.0,
  double keyboardOpenPadding = 16.0,
}) {
  final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
  final navBarHeight = bottomNavBarTotalHeight(context);
  final isKeyboardClosed = keyboardHeight < 32.0;

  final baseHeight =
      keyboardHeight > navBarHeight ? keyboardHeight : navBarHeight;
  return baseHeight +
      (isKeyboardClosed ? keyboardClosedPadding : keyboardOpenPadding);
}
