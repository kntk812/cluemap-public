import 'package:cluemap/features/account/component/profile_header/profile_header_avatar.dart';
import 'package:flutter/material.dart';

/// Compact circular avatar for post list cards (signed URL from [iconPath]).
class PostCardAvatar extends StatelessWidget {
  const PostCardAvatar({
    super.key,
    this.iconPath,
    this.diameter = 36,
  });

  final String? iconPath;
  final double diameter;

  @override
  Widget build(BuildContext context) {
    return ProfileHeaderAvatar(
      iconPath: iconPath,
      diameter: diameter,
    );
  }
}
