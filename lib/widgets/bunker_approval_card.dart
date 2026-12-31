import 'package:couleur/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens [url], the page where the user approves a request of their bunker.
class BunkerApprovalCard extends StatelessWidget {
  const BunkerApprovalCard({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: const Icon(Icons.info_outline),
        title: Text(l10n?.bunkerAuthentication ?? 'Bunker Authentication'),
        subtitle: Text(
          l10n?.tapToOpen(url) ?? 'Tap to open: $url',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        onTap: () => launchUrl(Uri.parse(url)),
      ),
    );
  }
}
