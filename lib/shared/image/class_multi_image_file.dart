import 'dart:io';

import 'package:isar/isar.dart';
import 'package:path/path.dart' as p;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:cluemap/features/map/class/class_latlang.dart';

part 'class_multi_image_file.g.dart';

/// Holds multiple metadata fields for an image (path-based management).
/// "multi" indicates it carries several pieces of information.
@embedded
class MultiImageFile {
  MultiImageFile({
    this.id = '',
    this.userId = 'non_user_id',
    this.supabasePath = '',
    this.path = '',
    this.description,
    this.location,
    this.placeId,
    this.takenAt,
  });

  final String id;
  final String userId;
  final String supabasePath;
  /// ローカルファイルへのパス（元々 Isar の `path` カラム）
  final String path;

  /// Optional description, e.g. from AI image analysis.
  final String? description;

  /// 画像が撮影された / 紐づく位置情報（任意）
  @ignore
  final LatLng? location;

  // place_id
  final String? placeId;
  final DateTime? takenAt;

  /// Creates a [MultiImageFile] from a camera-captured image path.
  factory MultiImageFile.fromCameraPath(String localPath) {
    return MultiImageFile(
      id: 'img_${DateTime.now().microsecondsSinceEpoch}',
      supabasePath: '',
      path: localPath,
      takenAt: DateTime.now(),
    );
  }

  /// ローカルに安全なコピーを作成し、そのパスを持つ新しい [MultiImageFile] を返す。
  ///
  /// - [baseDir] にはアプリ側で管理したいディレクトリ（例: applicationDocumentsDirectory）を渡す。
  /// - 既に [path] が [baseDir] 配下にあればコピーは行わず、そのまま返す。
  Future<MultiImageFile> saveToLocalCopy(Directory baseDir) async {
    if (path.isEmpty) {
      return this;
    }

    final src = File(path);
    if (!await src.exists()) {
      return this;
    }

    // 既に baseDir 配下ならそのまま使う
    if (p.isWithin(baseDir.path, path)) {
      return this;
    }

    final ext = p.extension(path);
    final fileName = '$id$ext';
    final dstPath = p.join(baseDir.path, fileName);

    await baseDir.create(recursive: true);
    await src.copy(dstPath);

    return copyWith(path: dstPath);
  }

  /// Supabase Storage に画像をアップロードし、その storage パスを持つ [MultiImageFile] を返す。
  ///
  /// - [client]: Supabase クライアント
  /// - [bucket]: 使用するバケット名（例: 'post_images'）
  /// - [objectPath]: バケット内の保存パス（例: '$userId/$postId/$id'）
  ///
  /// すでに [supabasePath] が設定されている場合は何もしません（重複アップロード防止）。
  Future<MultiImageFile> saveToSupabaseStorage({
    required SupabaseClient client,
    required String bucket,
    required String objectPath,
  }) async {
    if (supabasePath.isNotEmpty) {
      // 既にアップロード済み
      return this;
    }

    if (path.isEmpty) {
      return this;
    }

    final file = File(path);
    if (!await file.exists()) {
      return this;
    }

    await client.storage.from(bucket).upload(objectPath, file);

    return copyWith(supabasePath: objectPath);
  }

  MultiImageFile copyWith({
    String? id,
    String? userId,
    String? supabasePath,
    String? path,
    String? description,
    LatLng? location,
    String? placeId,
    DateTime? takenAt,
  }) {
    return MultiImageFile(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      supabasePath: supabasePath ?? this.supabasePath,
      path: path ?? this.path,
      description: description ?? this.description,
      location: location ?? this.location,
      placeId: placeId ?? this.placeId,
      takenAt: takenAt ?? this.takenAt,
    );
  }
}
