import 'dart:async';

import 'package:dostr_core/dostr_core.dart';
import 'package:material_ui/material_ui.dart';

/// Gives [onSigner] the signer that [connect] gets, disabled meanwhile.
class SignerButton extends StatefulWidget {
  const SignerButton({
    super.key,
    required this.icon,
    required this.label,
    required this.connect,
    required this.onSigner,
  });

  final IconData icon;
  final String label;

  /// Its `cancel` completes once this button is gone.
  final Future<NostrSigner?> Function(Future<void> cancel) connect;
  final ValueChanged<NostrSigner> onSigner;

  @override
  State<SignerButton> createState() => _SignerButtonState();
}

class _SignerButtonState extends State<SignerButton> {
  final _disposed = Completer<void>();
  bool _isConnecting = false;

  @override
  void dispose() {
    _disposed.complete();
    super.dispose();
  }

  Future<void> _connect() async {
    setState(() => _isConnecting = true);
    try {
      final signer = await widget.connect(_disposed.future);
      if (signer != null && mounted) widget.onSigner(signer);
    } on SignerRequestException {
      // the user refused, or closed the signer: they can try again
    } finally {
      if (mounted) setState(() => _isConnecting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: _isConnecting ? null : _connect,
      icon: Icon(widget.icon),
      label: Text(widget.label),
    );
  }
}
