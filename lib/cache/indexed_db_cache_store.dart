import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'cache_store.dart';

Future<CacheStore> openPlatformCacheStore() =>
    IndexedDbCacheStore.open('nostr_cache');

class IndexedDbCacheStore implements CacheStore {
  IndexedDbCacheStore._(this._database);

  static Future<IndexedDbCacheStore> open(String name) async {
    // the version to bump when [CacheTable] gets a value
    final request = web.window.indexedDB.open(name, 1);
    request.onupgradeneeded = ((web.Event _) {
      final database = request.result as web.IDBDatabase;
      for (final table in CacheTable.values) {
        if (!database.objectStoreNames.contains(table.name)) {
          database.createObjectStore(table.name);
        }
      }
    }).toJS;
    return IndexedDbCacheStore._(await _result(request) as web.IDBDatabase);
  }

  final web.IDBDatabase _database;

  @override
  Future<String?> read(CacheTable table, String key) async {
    final value = await _result(_objectStore(table).get(key.toJS));
    return (value as JSString?)?.toDart;
  }

  @override
  Future<Map<String, String>> readAll(CacheTable table) async {
    final store = _objectStore(table);
    final [keys, values] = await Future.wait([
      _result(store.getAllKeys()),
      _result(store.getAll()),
    ]);
    return Map.fromIterables(_strings(keys), _strings(values));
  }

  @override
  Future<void> write(CacheTable table, String key, String value) {
    final transaction = _database.transaction(table.name.toJS, 'readwrite');
    transaction.objectStore(table.name).put(value.toJS, key.toJS);
    return _completion(transaction);
  }

  @override
  Future<void> delete(CacheTable table, Iterable<String> keys) {
    final transaction = _database.transaction(table.name.toJS, 'readwrite');
    final store = transaction.objectStore(table.name);
    for (final key in keys) {
      store.delete(key.toJS);
    }
    return _completion(transaction);
  }

  web.IDBObjectStore _objectStore(CacheTable table) =>
      _database.transaction(table.name.toJS).objectStore(table.name);

  static Iterable<String> _strings(JSAny? array) =>
      (array as JSArray<JSString>).toDart.map((string) => string.toDart);

  static Future<JSAny?> _result(web.IDBRequest request) {
    final completer = Completer<JSAny?>();
    request.onsuccess = ((web.Event _) => completer.complete(
      request.result,
    )).toJS;
    request.onerror = ((web.Event _) => completer.completeError(
      StateError('IndexedDB: ${request.error?.message}'),
    )).toJS;
    return completer.future;
  }

  static Future<void> _completion(web.IDBTransaction transaction) {
    final completer = Completer<void>();
    transaction.oncomplete = ((web.Event _) => completer.complete()).toJS;
    // a failed request aborts its transaction too
    transaction.onabort = ((web.Event _) => completer.completeError(
      StateError('IndexedDB: ${transaction.error?.message}'),
    )).toJS;
    return completer.future;
  }
}
