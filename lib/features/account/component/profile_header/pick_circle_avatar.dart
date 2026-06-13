import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:cluemap/shared/l10n/app_localizations.dart';
import 'package:cluemap/shared/image/circle_avatar_raster.dart';
import 'package:cluemap/shared/image/permission_camera.dart';
import 'package:cluemap/shared/image/sheet_gallery.dart';
import 'package:cluemap/shared/image/page_image_cropper.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

enum _AvatarImageSource { camera, gallery }

/// Camera / gallery / remove (profile edit sheet only).
enum AvatarProfileEditChoice { camera, gallery, remove }

/// Matches [SheetAgentInputConfig] layout: rounded surface, handle, padded rows.
class _PickAvatarSourceSheet extends StatelessWidget {
  const _PickAvatarSourceSheet({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: cs.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            _PickAvatarSourceRow(
              icon: Symbols.photo_camera_rounded,
              label: l10n.auth_createUser_avatarSourceCamera,
              onTap: () => Navigator.pop(context, _AvatarImageSource.camera),
            ),
            _PickAvatarSourceRow(
              icon: Symbols.image_rounded,
              label: l10n.auth_createUser_avatarSourceGallery,
              onTap: () => Navigator.pop(context, _AvatarImageSource.gallery),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _PickAvatarSourceRow extends StatelessWidget {
  const _PickAvatarSourceRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          children: [
            Icon(
              icon,
              fill: 1,
              weight: 500,
              opticalSize: 28,
              size: 28,
              color: cs.onSurface,
            ),
            const SizedBox(width: 16),
            Text(
              label,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet: camera, gallery, and optionally remove current profile photo.
class _ProfileAvatarEditSheet extends StatelessWidget {
  const _ProfileAvatarEditSheet({
    required this.l10n,
    required this.showRemoveOption,
  });

  final AppLocalizations l10n;
  final bool showRemoveOption;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: cs.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            _PickAvatarSourceRow(
              icon: Symbols.photo_camera_rounded,
              label: l10n.auth_createUser_avatarSourceCamera,
              onTap: () =>
                  Navigator.pop(context, AvatarProfileEditChoice.camera),
            ),
            _PickAvatarSourceRow(
              icon: Symbols.image_rounded,
              label: l10n.auth_createUser_avatarSourceGallery,
              onTap: () =>
                  Navigator.pop(context, AvatarProfileEditChoice.gallery),
            ),
            if (showRemoveOption)
              _PickAvatarSourceRow(
                icon: Symbols.delete_rounded,
                label: l10n.account_profile_avatarRemove,
                onTap: () =>
                    Navigator.pop(context, AvatarProfileEditChoice.remove),
              ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

/// Modal bottom sheet for changing profile photo (account screen).
Future<AvatarProfileEditChoice?> showProfileAvatarEditSheet(
  BuildContext context,
  AppLocalizations l10n, {
  required bool showRemoveOption,
}) {
  return showModalBottomSheet<AvatarProfileEditChoice>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _ProfileAvatarEditSheet(
      l10n: l10n,
      showRemoveOption: showRemoveOption,
    ),
  );
}

Future<void> _finalizeCircleAvatarJpeg({
  required String tempPath,
  required Color surfaceColor,
  required void Function(String path) onComplete,
}) async {
  try {
    final rasterPath = await writeCircleCroppedAvatarJpeg(
      tempPath,
      cornerColor: surfaceColor,
      quality: 88,
    );
    onComplete(rasterPath ?? tempPath);
  } catch (_) {
    onComplete(tempPath);
  }
}

/// Pick (in-app camera route or gallery), crop to circle, return local file path.
///
/// When [onRasterComplete] is set, the returned [Future] completes with a
/// temporary cropped JPEG path as soon as it is written; [onRasterComplete] is
/// invoked later with the final path after [writeCircleCroppedAvatarJpeg].
/// When [onRasterComplete] is null, the future completes only after that step
/// (legacy behavior).
Future<String?> pickAndCropCircleAvatar(
  BuildContext context,
  AppLocalizations l10n, {
  void Function(String path)? onRasterComplete,
  /// When non-null, skips the camera/gallery sheet (`true` = camera, `false` = gallery).
  bool? skipSheetUseCamera,
}) async {
  final _AvatarImageSource? source;
  if (skipSheetUseCamera != null) {
    source =
        skipSheetUseCamera ? _AvatarImageSource.camera : _AvatarImageSource.gallery;
  } else {
    source = await showModalBottomSheet<_AvatarImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _PickAvatarSourceSheet(l10n: l10n),
    );
  }
  if (source == null || !context.mounted) return null;

  final String? pickedPath;
  switch (source) {
    case _AvatarImageSource.camera:
      if (!context.mounted) return null;
      pickedPath = (await openCamera(context))?.path;
    case _AvatarImageSource.gallery:
      pickedPath = (await openGallerySingleImage())?.path;
  }

  if (pickedPath == null || !context.mounted) return null;

  final imageBytes = await File(pickedPath).readAsBytes();
  if (!context.mounted) return null;

  final Uint8List? croppedBytes = await Navigator.of(context).push<Uint8List>(
    MaterialPageRoute(
      builder: (_) => PageImageCropper(image: imageBytes),
      fullscreenDialog: true,
    ),
  );

  if (croppedBytes == null || !context.mounted) return null;

  final tempDir = await getTemporaryDirectory();
  final tempPath = '${tempDir.path}/cropped_${const Uuid().v4()}.jpg';

  await File(tempPath).writeAsBytes(croppedBytes);

  if (!context.mounted) return null;

  final surfaceColor = Theme.of(context).colorScheme.surface;

  if (onRasterComplete != null) {
    unawaited(
      _finalizeCircleAvatarJpeg(
        tempPath: tempPath,
        surfaceColor: surfaceColor,
        onComplete: onRasterComplete,
      ),
    );
    return tempPath;
  }

  final rasterPath = await writeCircleCroppedAvatarJpeg(
    tempPath,
    cornerColor: surfaceColor,
    quality: 88,
  );
  return rasterPath ?? tempPath;
}
