import 'dart:convert';

import 'package:couleur/utils/platform_crypto.dart';
import 'package:dostr_bip340/dostr_bip340.dart';
import 'package:dostr_core/dostr_core.dart';
import 'package:dostr_nip07/dostr_nip07.dart';
import 'package:dostr_nip46/dostr_nip46.dart';
import 'package:dostr_nip55/dostr_nip55.dart';
import 'package:dostr_noble/dostr_noble.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps the account of the app under the key and in the format of
/// ndk_flutter, which did it before, so that its users stay logged in.
class AccountStorage {
  AccountStorage({required this.relayReqs, required this.relayPublishes});

  static const _key = kDebugMode
      ? 'dev_ndk_flutter_accounts'
      : 'ndk_flutter_accounts';
  static const _storage = FlutterSecureStorage();

  final RelayReqs relayReqs;
  final RelayPublishes relayPublishes;

  Future<void> write(NostrSigner account) {
    final (kind, seed) = switch (account) {
      Nip07Signer() => ('nip07', null),
      Nip55Signer(:final signerApp) => ('nip55', signerApp.package),
      Nip46Signer(:final connection) => ('bunker', jsonEncode(connection)),
      Bip340Signer(:final privateKey) ||
      WebSigner(:final privateKey) => ('privkey', privateKey),
      _ => throw ArgumentError.value(account, 'account'),
    };

    return _storage.write(
      key: _key,
      value: jsonEncode({
        'loggedAccount': account.publicKey,
        'accounts': [
          {'kind': kind, 'pubkey': account.publicKey, 'signerSeed': seed},
        ],
      }),
    );
  }

  /// Null when there is no account, or one that cannot be read back.
  Future<NostrSigner?> read() async {
    final saved = await _storage.read(key: _key);
    if (saved == null) return null;

    if (jsonDecode(saved) case {
      'loggedAccount': final String pubkey,
      'accounts': final List<dynamic> accounts,
    }) {
      for (final account in accounts) {
        if (account['pubkey'] != pubkey) continue;
        try {
          return _signer(account['kind'], pubkey, account['signerSeed']);
        } on FormatException {
          return null;
        }
      }
    }
    return null;
  }

  NostrSigner? _signer(String kind, String pubkey, String? seed) => switch ((
    kind,
    seed,
  )) {
    ('privkey', final String privateKey) => signerFactory.create(privateKey),
    ('nip07', _) => Nip07Signer(publicKey: pubkey),
    // `amber` is what NIP-55 accounts were saved as before
    ('nip55' || 'amber', final package) => Nip55Signer(
      publicKey: pubkey,
      signerApp: Nip55SignerApp(package: package),
    ),
    ('bunker', final String connection) => Nip46Signer(
      connection: BunkerConnection.fromJson(jsonDecode(connection)),
      publicKey: pubkey,
      relayReqs: relayReqs,
      relayPublishes: relayPublishes,
      signerFactory: signerFactory,
    ),
    _ => null,
  };
}
