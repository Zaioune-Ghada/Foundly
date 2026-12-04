import 'package:flutter/material.dart';
import 'app.dart';
import 'core/services/firebase_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseBootstrap.ensure();
  runApp(const FoundlyApp());
}
