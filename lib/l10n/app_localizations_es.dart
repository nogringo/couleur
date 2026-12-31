// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get login => 'Iniciar sesión';

  @override
  String get message => 'Mensaje';

  @override
  String get viewProfile => 'Ver perfil';

  @override
  String get mention => 'Mencionar';

  @override
  String get muteUser => 'Silenciar usuario';

  @override
  String get cashuToken => 'Token Cashu';

  @override
  String get lightningInvoice => 'Factura Lightning';

  @override
  String lightningInvoiceWithAmount(String amount) {
    return 'Factura Lightning: $amount sats';
  }

  @override
  String get addRoom => 'Agregar sala';

  @override
  String get enterRoomName => 'Ingrese el nombre de la sala';

  @override
  String get cancel => 'Cancelar';

  @override
  String get join => 'Unirse';

  @override
  String get themeMode => 'Modo de tema';

  @override
  String roomPrefix(String room) {
    return '#$room';
  }

  @override
  String get proofOfWorkFilter => 'Filtro de Prueba de Trabajo';

  @override
  String minimumDifficulty(int difficulty) {
    return 'Dificultad mínima: $difficulty bits';
  }

  @override
  String get powFilterHint => '0 = Sin filtro, 16-20 = Moderado, 24+ = Alto';

  @override
  String letOthersKnow(String appName) {
    return 'Dejar que otros sepan que uso $appName';
  }

  @override
  String get sourceCode => 'Código Fuente';

  @override
  String get viewOnGitHub => 'Ver en GitHub';

  @override
  String get supportAndContact => 'Soporte y Contacto';

  @override
  String get donateOrGetInTouch =>
      'Donar o ponerse en contacto a través de Nostr';

  @override
  String get roomName => 'Nombre de Sala';

  @override
  String get starred => 'Destacado';

  @override
  String get popular => 'Popular';

  @override
  String get system => 'Sistema';

  @override
  String get light => 'Claro';

  @override
  String get dark => 'Oscuro';

  @override
  String get yesterday => 'Ayer';

  @override
  String sentFrom(String clientName) {
    return 'enviado desde $clientName';
  }

  @override
  String get privacy => 'Privacidad';

  @override
  String get about => 'Acerca de';

  @override
  String get privateKey => 'Clave privada (inseguro)';

  @override
  String get browserExtension => 'Extensión del navegador';

  @override
  String get connect => 'Conectar';

  @override
  String get install => 'Instalar';

  @override
  String get bunker => 'Bunker';

  @override
  String get bunkerAuthentication => 'Autenticación Bunker';

  @override
  String tapToOpen(String url) {
    return 'Toca para abrir: $url';
  }

  @override
  String get unableToConnect => 'No se puede conectar';

  @override
  String get loginWithSignerApp => 'Iniciar sesión con app de firma';

  @override
  String get newToNostr => '¿Nuevo en Nostr?';

  @override
  String get getStarted => 'Comenzar';

  @override
  String get logout => 'Cerrar sesión';
}
