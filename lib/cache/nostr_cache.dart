import 'dart:convert';

import 'package:dostr_core/dostr_core.dart'
    show EventKindClassification, Nip01Event;
import 'package:dostr_fetchers/dostr_fetchers.dart';
import 'package:dostr_nip05/dostr_nip05.dart';

import 'cache_store.dart';

/// Keeps the profiles, relay lists and NIP-05 answers across restarts.
class NostrCache
    implements ReplaceableEventCache, LookupCheckStore, Nip05Cache {
  NostrCache(this._store);

  static const maxAge = Duration(days: 30);

  final CacheStore _store;

  static String _key(int kind, String pubkey, String? dTag) =>
      '$kind:$pubkey:${dTag ?? ''}';

  /// Drops what was not looked up for [maxAge].
  Future<void> prune() async {
    final oldest = DateTime.now().subtract(maxAge);

    final checks = await _store.readAll(CacheTable.checks);
    final staleChecks = [
      for (final MapEntry(:key, :value) in checks.entries)
        if (LookupCheck.fromMap(jsonDecode(value)).checkedAt.isBefore(oldest))
          key,
    ];
    await _store.delete(CacheTable.events, staleChecks);
    await _store.delete(CacheTable.checks, staleChecks);

    final nip05s = await _store.readAll(CacheTable.nip05s);
    await _store.delete(CacheTable.nip05s, [
      for (final MapEntry(:key, :value) in nip05s.entries)
        if (Nip05Record.fromJson(jsonDecode(value)).fetchedAt.isBefore(oldest))
          key,
    ]);
  }

  @override
  Future<Nip01Event?> load({
    required int kind,
    required String pubkey,
    String? dTag,
  }) async {
    final json = await _store.read(CacheTable.events, _key(kind, pubkey, dTag));
    return json == null ? null : Nip01Event.fromJson(jsonDecode(json));
  }

  @override
  Future<void> save(Nip01Event event) async {
    final dTag = EventKindClassification.isAddressableKind(event.kind)
        ? event.dTag
        : null;
    await _store.write(
      CacheTable.events,
      _key(event.kind, event.pubkey, dTag),
      jsonEncode(event.toJson()),
    );
  }

  @override
  Future<LookupCheck?> read({
    required int kind,
    required String pubkey,
    String? dTag,
  }) async {
    final json = await _store.read(CacheTable.checks, _key(kind, pubkey, dTag));
    return json == null ? null : LookupCheck.fromMap(jsonDecode(json));
  }

  @override
  Future<void> write(LookupCheck check) async {
    await _store.write(
      CacheTable.checks,
      _key(check.kind, check.pubkey, check.dTag),
      jsonEncode(check.toMap()),
    );
  }

  @override
  Future<Nip05Record?> loadNip05(String identifier) async {
    final json = await _store.read(CacheTable.nip05s, identifier);
    return json == null ? null : Nip05Record.fromJson(jsonDecode(json));
  }

  @override
  Future<void> saveNip05(Nip05Record record) async {
    await _store.write(
      CacheTable.nip05s,
      record.identifier,
      jsonEncode(record.toJson()),
    );
  }
}
