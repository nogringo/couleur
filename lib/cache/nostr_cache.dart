import 'package:dostr_core/dostr_core.dart'
    show EventKindClassification, Nip01Event;
import 'package:dostr_fetchers/dostr_fetchers.dart';
import 'package:dostr_nip05/dostr_nip05.dart';
import 'package:sembast/sembast.dart';

/// Keeps the profiles, relay lists and NIP-05 answers across restarts.
class NostrCache
    implements ReplaceableEventCache, LookupCheckStore, Nip05Cache {
  NostrCache(this._database);

  static const maxAge = Duration(days: 30);

  final Database _database;
  final _events = stringMapStoreFactory.store('events');
  final _checks = stringMapStoreFactory.store('checks');
  final _nip05s = stringMapStoreFactory.store('nip05s');

  static String _key(int kind, String pubkey, String? dTag) =>
      '$kind:$pubkey:${dTag ?? ''}';

  /// Drops what was not looked up for [maxAge]: sembast holds the whole
  /// database in memory.
  Future<void> prune() async {
    final oldest = DateTime.now().subtract(maxAge).millisecondsSinceEpoch;
    await _database.transaction((transaction) async {
      final stale = await _checks.findKeys(
        transaction,
        finder: Finder(filter: Filter.lessThan('checkedAt', oldest)),
      );
      await _events.records(stale).delete(transaction);
      await _checks.records(stale).delete(transaction);
      await _nip05s.delete(
        transaction,
        finder: Finder(filter: Filter.lessThan('fetched_at', oldest)),
      );
    });
  }

  @override
  Future<Nip01Event?> load({
    required int kind,
    required String pubkey,
    String? dTag,
  }) async {
    final json = await _events.record(_key(kind, pubkey, dTag)).get(_database);
    return json == null ? null : Nip01Event.fromJson(json);
  }

  @override
  Future<void> save(Nip01Event event) async {
    final dTag = EventKindClassification.isAddressableKind(event.kind)
        ? event.dTag
        : null;
    await _events
        .record(_key(event.kind, event.pubkey, dTag))
        .put(_database, event.toJson());
  }

  @override
  Future<LookupCheck?> read({
    required int kind,
    required String pubkey,
    String? dTag,
  }) async {
    final map = await _checks.record(_key(kind, pubkey, dTag)).get(_database);
    return map == null ? null : LookupCheck.fromMap(map);
  }

  @override
  Future<void> write(LookupCheck check) async {
    await _checks
        .record(_key(check.kind, check.pubkey, check.dTag))
        .put(_database, check.toMap());
  }

  @override
  Future<Nip05Record?> loadNip05(String identifier) async {
    final json = await _nip05s.record(identifier).get(_database);
    return json == null ? null : Nip05Record.fromJson(json);
  }

  @override
  Future<void> saveNip05(Nip05Record record) async {
    await _nip05s.record(record.identifier).put(_database, record.toJson());
  }
}
