import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart' as geo;
import 'package:permission_handler/permission_handler.dart';

import 'package:cluemap/shared/l10n/app_localizations.dart';
import 'package:cluemap/shared/request_modal/location_permission/location_permission_modal_prefs.dart';
import 'package:cluemap/shared/request_modal/location_permission/location_permission_modal_sync.dart';
import 'package:cluemap/shared/request_modal/location_permission/show_location_permission_modal.dart';

/// Resolves the device position to use as the route origin.
///
/// 未許可のときは共通モーダルを先に表示し（「次回から表示しない」でスキップ時は OS ダイアログのみ）、
/// 許可後に現在地を取得する。
Future<geo.Position?> resolveRouteOrigin(
  BuildContext context,
  WidgetRef ref,
) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.maybeOf(context);

  final skipModal = await LocationPermissionModalPrefs.shouldSkip();
  if (!context.mounted) return null;

  final granted = await _ensureLocationPermissionForRoute(
    context,
    ref,
    skipModal: skipModal,
    messenger: messenger,
    l10n: l10n,
  );
  if (!context.mounted) return null;
  if (!granted) return null;

  final serviceEnabled = await geo.Geolocator.isLocationServiceEnabled();
  if (!context.mounted) return null;
  if (!serviceEnabled) {
    messenger?.showSnackBar(
      SnackBar(content: Text(l10n.route_locationServiceDisabled)),
    );
    return null;
  }

  try {
    final last = await geo.Geolocator.getLastKnownPosition();
    if (last != null) return last;
    return await geo.Geolocator.getCurrentPosition(
      locationSettings: const geo.LocationSettings(
        accuracy: geo.LocationAccuracy.high,
      ),
    );
  } catch (_) {
    if (!context.mounted) return null;
    messenger?.showSnackBar(
      SnackBar(content: Text(l10n.route_locationUnavailable)),
    );
    return null;
  }
}

Future<bool> _ensureLocationPermissionForRoute(
  BuildContext context,
  WidgetRef ref, {
  required bool skipModal,
  required ScaffoldMessengerState? messenger,
  required AppLocalizations l10n,
}) async {
  var status = await Permission.locationWhenInUse.status;
  if (!context.mounted) return false;
  if (status.isGranted) return true;

  if (skipModal) {
    if (status.isPermanentlyDenied) {
      await openAppSettings();
      return false;
    }
    status = await Permission.locationWhenInUse.request();
    if (!context.mounted) return false;
    if (status.isGranted) {
      await syncMapAfterLocationGranted(ref, context);
      return true;
    }
    if (status.isPermanentlyDenied) {
      await openAppSettings();
      return false;
    }
    messenger?.showSnackBar(
      SnackBar(content: Text(l10n.route_locationPermissionDenied)),
    );
    return false;
  }

  final modalResult = await showLocationPermissionModal(context);
  if (!context.mounted) return false;
  return modalResult;
}
