import 'package:cluemap/shared/l10n/app_localizations.dart';

/// Name / birthdate rules for [PageCreateUser] (onboarding).
abstract final class CreateUserOnboardingValidation {
  /// 世界で一番長い地名に対応する文字数
  static const int nameMaxLength = 92;
  static const int minAgeYears = 13;
  static const int maxAgeYears = 120;

  static String? name(AppLocalizations l10n, String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return l10n.auth_createUser_errorNameEmpty;
    if (trimmed.length > nameMaxLength) {
      return l10n.auth_createUser_errorNameTooLong(nameMaxLength);
    }
    return null;
  }

  static String? birthdate(AppLocalizations l10n, DateTime? value) {
    if (value == null) return l10n.auth_createUser_errorBirthdateEmpty;

    final today = DateTime.now();
    final latestAllowed = DateTime(today.year, today.month, today.day);
    if (value.isAfter(latestAllowed)) {
      return l10n.auth_createUser_errorBirthdateInFuture;
    }

    int ageYears = today.year - value.year;
    final hadBirthdayThisYear = (today.month > value.month) ||
        (today.month == value.month && today.day >= value.day);
    if (!hadBirthdayThisYear) ageYears -= 1;

    if (ageYears < minAgeYears) {
      return l10n.auth_createUser_errorBirthdateTooYoung;
    }
    if (ageYears > maxAgeYears) {
      return l10n.auth_createUser_errorBirthdateTooOld(maxAgeYears);
    }
    return null;
  }

  static int completedAgeYears(DateTime birthdate) {
    final today = DateTime.now();
    var ageYears = today.year - birthdate.year;
    final hadBirthdayThisYear = (today.month > birthdate.month) ||
        (today.month == birthdate.month && today.day >= birthdate.day);
    if (!hadBirthdayThisYear) ageYears -= 1;
    return ageYears;
  }
}
