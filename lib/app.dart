import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/l10n/app_localizations.dart';
import 'core/l10n/app_strings.dart';
import 'core/l10n/language_cubit.dart';
import 'core/routes/app_routes.dart';
import 'core/services/push_service.dart';
import 'core/theme/app_theme.dart';

class FoundlyApp extends StatelessWidget {
  const FoundlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LanguageCubit, LanguageState>(
      bloc: LanguageCubit.instance,
      builder: (context, state) {
        final locale = state.locale;
        return MaterialApp.router(
          title: 'Foundly',
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: PushService.instance.messengerKey,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: foundlyTheme(locale),
          routerConfig: AppRoutes.router,
          builder: (context, child) {
            S.bind(AppLocalizations.of(context));
            return KeyedSubtree(
              key: ValueKey(
                'locale-${Localizations.localeOf(context).languageCode}',
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
        );
      },
    );
  }
}
