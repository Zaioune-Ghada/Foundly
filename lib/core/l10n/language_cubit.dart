import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../db/local_db.dart';

class LanguageState {
  const LanguageState(this.locale);

  final Locale locale;

  String get code => locale.languageCode;
  bool get isRtl => code == 'ar';
}

class LanguageCubit extends Cubit<LanguageState> {
  LanguageCubit() : super(LanguageState(_deviceLocale())) {
    _restore();
  }

  static final LanguageCubit instance = LanguageCubit();

  static const List<String> supported = <String>['en', 'fr', 'ar'];

  static const String _key = 'language';

  bool _touched = false;

  static Locale _deviceLocale() {
    for (final locale in WidgetsBinding.instance.platformDispatcher.locales) {
      if (supported.contains(locale.languageCode)) {
        return Locale(locale.languageCode);
      }
    }
    return const Locale('en');
  }

  Future<void> _restore() async {
    final saved = await LocalDb.instance.readOne(LocalStores.settings, _key);
    final code = saved?.data['code'];
    if (_touched || isClosed) return;
    if (code is String && supported.contains(code) && code != state.code) {
      emit(LanguageState(Locale(code)));
    }
  }

  void select(String languageCode) {
    if (!supported.contains(languageCode) || state.code == languageCode) {
      return;
    }
    _touched = true;
    emit(LanguageState(Locale(languageCode)));
    LocalDb.instance.put(LocalStores.settings, _key, {'code': languageCode});
  }
}
