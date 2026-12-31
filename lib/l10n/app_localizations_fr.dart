// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get login => 'Se connecter';

  @override
  String get message => 'Message';

  @override
  String get viewProfile => 'Voir le profil';

  @override
  String get mention => 'Mentionner';

  @override
  String get muteUser => 'Rendre muet l\'utilisateur';

  @override
  String get cashuToken => 'Jeton Cashu';

  @override
  String get lightningInvoice => 'Facture Lightning';

  @override
  String lightningInvoiceWithAmount(String amount) {
    return 'Facture Lightning : $amount sats';
  }

  @override
  String get addRoom => 'Ajouter une salle';

  @override
  String get enterRoomName => 'Entrez le nom de la salle';

  @override
  String get cancel => 'Annuler';

  @override
  String get join => 'Rejoindre';

  @override
  String get themeMode => 'Mode thème';

  @override
  String roomPrefix(String room) {
    return '#$room';
  }

  @override
  String get proofOfWorkFilter => 'Filtre de Preuve de Travail';

  @override
  String minimumDifficulty(int difficulty) {
    return 'Difficulté minimale : $difficulty bits';
  }

  @override
  String get powFilterHint => '0 = Aucun filtre, 16-20 = Modéré, 24+ = Élevé';

  @override
  String letOthersKnow(String appName) {
    return 'Informer les autres que j\'utilise $appName';
  }

  @override
  String get sourceCode => 'Code Source';

  @override
  String get viewOnGitHub => 'Voir sur GitHub';

  @override
  String get supportAndContact => 'Support et Contact';

  @override
  String get donateOrGetInTouch => 'Faire un don ou prendre contact via Nostr';

  @override
  String get roomName => 'Nom de la Salle';

  @override
  String get starred => 'Favoris';

  @override
  String get popular => 'Populaire';

  @override
  String get system => 'Système';

  @override
  String get light => 'Clair';

  @override
  String get dark => 'Sombre';

  @override
  String get yesterday => 'Hier';

  @override
  String sentFrom(String clientName) {
    return 'envoyé depuis $clientName';
  }

  @override
  String get privacy => 'Confidentialité';

  @override
  String get about => 'À propos';

  @override
  String get privateKey => 'Clé privée (non sécurisé)';

  @override
  String get browserExtension => 'Extension de navigateur';

  @override
  String get connect => 'Se connecter';

  @override
  String get install => 'Installer';

  @override
  String get bunker => 'Bunker';

  @override
  String get bunkerAuthentication => 'Authentification Bunker';

  @override
  String tapToOpen(String url) {
    return 'Appuyez pour ouvrir : $url';
  }

  @override
  String get unableToConnect => 'Impossible de se connecter';

  @override
  String get loginWithSignerApp => 'Se connecter avec une app de signature';

  @override
  String get newToNostr => 'Nouveau sur Nostr ?';

  @override
  String get getStarted => 'Commencer';

  @override
  String get logout => 'Se déconnecter';
}
