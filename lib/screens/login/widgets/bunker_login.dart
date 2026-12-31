import 'dart:async';

import 'package:couleur/controllers/auth_controller.dart';
import 'package:couleur/l10n/app_localizations.dart';
import 'package:dostr_core/dostr_core.dart';
import 'package:dostr_nip46/dostr_nip46.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class BunkerLogin extends StatefulWidget {
  const BunkerLogin({super.key, required this.onSigner});

  final ValueChanged<NostrSigner> onSigner;

  @override
  State<BunkerLogin> createState() => _BunkerLoginState();
}

class _BunkerLoginState extends State<BunkerLogin> {
  final _urlController = TextEditingController();
  final _disposed = Completer<void>();
  bool _isConnecting = false;
  bool _hasFailed = false;
  String? _authUrl;

  String get _url => _urlController.text.trim();

  bool get _isValidUrl {
    try {
      final uri = Uri.parse(_url);
      return uri.scheme == 'bunker' &&
          RegExp(r'^[0-9a-f]{64}$').hasMatch(uri.host) &&
          (uri.queryParametersAll['relay'] ?? const []).any(
            (relay) => RelayUrl.tryParse(relay) != null,
          );
    } on FormatException {
      return false;
    }
  }

  @override
  void dispose() {
    _disposed.complete();
    _urlController.dispose();
    super.dispose();
  }

  void _showAuthUrl(String url) {
    if (mounted) setState(() => _authUrl = url);
  }

  Future<void> _connect() async {
    setState(() {
      _isConnecting = true;
      _hasFailed = false;
    });
    final bunkers = AuthController.to.bunkers;
    try {
      final signer = await bunkers.createSigner(
        await bunkers.connectWithBunkerUrl(
          _url,
          authCallback: _showAuthUrl,
          cancel: _disposed.future,
        ),
        authCallback: _showAuthUrl,
        cancel: _disposed.future,
      );
      if (mounted) widget.onSigner(signer);
    } on SignerRequestException {
      _hasFailed = true;
    } on BunkerConnectCancelledException {
      return;
    } finally {
      if (mounted) {
        setState(() {
          _isConnecting = false;
          _authUrl = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final authUrl = _authUrl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _urlController,
          enabled: !_isConnecting,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(
            hintText: 'bunker://',
            errorText: _hasFailed
                ? l10n?.unableToConnect ?? 'Unable to connect'
                : null,
          ),
          onChanged: (_) => setState(() => _hasFailed = false),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: _isValidUrl && !_isConnecting ? _connect : null,
          child: _isConnecting
              ? const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n?.connect ?? 'Connect'),
        ),
        if (authUrl != null)
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(
                l10n?.bunkerAuthentication ?? 'Bunker Authentication',
              ),
              subtitle: Text(
                l10n?.tapToOpen(authUrl) ?? 'Tap to open: $authUrl',
              ),
              onTap: () => launchUrl(Uri.parse(authUrl)),
            ),
          ),
      ],
    );
  }
}
