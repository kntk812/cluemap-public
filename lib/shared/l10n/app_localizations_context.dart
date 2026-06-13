import 'package:flutter/widgets.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

/// Same as `AppLocalizations.of(this)!` when localizations are present.
extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}
