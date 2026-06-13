import 'package:cluemap/features/account/user/class_user_preference.dart';

List<User> users = [];

class User {
  final String id;
  final String name;
  final String icon;
  final DateTime birthdate;
  final DateTime updatedAt;

  /// メモリは userId をキーに DB（ベクトルDB等）から取得する疎結合な形。memoryKey は持たない。
  final UserPreference preference;

  User({
    required this.id,
    required this.name,
    required this.icon,
    required this.birthdate,
    required this.preference,
    required this.updatedAt,
  });
}
