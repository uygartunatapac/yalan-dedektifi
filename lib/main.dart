import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_theme.dart';
import 'l10n/app_localizations.dart';
import 'views/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppTheme.navyBlack,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(
    const ProviderScope(
      child: YalanDedektifiApp(),
    ),
  );
}

class YalanDedektifiApp extends StatelessWidget {
  const YalanDedektifiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      darkTheme: AppTheme.interrogationTheme,
      themeMode: ThemeMode.dark,

      // ─── Çoklu Dil (Localization) ───
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,

      // Sistem dili 'tr' ise Türkçe, değilse her zaman İngilizce
      localeListResolutionCallback: (locales, supportedLocales) {
        if (locales != null) {
          for (final locale in locales) {
            if (locale.languageCode == 'tr') {
              return const Locale('tr');
            }
          }
        }
        // Varsayılan dil: İngilizce
        return const Locale('en');
      },

      home: const SplashScreen(),
    );
  }
}
