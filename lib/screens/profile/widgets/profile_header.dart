import 'package:couleur/controllers/auth_controller.dart';
import 'package:couleur/l10n/app_localizations.dart';
import 'package:couleur/repository.dart';
import 'package:couleur/widgets/profile_picture.dart';
import 'package:material_ui/material_ui.dart';
import 'profile_banner.dart';

/// Banner, avatar and logout button, with the name resolved the way a message
/// author is, so a profileless account reads as its `Anon#uid` handle.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.pubkey});

  final String pubkey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FutureBuilder(
          future: Repository.to.loadMetadata(pubkey),
          builder: (context, snapshot) => Stack(
            children: [
              Column(
                children: [
                  ProfileBanner(pubkey: pubkey, url: snapshot.data?.banner),
                  const SizedBox(height: 8),
                  Visibility(
                    visible: AuthController.to.isLoggedIn,
                    maintainSize: true,
                    maintainAnimation: true,
                    maintainState: true,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          AuthController.to.logout();
                        },
                        icon: const Icon(Icons.logout),
                        label: Text(
                          AppLocalizations.of(context)?.logout ?? 'Logout',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
              Positioned(
                bottom: 0,
                left: 32,
                child: CircleAvatar(
                  radius: 48,
                  backgroundColor: theme.colorScheme.surface,
                  child: ProfilePicture(
                    pubkey: pubkey,
                    metadata: snapshot.data,
                    radius: 40,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ListenableBuilder(
          listenable: Listenable.merge([
            Repository.to.names,
            Repository.to.nip05s,
          ]),
          builder: (context, _) {
            final nip05 = Repository.to.nip05s.value[pubkey];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        Repository.to.displayNameOf(pubkey),
                        style: theme.textTheme.displaySmall,
                      ),
                    ),
                    if (nip05 != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Icon(
                          Icons.verified,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                  ],
                ),
                if (nip05 != null)
                  Text(nip05, style: TextStyle(color: theme.disabledColor)),
              ],
            );
          },
        ),
      ],
    );
  }
}
