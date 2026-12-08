import 'url_strategy_stub.dart'
    if (dart.library.js_interop) 'url_strategy_web.dart'
    as impl;

/// Must run before `runApp` on web so deep links resolve from the real path.
void configureUrlStrategy() => impl.configureUrlStrategy();
