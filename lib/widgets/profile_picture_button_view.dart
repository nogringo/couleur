import 'package:couleur/controllers/auth_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:couleur/repository.dart';
import 'package:couleur/routes.dart';
import 'package:couleur/widgets/profile_picture.dart';

class ProfilePictureButtonView extends StatelessWidget {
  const ProfilePictureButtonView({super.key});

  @override
  Widget build(BuildContext context) {
    final pubkey = AuthController.to.account.publicKey;

    return GestureDetector(
      onTap: () {
        Navigator.of(context).pushNamed(Routes.profile);
      },
      child: FutureBuilder(
        key: ValueKey(pubkey),
        future: Repository.to.loadMetadata(pubkey),
        builder: (context, snapshot) =>
            ProfilePicture(pubkey: pubkey, metadata: snapshot.data),
      ),
    );
  }
}
