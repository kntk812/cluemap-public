import 'package:cluemap/shared/image/class_multi_image_file.dart';

class Post {
  final String id;
  final String userId;
  final DateTime postAt;
  final DateTime updateAt;
  final String postType;
  final List<String>? placeIds;
  final double? ratedStar;
  final List<MultiImageFile> images;
  final String title;
  final String content;
  final List<String> tags;

  /// From `public.users` (batch-loaded for feed cards).
  final String? authorName;

  /// From `public.users.handle` (display as @handle when [authorName] is empty).
  final String? authorHandle;

  /// Storage object path under `post_images` bucket (same as profile `users.icon`).
  final String? authorIconPath;

  Post({
    required this.id,
    required this.userId,
    required this.postAt,
    required this.updateAt,
    required this.postType,
    this.placeIds,
    this.ratedStar,
    required this.images,
    required this.title,
    required this.content,
    required this.tags,
    this.authorName,
    this.authorHandle,
    this.authorIconPath,
  });

  static const Object _unset = Object();

  Post copyWith({
    String? id,
    String? userId,
    DateTime? postAt,
    DateTime? updateAt,
    String? postType,
    List<String>? placeIds,
    double? ratedStar,
    List<MultiImageFile>? images,
    String? title,
    String? content,
    List<String>? tags,
    Object? authorName = _unset,
    Object? authorHandle = _unset,
    Object? authorIconPath = _unset,
  }) {
    return Post(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      postAt: postAt ?? this.postAt,
      updateAt: updateAt ?? this.updateAt,
      postType: postType ?? this.postType,
      placeIds: placeIds ?? this.placeIds,
      ratedStar: ratedStar ?? this.ratedStar,
      images: images ?? this.images,
      title: title ?? this.title,
      content: content ?? this.content,
      tags: tags ?? this.tags,
      authorName:
          authorName == _unset ? this.authorName : authorName as String?,
      authorHandle:
          authorHandle == _unset ? this.authorHandle : authorHandle as String?,
      authorIconPath: authorIconPath == _unset
          ? this.authorIconPath
          : authorIconPath as String?,
    );
  }
}
