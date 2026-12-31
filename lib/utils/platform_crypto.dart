import 'package:dostr_bip340/dostr_bip340.dart';
import 'package:dostr_core/dostr_core.dart';
import 'package:dostr_noble/dostr_noble.dart';
import 'package:flutter/foundation.dart';

const LocalSignerFactory signerFactory = kIsWeb
    ? WebSignerFactory()
    : Bip340SignerFactory();

EventVerifier createEventVerifier() =>
    kIsWeb ? const WebEventVerifier() : Bip340EventVerifier();
