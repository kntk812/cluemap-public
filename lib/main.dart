import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';
import 'package:cluemap/shared/page_router.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:flutter/services.dart';
import 'package:cluemap/shared/l10n_provider.dart';
import 'shared/theme/light_theme.dart';
import 'shared/theme/dark_theme.dart';

import 'package:cluemap/features/agent/init_agent_chat.dart';

void main() async {
  // reset
  WidgetsFlutterBinding.ensureInitialized();
  // Set the status bar to overlay mode so the map displays under the status bar
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.edgeToEdge,
  );
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  await SystemChrome.setPreferredOrientations([
    // Disable landscape orientation
    DeviceOrientation.portraitUp,
  ]);
  // load env
  const flavor = String.fromEnvironment('FLAVOR', defaultValue: 'dev');
  final envFile =
      flavor == 'prod' ? 'assets/env/.env.prod' : 'assets/env/.env.dev';
  await dotenv.load(fileName: envFile);
  // Supabase
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );
  // Mapbox
  MapboxOptions.setAccessToken(dotenv.env['MAPBOX_PUBLIC_TOKEN']!);

  // Initialize ProviderContainer to run initialization logic outside of widget tree
  final container = ProviderContainer();
  // Initialize agent chat (Isar)
  await initializeAgentChat(container);

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const CluemapApp(),
    ),
  );
}

class CluemapApp extends ConsumerWidget {
  const CluemapApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      routerConfig: router,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      // Required for Japanese display
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
    );
  }
}
