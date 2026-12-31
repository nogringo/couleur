import 'package:sembast/sembast_memory.dart';

import 'cache_database_io.dart'
    if (dart.library.js_interop) 'cache_database_web.dart';

const _name = 'nostr_cache.db';

/// Falls back to memory, since the app works without a persistent cache.
Future<Database> openCacheDatabase() async {
  try {
    return await openPlatformDatabase(_name);
  } catch (_) {
    return newDatabaseFactoryMemory().openDatabase(_name);
  }
}
