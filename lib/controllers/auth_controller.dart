import 'dart:async';

import 'package:couleur/accounts/account_storage.dart';
import 'package:couleur/utils/platform_crypto.dart';
import 'package:dostr_core/dostr_core.dart';
import 'package:dostr_nip46/dostr_nip46.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const anonymousPubkeyKey = 'anonymousPubkey';

/// Holds the only account of the app, and notifies when it changes.
class AuthController extends ChangeNotifier {
  AuthController({
    required this.storage,
    required this.bunkers,
    required this.box,
  });

  static late final AuthController to;

  final AccountStorage storage;
  final Bunkers bunkers;
  final SharedPreferences box;

  late NostrSigner _account;

  NostrSigner get account => _account;

  /// False on the anonymous account.
  bool get isLoggedIn => account.publicKey != box.getString(anonymousPubkeyKey);

  Future<void> restoreAccount() async {
    _account = await storage.read() ?? await _createAnonymousAccount();
  }

  Future<void> login(NostrSigner account) async {
    await storage.write(account);
    await box.remove(anonymousPubkeyKey);
    _replaceAccount(account);
  }

  Future<void> logout() async =>
      _replaceAccount(await _createAnonymousAccount());

  /// Everyone gets a signing key on arrival, so chatting needs no login.
  Future<NostrSigner> _createAnonymousAccount() async {
    final account = signerFactory.createWithNewKeyPair();
    await box.setString(anonymousPubkeyKey, account.publicKey);
    await storage.write(account);
    return account;
  }

  void _replaceAccount(NostrSigner account) {
    final previous = _account;
    _account = account;
    notifyListeners();

    unawaited(previous is Nip46Signer ? previous.logout() : previous.dispose());
  }
}
