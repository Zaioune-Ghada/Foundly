import 'package:sembast/sembast.dart';
import 'package:sembast_web/sembast_web.dart';

Future<Database> openLocalDatabase() async {
  return databaseFactoryWeb.openDatabase('foundly_cache.db');
}
