import 'package:couleur/config.dart';
import 'package:couleur/controllers/auth_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:ndk/ndk.dart';
import 'package:couleur/repository.dart';
import 'package:couleur/controllers/theme_controller.dart';
import 'package:couleur/routes.dart';
import 'package:couleur/l10n/app_localizations.dart';
import 'package:ndk_flutter/l10n/app_localizations.dart' as ndk_flutter;
import 'package:ndk_flutter/ndk_flutter.dart';
import 'package:ndk_drift/ndk_drift.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';
import 'package:system_theme/system_theme.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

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

  final ndk = Ndk(
    NdkConfig(
      eventVerifier: NdkEventVerifier(),
      eventSignerFactory: NdkEventSignerFactory(),
      cache: await DriftCacheManager.create(),
      bootstrapRelays: [
        "wss://relay.primal.net",
        "wss://relay.damus.io",
        "wss://nos.lol",
        "wss://relay.snort.social",
        "wss://nostr21.com",
        "wss://offchain.pub",
      ],
    ),
  );

  final ndkFlutter = NdkFlutter(ndk: ndk);

  await ndkFlutter.restoreAccountsState();

  AuthController.to = AuthController(
    ndk: ndk,
    ndkFlutter: ndkFlutter,
    box: box,
  );
  await AuthController.to.ensureAccount();

  Repository.to = Repository(ndk: ndk, ndkFlutter: ndkFlutter, box: box);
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
            localizationsDelegates: [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              AppLocalizations.delegate,
              ndk_flutter.AppLocalizations.delegate,
            ],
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
