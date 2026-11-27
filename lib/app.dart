import 'package:flutter/material.dart';
import 'core/routes/app_routes.dart';
import 'core/services/locale_service.dart';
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
          locale: locale,
          theme: foundlyTheme(locale),
          routerConfig: AppRoutes.router,
        );
      },
    );
  }
}
