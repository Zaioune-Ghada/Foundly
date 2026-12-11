import 'client_info_model.dart';
import 'client_info_stub.dart'
    if (dart.library.js_interop) 'client_info_web.dart' as impl;

ClientInfo collectClientInfo() => impl.collectClientInfo();
