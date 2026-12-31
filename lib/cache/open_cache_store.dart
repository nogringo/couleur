import 'cache_store.dart';
import 'sqlite_cache_store.dart'
    if (dart.library.js_interop) 'indexed_db_cache_store.dart';

/// Falls back to memory, since the app works without a persistent cache.
Future<CacheStore> openCacheStore() async {
  try {
    return await openPlatformCacheStore();
  } catch (_) {
    return MemoryCacheStore();
  }
}
