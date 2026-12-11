import 'package:flutter/foundation.dart';

import 'client_info_model.dart';

ClientInfo collectClientInfo() {
  final views = PlatformDispatcher.instance.views;
  final view = views.isEmpty ? null : views.first;
  final screen = view == null
      ? ''
      : '${(view.physicalSize.width / view.devicePixelRatio).round()}×'
            '${(view.physicalSize.height / view.devicePixelRatio).round()}';

  return ClientInfo(os: _os(), screen: screen);
}

String _os() {
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      return 'Android';
    case TargetPlatform.iOS:
      return 'iOS';
    case TargetPlatform.macOS:
      return 'macOS';
    case TargetPlatform.windows:
      return 'Windows';
    case TargetPlatform.linux:
      return 'Linux';
    case TargetPlatform.fuchsia:
      return 'Fuchsia';
  }
}
