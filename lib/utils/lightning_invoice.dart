// The bech32 data part never contains a '1', so the last '1' is the separator.
final _invoiceRegExp = RegExp(
  r'ln(?:bcrt|bc|tb)(?:([0-9]+)([munp]?))?1[02-9ac-hj-np-z]+',
);

/// Amount in sats of the first BOLT11 invoice in [text], or null if it has none.
int? parseInvoiceSats(String text) {
  final match = _invoiceRegExp.firstMatch(text);
  final amount = int.tryParse(match?.group(1) ?? '');
  if (amount == null) return null;

  return switch (match!.group(2)) {
    'm' => amount * 100000,
    'u' => amount * 100,
    'n' => amount ~/ 10,
    'p' => amount ~/ 10000,
    _ => amount * 100000000,
  };
}
