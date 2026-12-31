import 'dart:convert';

import 'package:dostr_core/dostr_core.dart';

/// The profile a `kind:0` event carries. A field that is blank or not a string
/// reads as null.
class Metadata {
  const Metadata({
    required this.pubkey,
    this.name,
    this.picture,
    this.banner,
    this.nip05,
  });

  factory Metadata.fromEvent(Nip01Event event) {
    final content = _parseContent(event.content);
    String? field(String key) => switch (content[key]) {
      final String value when value.trim().isNotEmpty => value.trim(),
      _ => null,
    };

    return Metadata(
      pubkey: event.pubkey,
      name: field('display_name') ?? field('name'),
      picture: field('picture'),
      banner: field('banner'),
      nip05: field('nip05'),
    );
  }

  final String pubkey;

  /// `display_name`, or else `name`
  final String? name;
  final String? picture;
  final String? banner;
  final String? nip05;

  /// [nip05] in lowercase, without the `_` of a root identifier.
  String? get cleanNip05 =>
      nip05?.toLowerCase().replaceFirst(RegExp('^_@'), '@');

  static Map<String, dynamic> _parseContent(String content) {
    try {
      return switch (jsonDecode(content)) {
        final Map<String, dynamic> json => json,
        _ => const {},
      };
    } on FormatException {
      return const {};
    }
  }
}
