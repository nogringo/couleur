enum CacheTable { events, checks, nip05s }

/// Keeps strings by key, in the tables of [CacheTable].
abstract interface class CacheStore {
  Future<String?> read(CacheTable table, String key);

  Future<Map<String, String>> readAll(CacheTable table);

  Future<void> write(CacheTable table, String key, String value);

  Future<void> delete(CacheTable table, Iterable<String> keys);
}

class MemoryCacheStore implements CacheStore {
  final _tables = {
    for (final table in CacheTable.values) table: <String, String>{},
  };

  @override
  Future<String?> read(CacheTable table, String key) async =>
      _tables[table]![key];

  @override
  Future<Map<String, String>> readAll(CacheTable table) async => {
    ..._tables[table]!,
  };

  @override
  Future<void> write(CacheTable table, String key, String value) async =>
      _tables[table]![key] = value;

  @override
  Future<void> delete(CacheTable table, Iterable<String> keys) async =>
      keys.forEach(_tables[table]!.remove);
}
