import 'package:couleur/accounts/account_storage.dart';
import 'package:couleur/cache/nostr_cache.dart';
import 'package:couleur/cache/open_cache_store.dart';
import 'package:couleur/config.dart';
import 'package:couleur/controllers/auth_controller.dart';
import 'package:couleur/utils/platform_crypto.dart';
import 'package:dostr_core/dostr_core.dart';
import 'package:dostr_fetchers/dostr_fetchers.dart';
import 'package:dostr_nip05/dostr_nip05.dart';
import 'package:dostr_nip46/dostr_nip46.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:couleur/repository.dart';
import 'package:couleur/controllers/theme_controller.dart';
import 'package:couleur/routes.dart';
import 'package:couleur/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';
import 'package:system_theme/system_theme.dart';

bool get _isDesktop =>
    !kIsWeb &&
    switch (defaultTargetPlatform) {
      TargetPlatform.macOS ||
      TargetPlatform.windows ||
      TargetPlatform.linux => true,
      _ => false,
    };

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (_isDesktop) {
    await windowManager.ensureInitialized();
    await windowManager.setTitleBarStyle(TitleBarStyle.hidden);
  }

  await SystemTheme.accentColor.load();

  final box = await SharedPreferences.getInstance();

  final cache = NostrCache(await openCacheStore());
  await cache.prune();

  final relayManager = RelayManager(
    nostrTransportFactory: webSocketTransportFactory(),
    // the rooms subscription lasts as long as the app
    reconnectGiveUpAfter: null,
    unreachableRelayRetryAfter: relayRetryDelay,
  );
  final relayReqs = RelayReqs(
    relayManager: relayManager,
    eventVerifier: createEventVerifier(),
  );
  final relayPublishes = RelayPublishes(relayManager: relayManager);
  final nip65Fetcher = Nip65Fetcher(
    reqs: relayReqs,
    cache: cache,
    checks: cache,
  );

  AuthController.to = AuthController(
    storage: AccountStorage(
      relayReqs: relayReqs,
      relayPublishes: relayPublishes,
    ),
    bunkers: Bunkers(
      relayReqs: relayReqs,
      relayPublishes: relayPublishes,
      signerFactory: signerFactory,
    ),
    box: box,
  );
  await AuthController.to.restoreAccount();

  Repository.to = Repository(
    relayReqs: relayReqs,
    relayPublishes: relayPublishes,
    nip65Fetcher: nip65Fetcher,
    metadataFetcher: MetadataFetcher(
      reqs: relayReqs,
      nip65Fetcher: nip65Fetcher,
      cache: cache,
      checks: cache,
    ),
    nip05Resolver: Nip05Resolver(cache: cache),
    cache: cache,
    box: box,
  );
  ThemeController.to = ThemeController(box);

  Repository.to.listenRooms();

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SystemThemeBuilder(
      builder: (context, accent) {
        final supportAccentColor = defaultTargetPlatform.supportsAccentColor;
        Color accentColor = supportAccentColor ? accent.accent : Colors.teal;
        if (kIsWeb) accentColor = Colors.teal;

        ThemeData getTheme([Brightness? brightness]) {
          brightness = brightness ?? Brightness.light;

          final colorScheme = ColorScheme.fromSeed(
            seedColor: accentColor,
            brightness: brightness,
          );

          return ThemeData(
            colorScheme: colorScheme,
            brightness: brightness,
            useMaterial3: true,
          );
        }

        final app = ListenableBuilder(
          listenable: ThemeController.to,
          builder: (context, _) => MaterialApp(
            debugShowCheckedModeBanner: false,
            title: appTitle,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: getTheme(),
            darkTheme: getTheme(Brightness.dark),
            themeMode: ThemeController.to.themeMode,
            initialRoute: Routes.chat,
            routes: appRoutes,
          ),
        );

        if (_isDesktop) {
          return Directionality(
            textDirection: TextDirection.ltr,
            child: DragToResizeArea(child: app),
          );
        }

        return app;
      },
    );
  }
}
