import 'package:flutter/material.dart';

// -----------------------------------------------------------------------------
// 地図ローディング UI (file_system: component/map_loading.dart)
// -----------------------------------------------------------------------------

/// 地図読み込み中のオーバーレイ。
/// 初期位置が設定されるまでの「地球儀」表示を隠すために使用する。
class MapLoadingOverlay extends StatelessWidget {
  const MapLoadingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
