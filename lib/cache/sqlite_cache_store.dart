import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import 'cache_store.dart';

Future<CacheStore> openPlatformCacheStore() async {
  final directory = await getApplicationCacheDirectory();
  return SqliteCacheStore(sqlite3.open('${directory.path}/nostr_cache.sqlite'));
}

class SqliteCacheStore implements CacheStore {
  SqliteCacheStore(this._database) {
    // another window of the app may be writing
    _database.execute('PRAGMA busy_timeout = 1000');
    _database.execute('PRAGMA journal_mode = WAL');
    // spares the UI isolate a disk sync per write
    _database.execute('PRAGMA synchronous = NORMAL');
    _database.execute('''
      CREATE TABLE IF NOT EXISTS records (
        tbl TEXT NOT NULL,
        key TEXT NOT NULL,
        value TEXT NOT NULL,
        PRIMARY KEY (tbl, key)
      ) STRICT, WITHOUT ROWID
    ''');
  }

  final Database _database;

  late final _read = _database.prepare(
    'SELECT value FROM records WHERE tbl = ? AND key = ?',
  );
  late final _write = _database.prepare(
    'INSERT OR REPLACE INTO records (tbl, key, value) VALUES (?, ?, ?)',
  );

  @override
  Future<String?> read(CacheTable table, String key) async =>
      _read.select([table.name, key]).firstOrNull?['value'] as String?;

  @override
  Future<Map<String, String>> readAll(CacheTable table) async => {
    for (final row in _database.select(
      'SELECT key, value FROM records WHERE tbl = ?',
      [table.name],
    ))
      row['key'] as String: row['value'] as String,
  };

  @override
  Future<void> write(CacheTable table, String key, String value) async =>
      _write.execute([table.name, key, value]);

  @override
  Future<void> delete(CacheTable table, Iterable<String> keys) async {
    _database.execute('BEGIN IMMEDIATE');
    try {
      for (final key in keys) {
        _database.execute('DELETE FROM records WHERE tbl = ? AND key = ?', [
          table.name,
          key,
        ]);
      }
      _database.execute('COMMIT');
    } catch (_) {
      _database.execute('ROLLBACK');
      rethrow;
    }
  }
}
