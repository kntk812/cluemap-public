import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

class ExplorerPage extends ConsumerWidget {
  const ExplorerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: Center(
        child: Text(
          l10n.common_comingSoon,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}
