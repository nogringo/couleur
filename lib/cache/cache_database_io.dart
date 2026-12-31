import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';

Future<Database> openPlatformDatabase(String name) async {
  final directory = await getApplicationCacheDirectory();
  return databaseFactoryIo.openDatabase('${directory.path}/$name');
}
