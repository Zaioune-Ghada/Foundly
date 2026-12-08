import 'package:flutter_web_plugins/url_strategy.dart';

/// Removes the `#` from web URLs so QR links look like
/// `https://foundly-mobile.web.app/t/TAG-...` and can be opened directly.
void configureUrlStrategy() => usePathUrlStrategy();
