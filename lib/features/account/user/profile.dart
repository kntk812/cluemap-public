/// `get-profile` Edge Function のレスポンス用（`users` + `profiles` join を想定）。
///
/// 旧レスポンス（flat: `id/name/icon/birthdate/created_at/updated_at`）も受けられるようにしている。
class Profile {
  // from `users`
  final String id;
  final String? handle;
  final String? name;
  final String? icon;
  final DateTime? birthdate;
  final DateTime? profileUpdatedAt;

  // from `profiles`
  final int? postsCount;
  final int? meetsCount;
  final int? followersCount;
  final Map<String, dynamic>? profileData;

  const Profile({
    required this.id,
    this.handle,
    this.name,
    this.icon,
    this.birthdate,
    this.profileUpdatedAt,
    this.postsCount,
    this.meetsCount,
    this.followersCount,
    this.profileData,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    final user = _asMap(json['user']) ?? _asMap(json['users']) ?? json;
    final profile = _asMap(json['profile']) ?? _asMap(json['profiles']) ?? json;

    final id = (user['id'] ?? json['id'])?.toString() ?? '';
    return Profile(
      id: id,
      handle: (user['handle'] ?? json['handle'])?.toString(),
      name: (user['name'] ?? json['name'])?.toString(),
      icon: (user['icon'] ?? json['icon'])?.toString(),
      birthdate: _parseDate(user['birthdate'] ?? json['birthdate']),
      profileUpdatedAt: _parseDate(
        user['profile_updated_at'] ??
            user['updated_at'] ??
            json['profile_updated_at'] ??
            json['updated_at'],
      ),
      postsCount: _parseInt(profile['posts_count'] ?? json['posts_count']),
      meetsCount: _parseInt(profile['meets_count'] ?? json['meets_count']),
      followersCount:
          _parseInt(profile['followers_count'] ?? json['followers_count']),
      profileData: _asMap(profile['profile_data'] ?? json['profile_data']),
    );
  }

  static Map<String, dynamic>? _asMap(dynamic value) {
    if (value == null) return null;
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return Map<String, dynamic>.from(
        value.map((k, v) => MapEntry(k.toString(), v)),
      );
    }
    return null;
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    try {
      return DateTime.parse(value.toString());
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'handle': handle,
      'name': name,
      'icon': icon,
      'birthdate': birthdate?.toIso8601String(),
      'profile_updated_at': profileUpdatedAt?.toIso8601String(),
      'posts_count': postsCount,
      'meets_count': meetsCount,
      'followers_count': followersCount,
      'profile_data': profileData,
    };
  }
}
