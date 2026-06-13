import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

/// Upload cropped JPEG to Storage; returns object path for `users.icon`.
///
/// Onboarding may keep the avatar local-only for preview; call this when
/// `finalize-onboarding` should receive `icon`.
Future<String?> uploadUserAvatarIfPossible(String localPath) async {
  final uid = Supabase.instance.client.auth.currentUser?.id;
  if (uid == null) return null;

  final file = File(localPath);
  if (!await file.exists()) return null;

  const bucket = 'post_images';
  // First path segment must be auth.uid() for storage RLS (UPDATE/DELETE).
  final objectPath = '$uid/user_avatars/${const Uuid().v4()}.jpg';

  try {
    await Supabase.instance.client.storage.from(bucket).upload(
          objectPath,
          file,
          fileOptions: const FileOptions(
            upsert: true,
            contentType: 'image/jpeg',
          ),
        );
    return objectPath;
  } catch (_) {
    return null;
  }
}
