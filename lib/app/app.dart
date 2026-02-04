import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/config/router_config.dart';
import '../core/theme/app_theme.dart';
import 'flavors.dart';

/// Widget principal de AmbuTrack Mobile
///
/// Configura el tema, router y localización de la aplicación.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: F.title,
      debugShowCheckedModeBanner: F.isDev,

      // Configuración de localización (español)
      locale: const Locale('es', 'ES'),
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const <Locale>[
        Locale('es', 'ES'),
        Locale('en', 'US'),
      ],

      // Tema personalizado AmbuTrack
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,

      // Router con GoRouter
      routerConfig: appRouter,
    );
  }
}
