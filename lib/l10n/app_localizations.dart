import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('ja'),
    Locale('ru'),
    Locale('zh'),
  ];

  /// Login button text
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// Message input field hint
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get message;

  /// View profile menu option
  ///
  /// In en, this message translates to:
  /// **'View Profile'**
  String get viewProfile;

  /// Mention user menu option
  ///
  /// In en, this message translates to:
  /// **'Mention'**
  String get mention;

  /// Mute user menu option
  ///
  /// In en, this message translates to:
  /// **'Mute User'**
  String get muteUser;

  /// Label for Cashu token
  ///
  /// In en, this message translates to:
  /// **'Cashu Token'**
  String get cashuToken;

  /// Label for Lightning invoice
  ///
  /// In en, this message translates to:
  /// **'Lightning Invoice'**
  String get lightningInvoice;

  /// Lightning invoice with amount
  ///
  /// In en, this message translates to:
  /// **'Lightning Invoice: {amount} sats'**
  String lightningInvoiceWithAmount(String amount);

  /// Add room dialog title
  ///
  /// In en, this message translates to:
  /// **'Add Room'**
  String get addRoom;

  /// Room name input hint
  ///
  /// In en, this message translates to:
  /// **'Enter room name'**
  String get enterRoomName;

  /// Cancel button text
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Join button text
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// Theme mode setting title
  ///
  /// In en, this message translates to:
  /// **'Theme Mode'**
  String get themeMode;

  /// Room name with hashtag prefix
  ///
  /// In en, this message translates to:
  /// **'#{room}'**
  String roomPrefix(String room);

  /// Proof of work filter setting
  ///
  /// In en, this message translates to:
  /// **'Proof of Work Filter'**
  String get proofOfWorkFilter;

  /// Minimum difficulty display
  ///
  /// In en, this message translates to:
  /// **'Minimum difficulty: {difficulty} bits'**
  String minimumDifficulty(int difficulty);

  /// Proof of work filter hint text
  ///
  /// In en, this message translates to:
  /// **'0 = No filter, 16-20 = Moderate, 24+ = High'**
  String get powFilterHint;

  /// Let others know about app usage
  ///
  /// In en, this message translates to:
  /// **'Let others know I use {appName}'**
  String letOthersKnow(String appName);

  /// Source code section title
  ///
  /// In en, this message translates to:
  /// **'Source Code'**
  String get sourceCode;

  /// View on GitHub link text
  ///
  /// In en, this message translates to:
  /// **'View on GitHub'**
  String get viewOnGitHub;

  /// Support and contact section title
  ///
  /// In en, this message translates to:
  /// **'Support & Contact'**
  String get supportAndContact;

  /// Donate or contact description
  ///
  /// In en, this message translates to:
  /// **'Donate or get in touch via Nostr'**
  String get donateOrGetInTouch;

  /// Room name form field label
  ///
  /// In en, this message translates to:
  /// **'Room Name'**
  String get roomName;

  /// Starred rooms section
  ///
  /// In en, this message translates to:
  /// **'Starred'**
  String get starred;

  /// Popular rooms section
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get popular;

  /// System theme mode
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// Light theme mode
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// Dark theme mode
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// Yesterday text for date display
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// Sent from client message
  ///
  /// In en, this message translates to:
  /// **'sent from {clientName}'**
  String sentFrom(String clientName);

  /// Privacy settings section title
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// About section title
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// Label of the private key field on the login screen
  ///
  /// In en, this message translates to:
  /// **'Private Key (insecure)'**
  String get privateKey;

  /// Section title for the login with a browser extension
  ///
  /// In en, this message translates to:
  /// **'Browser extension'**
  String get browserExtension;

  /// Button that connects to a browser extension or a bunker
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// Button that opens the page of a browser extension to install
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get install;

  /// Section title for the login with a bunker, a remote signer
  ///
  /// In en, this message translates to:
  /// **'Bunker'**
  String get bunker;

  /// Title of the card asking to approve a request in the bunker
  ///
  /// In en, this message translates to:
  /// **'Bunker Authentication'**
  String get bunkerAuthentication;

  /// Link to the page where the user approves the request
  ///
  /// In en, this message translates to:
  /// **'Tap to open: {url}'**
  String tapToOpen(String url);

  /// Error shown when the bunker cannot be reached or refuses
  ///
  /// In en, this message translates to:
  /// **'Unable to connect'**
  String get unableToConnect;

  /// Button that logs in with an Android signer app
  ///
  /// In en, this message translates to:
  /// **'Login with signer app'**
  String get loginWithSignerApp;

  /// Section title for people without a Nostr account
  ///
  /// In en, this message translates to:
  /// **'New to Nostr?'**
  String get newToNostr;

  /// Button that opens a guide to create a Nostr account
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// Logout button text
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'en',
    'es',
    'fr',
    'ja',
    'ru',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'ja':
      return AppLocalizationsJa();
    case 'ru':
      return AppLocalizationsRu();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
