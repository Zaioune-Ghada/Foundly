import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/routes/app_routes.dart';
import 'core/services/locale_service.dart';
import 'core/services/push_service.dart';
import 'core/theme/app_theme.dart';

class FoundlyApp extends StatelessWidget {
  const FoundlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleService.instance,
      builder: (context, _) {
        final locale = LocaleService.instance.locale;
        return MaterialApp.router(
          title: 'Foundly',
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: PushService.instance.messengerKey,
          locale: locale,
          supportedLocales: const [Locale('en'), Locale('fr'), Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: foundlyTheme(locale),
          routerConfig: AppRoutes.router,
        );
      },
    );
  }
}
