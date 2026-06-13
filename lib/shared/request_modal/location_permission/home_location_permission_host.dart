import 'dart:async' show unawaited;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:cluemap/features/map/state_map.dart';
import 'package:cluemap/shared/request_modal/location_permission/location_permission_modal_prefs.dart';
import 'package:cluemap/shared/request_modal/location_permission/show_location_permission_modal.dart';

/// 初回起動時に、地図準備後かつ未許可なら位置情報モーダルを一度出す。
class HomeLocationPermissionHost extends ConsumerStatefulWidget {
  const HomeLocationPermissionHost({super.key});

  @override
  ConsumerState<HomeLocationPermissionHost> createState() =>
      _HomeLocationPermissionHostState();
}

class _HomeLocationPermissionHostState
    extends ConsumerState<HomeLocationPermissionHost> {
  bool _startupScheduled = false;

  @override
  Widget build(BuildContext context) {
    ref.listen(mapboxMapProvider, (prev, next) {
      if (next != null && !_startupScheduled) {
        _startupScheduled = true;
        unawaited(_maybeShowStartupModal());
      }
    });
    return const SizedBox.shrink();
  }

  Future<void> _maybeShowStartupModal() async {
    if (!mounted) return;
    if (await LocationPermissionModalPrefs.shouldSkip()) return;
    final status = await Permission.locationWhenInUse.status;
    if (!mounted) return;
    if (status.isGranted) return;
    if (!mounted) return;
    await showLocationPermissionModal(context);
  }
}
