import 'dart:io';
import 'dart:math' as math;

import 'package:cluemap/shared/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

/// Large circular avatar preview from a local file path (e.g. cropped JPEG).
///
/// Radius is ~52% of screen width, capped for 16px horizontal inset on each side.
class ProfileAvatarCircleLocal extends StatelessWidget {
  const ProfileAvatarCircleLocal({
    super.key,
    this.previewPath,
    this.onPressed,
    this.semanticsLabel,
    this.semanticsHint,
  });

  /// Cropped local image path (JPEG), if any.
  final String? previewPath;

  final VoidCallback? onPressed;

  final String? semanticsLabel;
  final String? semanticsHint;

  bool get _hasPreview => previewPath != null && previewPath!.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final mediaWidth = MediaQuery.sizeOf(context).width;
    final avatarRadius = _largeCircleRadius(mediaWidth);

    return Center(
      child: Semantics(
        button: onPressed != null,
        label: semanticsLabel ?? l10n.auth_createUser_photoSelect,
        hint: semanticsHint,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: CircleAvatar(
              radius: avatarRadius,
              backgroundColor: cs.surfaceContainerHighest,
              backgroundImage:
                  _hasPreview ? FileImage(File(previewPath!)) : null,
              child: !_hasPreview
                  ? Icon(
                      Symbols.person,
                      size: avatarRadius,
                      color: cs.onSurfaceVariant,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

double _largeCircleRadius(double mediaWidth, {double horizontalInset = 16}) {
  final maxRadius = (mediaWidth - horizontalInset * 2) / 2;
  final targetRadius = mediaWidth * 0.52 / 2;
  return math.min(math.max(targetRadius, 80.0), maxRadius);
}
