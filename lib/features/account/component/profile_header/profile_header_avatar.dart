import 'package:cluemap/shared/image/supabase_signed_url_repository.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

/// Circular avatar for the profile header: signed URL, placeholder, or loading.
class ProfileHeaderAvatar extends StatelessWidget {
  /// Default outer diameter (logical px). Change this to resize the header avatar.
  static const double defaultDiameter = 60;

  const ProfileHeaderAvatar({
    super.key,
    this.iconPath,
    this.busy = false,
    this.onTap,
    this.semanticsLabel,
    this.diameter = defaultDiameter,
  });

  final String? iconPath;
  final bool busy;
  final Future<void> Function()? onTap;
  final String? semanticsLabel;
  final double diameter;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final path = iconPath?.trim();
    final radius = diameter / 2;
    final placeholderIconSize = radius;

    final Widget core = path == null || path.isEmpty
        ? CircleAvatar(
            radius: radius,
            backgroundColor: colorScheme.surfaceContainerHighest,
            child: Icon(
              Symbols.person_rounded,
              size: placeholderIconSize,
              color: colorScheme.onSurfaceVariant,
            ),
          )
        : FutureBuilder<String>(
            future: SupabaseSignedUrlRepository.signedUrl(
              bucket: 'post_images',
              objectPath: path,
            ),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                return CircleAvatar(
                  radius: radius,
                  backgroundImage: NetworkImage(snapshot.data!),
                );
              }
              if (snapshot.hasError) {
                return CircleAvatar(
                  radius: radius,
                  backgroundColor: colorScheme.surfaceContainerHighest,
                  child: Icon(
                    Symbols.person_rounded,
                    size: placeholderIconSize,
                    color: colorScheme.onSurfaceVariant,
                  ),
                );
              }
              return CircleAvatar(
                radius: radius,
                backgroundColor: colorScheme.surfaceContainerHighest,
                child: SizedBox(
                  width: radius,
                  height: radius,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colorScheme.primary,
                  ),
                ),
              );
            },
          );

    Widget child = SizedBox(
      width: diameter,
      height: diameter,
      child: core,
    );

    if (onTap != null) {
      child = Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: busy ? null : () => onTap!(),
          child: child,
        ),
      );
    }

    if (busy) {
      child = Stack(
        alignment: Alignment.center,
        children: [
          child,
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colorScheme.surface.withValues(alpha: 0.5),
                ),
                child: Center(
                  child: SizedBox(
                    width: radius,
                    height: radius,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Semantics(
      label: semanticsLabel,
      button: onTap != null,
      child: child,
    );
  }
}
