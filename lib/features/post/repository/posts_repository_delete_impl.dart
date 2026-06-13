import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> deletePostImpl({
  required SupabaseClient client,
  required String postId,
}) async {
  final response = await client.functions.invoke(
    'delete-post',
    body: {'post_id': postId},
  );

  if (response.status != 200) {
    final data = response.data;
    final msg = data is Map && data['error'] != null
        ? data['error'].toString()
        : 'status ${response.status}';
    throw Exception(msg);
  }
}
