import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cluemap/features/map/operation/map_initializer.dart';
import 'package:cluemap/features/map/state_map.dart';

/// 位置情報が許可されたあと、地図の Puck と初期カメラを同期する。
Future<void> syncMapAfterLocationGranted(WidgetRef ref, BuildContext context) async {
  final map = ref.read(mapboxMapProvider);
  if (map == null) return;
  if (!context.mounted) return;
  final container = ProviderScope.containerOf(context);
  await applyMapLocationPuckAndCameraIfPermitted(container, context, map);
}
