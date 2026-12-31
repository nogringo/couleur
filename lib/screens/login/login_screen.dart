import 'package:couleur/controllers/auth_controller.dart';
import 'package:couleur/l10n/app_localizations.dart';
import 'package:couleur/utils/platform_crypto.dart';
import 'package:dostr_core/dostr_core.dart';
import 'package:dostr_nip07/dostr_nip07.dart';
import 'package:dostr_nip19/dostr_nip19.dart';
import 'package:dostr_nip55/dostr_nip55.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'widgets/bunker_login.dart';
import 'widgets/login_section.dart';
import 'widgets/signer_button.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  void _login(BuildContext context, NostrSigner signer) {
    if (ModalRoute.isCurrentOf(context) != true) return;

    Navigator.of(context).pop();
    AuthController.to.login(signer);
  }

  Future<NostrSigner?> _connectExtension(Future<void> cancel) async {
    if (!Nip07Signer.isAvailable) {
      await launchUrl(
        Uri.parse(
          'https://chromewebstore.google.com/detail/nos2x/kpgefcfmnafjgpblomihpgmejjdanjjp',
        ),
      );
      return null;
    }
    return Nip07Signer.connect(cancel: cancel);
  }

  Future<NostrSigner?> _connectSignerApp(Future<void> _) async {
    const signerApp = Nip55SignerApp();
    if (!await signerApp.isAppInstalled()) {
      await launchUrl(Uri.parse('https://github.com/greenart7c3/Amber'));
      return null;
    }
    final login = await signerApp.login();
    return Nip55Signer(
      publicKey: login.pubkey,
      signerApp: Nip55SignerApp(package: login.package),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void login(NostrSigner signer) => _login(context, signer);

    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 500),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LoginSection(
                  title: l10n?.privateKey ?? 'Private Key (insecure)',
                  child: TextField(
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(hintText: 'nsec1...'),
                    onChanged: (text) {
                      final nsec = Nsec.tryDecode(text.trim());
                      if (nsec != null) {
                        login(signerFactory.create(nsec.privateKey));
                      }
                    },
                  ),
                ),
                if (kIsWeb)
                  LoginSection(
                    title: l10n?.browserExtension ?? 'Browser extension',
                    child: FutureBuilder(
                      future: Nip07Signer.waitForExtension(),
                      builder: (context, _) => SignerButton(
                        icon: Icons.extension_outlined,
                        label: Nip07Signer.isAvailable
                            ? l10n?.connect ?? 'Connect'
                            : l10n?.install ?? 'Install',
                        connect: _connectExtension,
                        onSigner: login,
                      ),
                    ),
                  ),
                LoginSection(
                  title: l10n?.bunker ?? 'Bunker',
                  child: BunkerLogin(onSigner: login),
                ),
                if (Nip55SignerApp.isSupported)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: SignerButton(
                      icon: Icons.key,
                      label:
                          l10n?.loginWithSignerApp ?? 'Login with signer app',
                      connect: _connectSignerApp,
                      onSigner: login,
                    ),
                  ),
                LoginSection(
                  title: l10n?.newToNostr ?? 'New to Nostr?',
                  child: FilledButton(
                    onPressed: () => launchUrl(Uri.parse('https://nstart.me/')),
                    child: Text(l10n?.getStarted ?? 'Get Started'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
