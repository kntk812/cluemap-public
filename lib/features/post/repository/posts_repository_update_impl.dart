import 'package:supabase_flutter/supabase_flutter.dart';

import 'posts_repository_utils.dart';

Future<void> updatePostRatedStarImpl({
  required SupabaseClient client,
  required String postId,
  required double? ratedStar,
}) async {
  final userId = requireAuthUserId(client);
  final now = nowUtc();

  // Use UPDATE (not upsert/insert) so the `posts` UPDATE trigger fires.
  await client
      .from('posts')
      .update({
        'rated_star': ratedStar,
        'updated_at': now.toIso8601String(),
      })
      .eq('id', postId)
      .eq('user_id', userId)
      .select('id')
      .single();
}

