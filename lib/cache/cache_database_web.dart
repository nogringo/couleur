import 'package:sembast_web/sembast_web.dart';

Future<Database> openPlatformDatabase(String name) =>
    databaseFactoryWeb.openDatabase(name);
