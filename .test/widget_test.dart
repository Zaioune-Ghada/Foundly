import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foundly/core/l10n/app_localizations.dart';
import 'package:foundly/core/l10n/app_strings.dart';
import 'package:foundly/core/utils/validators.dart';

void main() {
  test('Validators verify email and password rules', () {
    expect(Validators.email('maria@ensia.edu.dz'), isNull);
    expect(Validators.email('invalid-email'), isNotNull);
    expect(Validators.password('1234567'), isNotNull);
    expect(Validators.password('12345678'), isNull);
  });

  testWidgets('arb strings resolve for every supported language', (
    tester,
  ) async {
    Future<String> taglineFor(Locale locale) async {
      late String resolved;
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Builder(
            builder: (context) {
              S.bind(AppLocalizations.of(context));
              resolved = S.t('tagline');
              return Text(resolved);
            },
          ),
        ),
      );
      await tester.pump();
      return resolved;
    }

    expect(await taglineFor(const Locale('en')), 'Scan. Report. Reunite.');
    expect(
      await taglineFor(const Locale('fr')),
      'Scannez. Signalez. Retrouvez.',
    );
    expect(await taglineFor(const Locale('ar')), 'امسح. بلّغ. استعد.');
  });
}
