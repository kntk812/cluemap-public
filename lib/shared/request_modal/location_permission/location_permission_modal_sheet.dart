import 'dart:async' show unawaited;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:cluemap/shared/l10n/app_localizations.dart';
import 'package:cluemap/shared/request_modal/location_permission/location_permission_modal_prefs.dart';
import 'package:cluemap/shared/request_modal/location_permission/location_permission_modal_sync.dart';

/// 位置情報の事前説明用ボトムシート（起動時・ルート共通）。
///
/// [onFinished] は [showModalBottomSheet] の builder が受け取る `sheetContext` で
/// `Navigator.pop` するクロージャを渡す（[State.context] だと go_router 側を誤って pop するのを防ぐ）。
class LocationPermissionModalSheet extends ConsumerStatefulWidget {
  const LocationPermissionModalSheet({
    super.key,
    required this.onFinished,
  });

  final void Function(bool granted) onFinished;

  @override
  ConsumerState<LocationPermissionModalSheet> createState() =>
      _LocationPermissionModalSheetState();
}

class _LocationPermissionModalSheetState
    extends ConsumerState<LocationPermissionModalSheet>
    with WidgetsBindingObserver {
  bool _dontShowAgain = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_closeIfGranted());
    }
  }

  Future<void> _closeIfGranted() async {
    final status = await Permission.locationWhenInUse.status;
    if (!mounted) return;
    if (!status.isGranted) return;
    if (_dontShowAgain) {
      await LocationPermissionModalPrefs.setSkip(true);
    }
    if (!mounted) return;
    await syncMapAfterLocationGranted(ref, context);
    if (!mounted) return;
    widget.onFinished(true);
  }

  Future<void> _onAllowPressed() async {
    var status = await Permission.locationWhenInUse.status;
    if (!mounted) return;
    if (status.isGranted) {
      if (_dontShowAgain) {
        await LocationPermissionModalPrefs.setSkip(true);
      }
      if (!mounted) return;
      await syncMapAfterLocationGranted(ref, context);
      if (!mounted) return;
      widget.onFinished(true);
      return;
    }
    if (status.isPermanentlyDenied) {
      await openAppSettings();
      return;
    }
    status = await Permission.locationWhenInUse.request();
    if (!mounted) return;
    if (status.isGranted) {
      if (_dontShowAgain) {
        await LocationPermissionModalPrefs.setSkip(true);
      }
      if (!mounted) return;
      await syncMapAfterLocationGranted(ref, context);
      if (!mounted) return;
      widget.onFinished(true);
    }
  }

  void _onClosePressed() {
    if (_dontShowAgain) {
      unawaited(LocationPermissionModalPrefs.setSkip(true));
    }
    widget.onFinished(false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              onPressed: _onClosePressed,
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              style: IconButton.styleFrom(
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
              ),
              constraints: const BoxConstraints(minWidth: 36, minHeight: 32),
              icon: Icon(Symbols.close_rounded, color: colorScheme.onSurface),
            ),
          ),
            Text(
              l10n.location_permission_modal_title,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.location_permission_modal_body,
              style: textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w400,
                color: colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 51,
              child: FilledButton(
                onPressed: _onAllowPressed,
                style: FilledButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: const Color(0xFFFFFFFF),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: Text(
                  l10n.location_permission_modal_allowButton,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _dontShowAgain,
              onChanged: (v) {
                setState(() => _dontShowAgain = v ?? false);
              },
              title: Text(
                l10n.location_permission_modal_dontShowAgain,
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
    );
  }
}
