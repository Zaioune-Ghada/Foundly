import 'package:sembast/sembast.dart';

/// Opens the on-device cache database. Implemented per platform so the same
/// code works on Android/iOS/desktop (dart:io) and web (IndexedDB).
Future<Database> openLocalDatabase();
