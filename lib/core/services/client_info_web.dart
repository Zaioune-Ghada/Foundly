import 'package:web/web.dart' as web;

import 'client_info_model.dart';

ClientInfo collectClientInfo() {
  final userAgent = web.window.navigator.userAgent;
  return ClientInfo(
    browser: _browser(userAgent),
    os: _os(userAgent),
    screen: '${web.window.screen.width}×${web.window.screen.height}',
    userAgent: userAgent,
  );
}

String _browser(String ua) {
  if (ua.contains('Edg/')) return 'Edge';
  if (ua.contains('OPR/')) return 'Opera';
  if (ua.contains('Chrome/')) return 'Chrome';
  if (ua.contains('Firefox/')) return 'Firefox';
  if (ua.contains('Safari/')) return 'Safari';
  return 'Browser';
}

String _os(String ua) {
  if (ua.contains('Android')) return 'Android';
  if (ua.contains('iPhone') || ua.contains('iPad')) return 'iOS';
  if (ua.contains('Windows')) return 'Windows';
  if (ua.contains('Mac OS X')) return 'macOS';
  if (ua.contains('Linux')) return 'Linux';
  return '';
}
