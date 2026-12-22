import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// First, light half of the app name, in Outfit. Not translated.
  ///
  /// In en, this message translates to:
  /// **'Mail'**
  String get appNameStart;

  /// Second, bold half of the app name. Not translated.
  ///
  /// In en, this message translates to:
  /// **'Gyver'**
  String get appNameEnd;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @tabWrite.
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get tabWrite;

  /// No description provided for @tabDrafts.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get tabDrafts;

  /// Tab of messages waiting to leave.
  ///
  /// In en, this message translates to:
  /// **'To send'**
  String get tabOutbox;

  /// No description provided for @tabSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get tabSent;

  /// No description provided for @sendingDomains.
  ///
  /// In en, this message translates to:
  /// **'Sending domains'**
  String get sendingDomains;

  /// No description provided for @sendingDomainsHelp.
  ///
  /// In en, this message translates to:
  /// **'Your servers and your addresses'**
  String get sendingDomainsHelp;

  /// No description provided for @saveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save as draft'**
  String get saveDraft;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @sectionSending.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get sectionSending;

  /// No description provided for @sectionHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get sectionHistory;

  /// No description provided for @sectionSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get sectionSecurity;

  /// No description provided for @sectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get sectionAppearance;

  /// No description provided for @sectionLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get sectionLanguage;

  /// No description provided for @sectionMyData.
  ///
  /// In en, this message translates to:
  /// **'My data'**
  String get sectionMyData;

  /// No description provided for @sectionTheApp.
  ///
  /// In en, this message translates to:
  /// **'The app'**
  String get sectionTheApp;

  /// No description provided for @defaultDomain.
  ///
  /// In en, this message translates to:
  /// **'Default domain'**
  String get defaultDomain;

  /// No description provided for @defaultDomainNone.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get defaultDomainNone;

  /// No description provided for @defaultDomainFirst.
  ///
  /// In en, this message translates to:
  /// **'{label} (the first one)'**
  String defaultDomainFirst(Object label);

  /// No description provided for @signature.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get signature;

  /// No description provided for @signatureHelp.
  ///
  /// In en, this message translates to:
  /// **'Added at the bottom of new mails'**
  String get signatureHelp;

  /// No description provided for @signatureDialogHelp.
  ///
  /// In en, this message translates to:
  /// **'Added to each new mail, where you can still change it'**
  String get signatureDialogHelp;

  /// No description provided for @startRich.
  ///
  /// In en, this message translates to:
  /// **'Start in rich text'**
  String get startRich;

  /// No description provided for @startRichHelp.
  ///
  /// In en, this message translates to:
  /// **'Off, new mails are plain text only'**
  String get startRichHelp;

  /// No description provided for @warnAbove.
  ///
  /// In en, this message translates to:
  /// **'Warn above'**
  String get warnAbove;

  /// No description provided for @megabytes.
  ///
  /// In en, this message translates to:
  /// **'{count} MB'**
  String megabytes(Object count);

  /// No description provided for @keepSent.
  ///
  /// In en, this message translates to:
  /// **'Keep sent mails'**
  String get keepSent;

  /// No description provided for @keepForever.
  ///
  /// In en, this message translates to:
  /// **'Forever'**
  String get keepForever;

  /// No description provided for @keepDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String keepDays(num count);

  /// No description provided for @keepOneYear.
  ///
  /// In en, this message translates to:
  /// **'One year'**
  String get keepOneYear;

  /// No description provided for @keepAttachments.
  ///
  /// In en, this message translates to:
  /// **'Keep sent attachments'**
  String get keepAttachments;

  /// No description provided for @keepAttachmentsHelp.
  ///
  /// In en, this message translates to:
  /// **'To resend a mail in full'**
  String get keepAttachmentsHelp;

  /// No description provided for @prunedBanner.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 older sent mail erased} other{{count} older sent mails erased}}'**
  String prunedBanner(num count);

  /// No description provided for @lockApp.
  ///
  /// In en, this message translates to:
  /// **'Lock the app'**
  String get lockApp;

  /// No description provided for @lockAppHelp.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint or phone code when opening'**
  String get lockAppHelp;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeHelp.
  ///
  /// In en, this message translates to:
  /// **'“System” follows the phone\'s light or dark mode.'**
  String get themeHelp;

  /// No description provided for @accent.
  ///
  /// In en, this message translates to:
  /// **'Accent colour'**
  String get accent;

  /// No description provided for @accentSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get accentSystem;

  /// No description provided for @accentTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get accentTeal;

  /// No description provided for @accentBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get accentBlue;

  /// No description provided for @accentPlum.
  ///
  /// In en, this message translates to:
  /// **'Plum'**
  String get accentPlum;

  /// No description provided for @accentCopper.
  ///
  /// In en, this message translates to:
  /// **'Copper'**
  String get accentCopper;

  /// No description provided for @accentOchre.
  ///
  /// In en, this message translates to:
  /// **'Ochre'**
  String get accentOchre;

  /// No description provided for @accentGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get accentGreen;

  /// No description provided for @accentHelpSystem.
  ///
  /// In en, this message translates to:
  /// **'System · your wallpaper\'s colour'**
  String get accentHelpSystem;

  /// No description provided for @accentHelpNoSystem.
  ///
  /// In en, this message translates to:
  /// **'System · teal, your phone gives no colour'**
  String get accentHelpNoSystem;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @languageFrench.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get languageFrench;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Back up'**
  String get backup;

  /// No description provided for @backupHelp.
  ///
  /// In en, this message translates to:
  /// **'Encrypted file, passwords included'**
  String get backupHelp;

  /// No description provided for @backupPlain.
  ///
  /// In en, this message translates to:
  /// **'Back up without encryption'**
  String get backupPlain;

  /// No description provided for @backupPlainHelp.
  ///
  /// In en, this message translates to:
  /// **'Without the passwords'**
  String get backupPlainHelp;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @restoreHelp.
  ///
  /// In en, this message translates to:
  /// **'From a MailGyver backup file'**
  String get restoreHelp;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @versionFooter.
  ///
  /// In en, this message translates to:
  /// **'MailGyver {version} · GPL-3.0'**
  String versionFooter(Object version);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @passphraseChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a passphrase'**
  String get passphraseChooseTitle;

  /// No description provided for @passphraseChooseMessage.
  ///
  /// In en, this message translates to:
  /// **'The backup is locked with this passphrase. Without it, nobody can open the file, not even you.'**
  String get passphraseChooseMessage;

  /// No description provided for @passphrase.
  ///
  /// In en, this message translates to:
  /// **'Passphrase'**
  String get passphrase;

  /// No description provided for @passphraseRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat the passphrase'**
  String get passphraseRepeat;

  /// No description provided for @passphraseEmpty.
  ///
  /// In en, this message translates to:
  /// **'Type a passphrase.'**
  String get passphraseEmpty;

  /// No description provided for @passphraseMismatch.
  ///
  /// In en, this message translates to:
  /// **'The two are not the same.'**
  String get passphraseMismatch;

  /// No description provided for @passphraseAskMessage.
  ///
  /// In en, this message translates to:
  /// **'This backup is encrypted. Type its passphrase.'**
  String get passphraseAskMessage;

  /// No description provided for @encrypting.
  ///
  /// In en, this message translates to:
  /// **'Encrypting…'**
  String get encrypting;

  /// No description provided for @backupCancelled.
  ///
  /// In en, this message translates to:
  /// **'Backup cancelled. Nothing was written.'**
  String get backupCancelled;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be written. Try again, or choose another folder.'**
  String get backupFailed;

  /// No description provided for @plainConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Back up without encryption?'**
  String get plainConfirmTitle;

  /// No description provided for @plainConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Anyone who gets the file can read it, so the passwords stay out. After restoring, you will type each password again.'**
  String get plainConfirmBody;

  /// No description provided for @plainConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Back up without passwords'**
  String get plainConfirmButton;

  /// No description provided for @savedTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get savedTitle;

  /// No description provided for @savedPlainNote.
  ///
  /// In en, this message translates to:
  /// **'The passwords are not in it.'**
  String get savedPlainNote;

  /// No description provided for @saveSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Save the MailGyver backup'**
  String get saveSheetTitle;

  /// No description provided for @restoreTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Restore 1 domain?} other{Restore {count} domains?}}'**
  String restoreTitle(num count);

  /// No description provided for @restoreNoPasswords.
  ///
  /// In en, this message translates to:
  /// **'This file has no passwords. You will type each one after restoring.'**
  String get restoreNoPasswords;

  /// No description provided for @restoreMerge.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get restoreMerge;

  /// No description provided for @restoreMergeHelp.
  ///
  /// In en, this message translates to:
  /// **'Keep your domains and add the ones from the file.'**
  String get restoreMergeHelp;

  /// No description provided for @restoreReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace everything'**
  String get restoreReplace;

  /// No description provided for @restoreReplaceHelp.
  ///
  /// In en, this message translates to:
  /// **'Erase every domain, identity and saved password first.'**
  String get restoreReplaceHelp;

  /// No description provided for @restoredBanner.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 domain restored} other{{count} domains restored}}'**
  String restoredBanner(num count);

  /// No description provided for @problemNotMailGyver.
  ///
  /// In en, this message translates to:
  /// **'This file is not a MailGyver backup. Choose another file.'**
  String get problemNotMailGyver;

  /// No description provided for @problemWrongPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Wrong passphrase, or the file was changed after the backup. Try again.'**
  String get problemWrongPassphrase;

  /// No description provided for @problemDamaged.
  ///
  /// In en, this message translates to:
  /// **'This backup could not be read. It may be damaged: try another copy.'**
  String get problemDamaged;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'A paperclip, a rubber band, and off it goes.'**
  String get tagline;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @whatsNew.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get whatsNew;

  /// No description provided for @internetTitle.
  ///
  /// In en, this message translates to:
  /// **'What the app sends over the Internet'**
  String get internetTitle;

  /// No description provided for @internetServers.
  ///
  /// In en, this message translates to:
  /// **'Your sending servers'**
  String get internetServers;

  /// No description provided for @internetServersHelp.
  ///
  /// In en, this message translates to:
  /// **'Only when you send a mail or test the connection.'**
  String get internetServersHelp;

  /// No description provided for @internetImages.
  ///
  /// In en, this message translates to:
  /// **'Your newsletters\' images'**
  String get internetImages;

  /// No description provided for @internetImagesHelp.
  ///
  /// In en, this message translates to:
  /// **'Only in the thumbnail and the preview: they come from their own websites.'**
  String get internetImagesHelp;

  /// No description provided for @internetNothingElse.
  ///
  /// In en, this message translates to:
  /// **'Nothing else: no statistics, no tracking, no crash reports. Your passwords stay in Android\'s vault.'**
  String get internetNothingElse;

  /// No description provided for @licence.
  ///
  /// In en, this message translates to:
  /// **'Licence'**
  String get licence;

  /// No description provided for @licenceHelp.
  ///
  /// In en, this message translates to:
  /// **'Free software, with no warranty'**
  String get licenceHelp;

  /// No description provided for @sourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get sourceCode;

  /// No description provided for @author.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get author;

  /// No description provided for @libraries.
  ///
  /// In en, this message translates to:
  /// **'Libraries'**
  String get libraries;

  /// No description provided for @librariesHelp.
  ///
  /// In en, this message translates to:
  /// **'Each with its licence'**
  String get librariesHelp;

  /// No description provided for @creditFork.
  ///
  /// In en, this message translates to:
  /// **'Based on Manymail, by Bunny Pranav'**
  String get creditFork;

  /// No description provided for @creditFont.
  ///
  /// In en, this message translates to:
  /// **'Outfit font · SIL Open Font License'**
  String get creditFont;

  /// No description provided for @linkNotOpened.
  ///
  /// In en, this message translates to:
  /// **'No app could open this link: {url}'**
  String linkNotOpened(Object url);

  /// No description provided for @securityNone.
  ///
  /// In en, this message translates to:
  /// **'None (not encrypted)'**
  String get securityNone;

  /// No description provided for @securityImplicitTls.
  ///
  /// In en, this message translates to:
  /// **'Implicit TLS (SSL)'**
  String get securityImplicitTls;

  /// No description provided for @authAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get authAuto;

  /// No description provided for @authNone.
  ///
  /// In en, this message translates to:
  /// **'No sign-in'**
  String get authNone;

  /// No description provided for @statusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get statusDraft;

  /// No description provided for @statusQueued.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get statusQueued;

  /// No description provided for @statusSending.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get statusSending;

  /// No description provided for @statusSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get statusSent;

  /// No description provided for @statusFailed.
  ///
  /// In en, this message translates to:
  /// **'Not sent'**
  String get statusFailed;

  /// No description provided for @stageConnect.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get stageConnect;

  /// No description provided for @stageGreeting.
  ///
  /// In en, this message translates to:
  /// **'Server greeting'**
  String get stageGreeting;

  /// No description provided for @stageAuthenticate.
  ///
  /// In en, this message translates to:
  /// **'Sign-in'**
  String get stageAuthenticate;

  /// No description provided for @stageSender.
  ///
  /// In en, this message translates to:
  /// **'Sender (MAIL FROM)'**
  String get stageSender;

  /// No description provided for @stageRecipient.
  ///
  /// In en, this message translates to:
  /// **'Recipient (RCPT TO)'**
  String get stageRecipient;

  /// No description provided for @stageData.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get stageData;

  /// No description provided for @stageQuit.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get stageQuit;

  /// No description provided for @domainAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a domain'**
  String get domainAdd;

  /// No description provided for @domainEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit the domain'**
  String get domainEdit;

  /// No description provided for @identities.
  ///
  /// In en, this message translates to:
  /// **'Identities'**
  String get identities;

  /// No description provided for @sectionIdentity.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get sectionIdentity;

  /// No description provided for @domainLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get domainLabel;

  /// No description provided for @domainLabelHelp.
  ///
  /// In en, this message translates to:
  /// **'Shown when writing, e.g. “newsletter”'**
  String get domainLabelHelp;

  /// No description provided for @domainLabelMissing.
  ///
  /// In en, this message translates to:
  /// **'Give this domain a name.'**
  String get domainLabelMissing;

  /// No description provided for @domainField.
  ///
  /// In en, this message translates to:
  /// **'Domain'**
  String get domainField;

  /// No description provided for @domainFieldHelp.
  ///
  /// In en, this message translates to:
  /// **'Used to build the From address'**
  String get domainFieldHelp;

  /// No description provided for @domainMissing.
  ///
  /// In en, this message translates to:
  /// **'Type a domain.'**
  String get domainMissing;

  /// No description provided for @domainInvalid.
  ///
  /// In en, this message translates to:
  /// **'This does not look like a domain, such as example.org.'**
  String get domainInvalid;

  /// No description provided for @sectionSmtpServer.
  ///
  /// In en, this message translates to:
  /// **'Sending server (SMTP)'**
  String get sectionSmtpServer;

  /// No description provided for @host.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get host;

  /// No description provided for @hostMissing.
  ///
  /// In en, this message translates to:
  /// **'Type the server\'s address.'**
  String get hostMissing;

  /// No description provided for @securityField.
  ///
  /// In en, this message translates to:
  /// **'Encryption'**
  String get securityField;

  /// No description provided for @port.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get port;

  /// No description provided for @portHelp.
  ///
  /// In en, this message translates to:
  /// **'Usual for {security}: {port}'**
  String portHelp(Object port, Object security);

  /// No description provided for @portInvalid.
  ///
  /// In en, this message translates to:
  /// **'Type a port between 1 and 65535.'**
  String get portInvalid;

  /// No description provided for @unencryptedWarning.
  ///
  /// In en, this message translates to:
  /// **'This connection is not encrypted. Everything sent over it, your password included, can be read on the way.'**
  String get unencryptedWarning;

  /// No description provided for @sectionAuthentication.
  ///
  /// In en, this message translates to:
  /// **'Sign-in'**
  String get sectionAuthentication;

  /// No description provided for @authHelp.
  ///
  /// In en, this message translates to:
  /// **'These details only open the connection. They do not limit which address you can send from.'**
  String get authHelp;

  /// No description provided for @authMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get authMethod;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordHelpNew.
  ///
  /// In en, this message translates to:
  /// **'Kept in Android\'s vault, never in the app\'s database'**
  String get passwordHelpNew;

  /// No description provided for @passwordHelpReplace.
  ///
  /// In en, this message translates to:
  /// **'Will be replaced when you save'**
  String get passwordHelpReplace;

  /// No description provided for @passwordHelpKeep.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to keep the saved password'**
  String get passwordHelpKeep;

  /// No description provided for @domainIsDefault.
  ///
  /// In en, this message translates to:
  /// **'Default domain'**
  String get domainIsDefault;

  /// No description provided for @domainIsDefaultHelp.
  ///
  /// In en, this message translates to:
  /// **'Chosen first when you write a mail'**
  String get domainIsDefaultHelp;

  /// No description provided for @advanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get advanced;

  /// No description provided for @defaultAlias.
  ///
  /// In en, this message translates to:
  /// **'Default alias'**
  String get defaultAlias;

  /// No description provided for @defaultDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Default display name'**
  String get defaultDisplayName;

  /// No description provided for @defaultReplyTo.
  ///
  /// In en, this message translates to:
  /// **'Default reply address (Reply-To)'**
  String get defaultReplyTo;

  /// No description provided for @timeoutSeconds.
  ///
  /// In en, this message translates to:
  /// **'Connection timeout (seconds)'**
  String get timeoutSeconds;

  /// No description provided for @allowBadCertificates.
  ///
  /// In en, this message translates to:
  /// **'Accept invalid certificates'**
  String get allowBadCertificates;

  /// No description provided for @allowBadCertificatesHelp.
  ///
  /// In en, this message translates to:
  /// **'Accepts expired, self-signed or mismatched certificates. This removes TLS\'s protection against a hijacked connection.'**
  String get allowBadCertificatesHelp;

  /// No description provided for @allowBadCertificatesWarning.
  ///
  /// In en, this message translates to:
  /// **'With this on, the app cannot tell the real server from one pretending to be it.'**
  String get allowBadCertificatesWarning;

  /// No description provided for @domains.
  ///
  /// In en, this message translates to:
  /// **'Sending domains'**
  String get domains;

  /// No description provided for @defaultChip.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultChip;

  /// No description provided for @cleartextWarning.
  ///
  /// In en, this message translates to:
  /// **'The password would travel unencrypted'**
  String get cleartextWarning;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @makeDefault.
  ///
  /// In en, this message translates to:
  /// **'Make default'**
  String get makeDefault;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteDomainTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String deleteDomainTitle(Object name);

  /// No description provided for @deleteDomainBody.
  ///
  /// In en, this message translates to:
  /// **'Its identities and its saved password will be erased too.'**
  String get deleteDomainBody;

  /// No description provided for @deleteDomainUsed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 mail (draft, waiting or sent) uses this domain. It will be kept, but can no longer be sent.} other{{count} mails (drafts, waiting or sent) use this domain. They will be kept, but can no longer be sent.}}'**
  String deleteDomainUsed(num count);

  /// No description provided for @noDomainsTitle.
  ///
  /// In en, this message translates to:
  /// **'No domain yet'**
  String get noDomainsTitle;

  /// No description provided for @noDomainsBody.
  ///
  /// In en, this message translates to:
  /// **'Add a domain and its sending server. You choose the part before the @ each time you write a mail.'**
  String get noDomainsBody;

  /// No description provided for @domainsNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'The domains could not be loaded. Close the app and open it again.'**
  String get domainsNotLoaded;

  /// No description provided for @identityAdd.
  ///
  /// In en, this message translates to:
  /// **'Add an identity'**
  String get identityAdd;

  /// No description provided for @identityNew.
  ///
  /// In en, this message translates to:
  /// **'New identity'**
  String get identityNew;

  /// No description provided for @identityEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit the identity'**
  String get identityEdit;

  /// No description provided for @noIdentities.
  ///
  /// In en, this message translates to:
  /// **'No identity saved.\n\nAn identity is a shortcut that fills in the address and the name when you write a mail. You can always type something else.'**
  String get noIdentities;

  /// No description provided for @identityName.
  ///
  /// In en, this message translates to:
  /// **'Name of the identity'**
  String get identityName;

  /// No description provided for @identityNameHelp.
  ///
  /// In en, this message translates to:
  /// **'Shown on the shortcut, e.g. “Invoices”'**
  String get identityNameHelp;

  /// No description provided for @identityNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Give this identity a name.'**
  String get identityNameMissing;

  /// No description provided for @alias.
  ///
  /// In en, this message translates to:
  /// **'Alias'**
  String get alias;

  /// No description provided for @aliasMissing.
  ///
  /// In en, this message translates to:
  /// **'Type an alias.'**
  String get aliasMissing;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get displayName;

  /// No description provided for @replyToOptional.
  ///
  /// In en, this message translates to:
  /// **'Reply address, Reply-To (optional)'**
  String get replyToOptional;

  /// No description provided for @signatureOverride.
  ///
  /// In en, this message translates to:
  /// **'Own signature (optional)'**
  String get signatureOverride;

  /// No description provided for @signatureOverrideHelp.
  ///
  /// In en, this message translates to:
  /// **'Replaces the usual signature for this identity'**
  String get signatureOverrideHelp;

  /// No description provided for @fromPreview.
  ///
  /// In en, this message translates to:
  /// **'The sender will read'**
  String get fromPreview;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'This could not be loaded. Close the app and open it again.'**
  String get loadFailed;

  /// No description provided for @cleartextSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Password sent unencrypted'**
  String get cleartextSentTitle;

  /// No description provided for @cleartextSentBody.
  ///
  /// In en, this message translates to:
  /// **'This server accepted your password over a connection without TLS. Anyone on the way could read it.'**
  String get cleartextSentBody;

  /// No description provided for @transcriptTitle.
  ///
  /// In en, this message translates to:
  /// **'Technical details (SMTP exchange)'**
  String get transcriptTitle;

  /// No description provided for @transcriptHelp.
  ///
  /// In en, this message translates to:
  /// **'Passwords are hidden'**
  String get transcriptHelp;

  /// No description provided for @milliseconds.
  ///
  /// In en, this message translates to:
  /// **'{count} ms'**
  String milliseconds(Object count);

  /// No description provided for @transcriptEmpty.
  ///
  /// In en, this message translates to:
  /// **'(nothing recorded)'**
  String get transcriptEmpty;

  /// No description provided for @transcriptCopied.
  ///
  /// In en, this message translates to:
  /// **'Details copied'**
  String get transcriptCopied;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @sharedFilesAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 shared file attached} other{{count} shared files attached}}'**
  String sharedFilesAdded(num count);

  /// No description provided for @sharedTextAdded.
  ///
  /// In en, this message translates to:
  /// **'Shared text added'**
  String get sharedTextAdded;

  /// No description provided for @movedBackToDrafts.
  ///
  /// In en, this message translates to:
  /// **'Moved back to drafts while you edit it'**
  String get movedBackToDrafts;

  /// No description provided for @beingSentNoChanges.
  ///
  /// In en, this message translates to:
  /// **'This mail is leaving right now: changes will not be kept.'**
  String get beingSentNoChanges;

  /// No description provided for @toPlainTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch to plain text?'**
  String get toPlainTitle;

  /// No description provided for @toPlainBody.
  ///
  /// In en, this message translates to:
  /// **'Formatting, links and images in the text will be removed. The text itself stays.'**
  String get toPlainBody;

  /// No description provided for @toRichTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch back to rich text?'**
  String get toRichTitle;

  /// No description provided for @toRichBody.
  ///
  /// In en, this message translates to:
  /// **'Your changes stay, but the earlier formatting, links and images cannot come back.'**
  String get toRichBody;

  /// No description provided for @switchLabel.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get switchLabel;

  /// No description provided for @useHtmlFile.
  ///
  /// In en, this message translates to:
  /// **'Use an HTML file'**
  String get useHtmlFile;

  /// No description provided for @fileUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This file could not be read. Try another one.'**
  String get fileUnreadable;

  /// No description provided for @htmlTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This file is larger than 5 MB. Choose a lighter one.'**
  String get htmlTooLarge;

  /// No description provided for @htmlNotHtml.
  ///
  /// In en, this message translates to:
  /// **'This file is not an HTML page. Choose a .html file.'**
  String get htmlNotHtml;

  /// No description provided for @replaceTextTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace the text with this file?'**
  String get replaceTextTitle;

  /// No description provided for @replaceTextBody.
  ///
  /// In en, this message translates to:
  /// **'What you typed in the mail will be replaced by the HTML file.'**
  String get replaceTextBody;

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @removeHtmlTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove the HTML file?'**
  String get removeHtmlTitle;

  /// No description provided for @removeHtmlBody.
  ///
  /// In en, this message translates to:
  /// **'The mail goes back to an empty text that you write yourself.'**
  String get removeHtmlBody;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @attachFiles.
  ///
  /// In en, this message translates to:
  /// **'Attach files'**
  String get attachFiles;

  /// No description provided for @insertImage.
  ///
  /// In en, this message translates to:
  /// **'Insert an image'**
  String get insertImage;

  /// No description provided for @chooseDomainFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose a domain to send from.'**
  String get chooseDomainFirst;

  /// No description provided for @addRecipientFirst.
  ///
  /// In en, this message translates to:
  /// **'Add at least one recipient.'**
  String get addRecipientFirst;

  /// No description provided for @savedToDrafts.
  ///
  /// In en, this message translates to:
  /// **'Saved in Drafts'**
  String get savedToDrafts;

  /// No description provided for @discardTitle.
  ///
  /// In en, this message translates to:
  /// **'Erase this mail?'**
  String get discardTitle;

  /// No description provided for @discardBody.
  ///
  /// In en, this message translates to:
  /// **'It will not be kept, and you start again from an empty mail.'**
  String get discardBody;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @cc.
  ///
  /// In en, this message translates to:
  /// **'Cc'**
  String get cc;

  /// No description provided for @bcc.
  ///
  /// In en, this message translates to:
  /// **'Bcc'**
  String get bcc;

  /// No description provided for @showCcBcc.
  ///
  /// In en, this message translates to:
  /// **'Cc/Bcc'**
  String get showCcBcc;

  /// No description provided for @hideCcBcc.
  ///
  /// In en, this message translates to:
  /// **'Hide Cc/Bcc'**
  String get hideCcBcc;

  /// No description provided for @subject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get subject;

  /// No description provided for @replyTo.
  ///
  /// In en, this message translates to:
  /// **'Reply-To'**
  String get replyTo;

  /// No description provided for @replyToHelp.
  ///
  /// In en, this message translates to:
  /// **'Where replies should go instead'**
  String get replyToHelp;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @sending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get sending;

  /// No description provided for @replyToAndHeaders.
  ///
  /// In en, this message translates to:
  /// **'Reply address and custom headers'**
  String get replyToAndHeaders;

  /// No description provided for @noDomainsCompose.
  ///
  /// In en, this message translates to:
  /// **'Add a domain and its sending server before writing a mail.'**
  String get noDomainsCompose;

  /// No description provided for @sizeBytes.
  ///
  /// In en, this message translates to:
  /// **'{count} B'**
  String sizeBytes(Object count);

  /// No description provided for @sizeKb.
  ///
  /// In en, this message translates to:
  /// **'{value} KB'**
  String sizeKb(Object value);

  /// No description provided for @sizeMb.
  ///
  /// In en, this message translates to:
  /// **'{value} MB'**
  String sizeMb(Object value);

  /// No description provided for @sizeGb.
  ///
  /// In en, this message translates to:
  /// **'{value} GB'**
  String sizeGb(Object value);

  /// No description provided for @aliasEmpty.
  ///
  /// In en, this message translates to:
  /// **'The alias is empty'**
  String get aliasEmpty;

  /// No description provided for @aliasTooLong.
  ///
  /// In en, this message translates to:
  /// **'The alias is longer than {count} characters'**
  String aliasTooLong(Object count);

  /// No description provided for @aliasLeadingDot.
  ///
  /// In en, this message translates to:
  /// **'Cannot start with a dot'**
  String get aliasLeadingDot;

  /// No description provided for @aliasTrailingDot.
  ///
  /// In en, this message translates to:
  /// **'Cannot end with a dot'**
  String get aliasTrailingDot;

  /// No description provided for @aliasDoubleDot.
  ///
  /// In en, this message translates to:
  /// **'Cannot have two dots in a row'**
  String get aliasDoubleDot;

  /// No description provided for @aliasBadCharacter.
  ///
  /// In en, this message translates to:
  /// **'“{character}” is not allowed here'**
  String aliasBadCharacter(Object character);

  /// No description provided for @headerMalformed.
  ///
  /// In en, this message translates to:
  /// **'Not a valid header name. Use letters, digits and hyphens.'**
  String get headerMalformed;

  /// No description provided for @headerReserved.
  ///
  /// In en, this message translates to:
  /// **'“{name}” is set by the app and cannot be changed here.'**
  String headerReserved(Object name);

  /// No description provided for @headerDuplicated.
  ///
  /// In en, this message translates to:
  /// **'“{name}” already has its own field above. Setting both would send it twice.'**
  String headerDuplicated(Object name);

  /// No description provided for @headerValueMissing.
  ///
  /// In en, this message translates to:
  /// **'Give the header a value.'**
  String get headerValueMissing;

  /// No description provided for @headerName.
  ///
  /// In en, this message translates to:
  /// **'Header'**
  String get headerName;

  /// No description provided for @headerValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get headerValue;

  /// No description provided for @headerAdd.
  ///
  /// In en, this message translates to:
  /// **'Add the header'**
  String get headerAdd;

  /// No description provided for @headerHelp.
  ///
  /// In en, this message translates to:
  /// **'X-* headers, In-Reply-To, References, List-Unsubscribe and Sender are fine. From, To, Subject, Date and Content-* are filled in by the app.'**
  String get headerHelp;

  /// No description provided for @htmlEmailKicker.
  ///
  /// In en, this message translates to:
  /// **'HTML NEWSLETTER'**
  String get htmlEmailKicker;

  /// No description provided for @htmlFile.
  ///
  /// In en, this message translates to:
  /// **'HTML file'**
  String get htmlFile;

  /// No description provided for @onlineImages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 online image} other{{count} online images}}'**
  String onlineImages(num count);

  /// No description provided for @brokenImages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 image will not show: only https:// links reach your readers.} other{{count} images will not show: only https:// links reach your readers.}}'**
  String brokenImages(num count);

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @htmlNotEditable.
  ///
  /// In en, this message translates to:
  /// **'The text cannot be changed here: fix the file, then “Replace”.'**
  String get htmlNotEditable;

  /// No description provided for @textVersion.
  ///
  /// In en, this message translates to:
  /// **'Text version'**
  String get textVersion;

  /// No description provided for @htmlVersion.
  ///
  /// In en, this message translates to:
  /// **'HTML version'**
  String get htmlVersion;

  /// No description provided for @attachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get attachments;

  /// No description provided for @inlineMark.
  ///
  /// In en, this message translates to:
  /// **'in the text'**
  String get inlineMark;

  /// No description provided for @attachmentsTooLarge.
  ///
  /// In en, this message translates to:
  /// **'These attachments weigh {total}. Many servers refuse mails above {limit}, so this one may come back.'**
  String attachmentsTooLarge(Object limit, Object total);

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @chooseDomain.
  ///
  /// In en, this message translates to:
  /// **'Choose a domain'**
  String get chooseDomain;

  /// No description provided for @recipientsWillSee.
  ///
  /// In en, this message translates to:
  /// **'Recipients will see'**
  String get recipientsWillSee;

  /// No description provided for @message.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get message;

  /// No description provided for @rich.
  ///
  /// In en, this message translates to:
  /// **'Rich'**
  String get rich;

  /// No description provided for @plain.
  ///
  /// In en, this message translates to:
  /// **'Plain'**
  String get plain;

  /// No description provided for @writeYourMessage.
  ///
  /// In en, this message translates to:
  /// **'Write your mail…'**
  String get writeYourMessage;

  /// No description provided for @addressHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.org'**
  String get addressHint;

  /// No description provided for @addressInvalid.
  ///
  /// In en, this message translates to:
  /// **'This does not look like a valid address'**
  String get addressInvalid;

  /// No description provided for @inlineImage.
  ///
  /// In en, this message translates to:
  /// **'Image in the text · {reference}'**
  String inlineImage(Object reference);

  /// No description provided for @noRecipients.
  ///
  /// In en, this message translates to:
  /// **'No recipient'**
  String get noRecipients;

  /// No description provided for @toRecipient.
  ///
  /// In en, this message translates to:
  /// **'to {address}'**
  String toRecipient(Object address);

  /// No description provided for @toRecipients.
  ///
  /// In en, this message translates to:
  /// **'to {address} +{count}'**
  String toRecipients(Object address, Object count);

  /// No description provided for @noSubject.
  ///
  /// In en, this message translates to:
  /// **'(no subject)'**
  String get noSubject;

  /// No description provided for @delaySeconds.
  ///
  /// In en, this message translates to:
  /// **'{count} s'**
  String delaySeconds(Object count);

  /// No description provided for @delayMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String delayMinutes(Object count);

  /// No description provided for @delayHours.
  ///
  /// In en, this message translates to:
  /// **'{count} h'**
  String delayHours(Object count);

  /// No description provided for @draftDeleted.
  ///
  /// In en, this message translates to:
  /// **'Draft erased'**
  String get draftDeleted;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @noDraftsTitle.
  ///
  /// In en, this message translates to:
  /// **'No draft'**
  String get noDraftsTitle;

  /// No description provided for @noDraftsBody.
  ///
  /// In en, this message translates to:
  /// **'Whatever you start writing is kept here on its own.'**
  String get noDraftsBody;

  /// No description provided for @attempts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 attempt} other{{count} attempts}}'**
  String attempts(num count);

  /// No description provided for @serverSaid.
  ///
  /// In en, this message translates to:
  /// **'The server answered'**
  String get serverSaid;

  /// No description provided for @lastAttemptFailed.
  ///
  /// In en, this message translates to:
  /// **'The last attempt did not work'**
  String get lastAttemptFailed;

  /// No description provided for @retryNow.
  ///
  /// In en, this message translates to:
  /// **'Try again now'**
  String get retryNow;

  /// No description provided for @backToDrafts.
  ///
  /// In en, this message translates to:
  /// **'Stop and put back in drafts'**
  String get backToDrafts;

  /// No description provided for @retryStopped.
  ///
  /// In en, this message translates to:
  /// **'No more automatic attempts: try again yourself'**
  String get retryStopped;

  /// No description provided for @willSendWhenOnline.
  ///
  /// In en, this message translates to:
  /// **'Will leave as soon as there is a connection'**
  String get willSendWhenOnline;

  /// No description provided for @dueNow.
  ///
  /// In en, this message translates to:
  /// **'Leaving now'**
  String get dueNow;

  /// No description provided for @nextAttemptIn.
  ///
  /// In en, this message translates to:
  /// **'Next attempt in {delay}'**
  String nextAttemptIn(Object delay);

  /// No description provided for @sentBanner.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sentBanner;

  /// No description provided for @stillFailing.
  ///
  /// In en, this message translates to:
  /// **'Still not sent'**
  String get stillFailing;

  /// No description provided for @noOutboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting'**
  String get noOutboxTitle;

  /// No description provided for @noOutboxBody.
  ///
  /// In en, this message translates to:
  /// **'Mails that could not leave wait here instead of being lost.'**
  String get noOutboxBody;

  /// No description provided for @clearSentLog.
  ///
  /// In en, this message translates to:
  /// **'Clear the sent list'**
  String get clearSentLog;

  /// No description provided for @searchSent.
  ///
  /// In en, this message translates to:
  /// **'Search a sender, recipient, subject or text'**
  String get searchSent;

  /// No description provided for @clearSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear the sent list?'**
  String get clearSentTitle;

  /// No description provided for @clearSentBody.
  ///
  /// In en, this message translates to:
  /// **'Every entry on this phone is erased. Mails that already left are not called back.'**
  String get clearSentBody;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @nothingMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches'**
  String get nothingMatches;

  /// No description provided for @nothingSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing sent yet'**
  String get nothingSentTitle;

  /// No description provided for @nothingSentBody.
  ///
  /// In en, this message translates to:
  /// **'The mails you send are listed here, with the address each one left from.'**
  String get nothingSentBody;

  /// No description provided for @writeMail.
  ///
  /// In en, this message translates to:
  /// **'Write a mail'**
  String get writeMail;

  /// No description provided for @bccNote.
  ///
  /// In en, this message translates to:
  /// **'Delivered through the envelope only, never in the headers.'**
  String get bccNote;

  /// No description provided for @sentAt.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sentAt;

  /// No description provided for @server.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get server;

  /// No description provided for @serverResponse.
  ///
  /// In en, this message translates to:
  /// **'Server\'s answer'**
  String get serverResponse;

  /// No description provided for @emptyBody.
  ///
  /// In en, this message translates to:
  /// **'(empty)'**
  String get emptyBody;

  /// No description provided for @resend.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get resend;

  /// No description provided for @deleteEntry.
  ///
  /// In en, this message translates to:
  /// **'Erase this entry'**
  String get deleteEntry;

  /// No description provided for @unlockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock MailGyver'**
  String get unlockReason;

  /// No description provided for @notUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Not unlocked. Try again.'**
  String get notUnlocked;

  /// No description provided for @cannotAuthenticate.
  ///
  /// In en, this message translates to:
  /// **'This phone could not check who you are. Check its screen lock in Android\'s settings.'**
  String get cannotAuthenticate;

  /// No description provided for @locked.
  ///
  /// In en, this message translates to:
  /// **'MailGyver is locked'**
  String get locked;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @copyName.
  ///
  /// In en, this message translates to:
  /// **'{name} (copy)'**
  String copyName(Object name);

  /// No description provided for @failNetworkTitle.
  ///
  /// In en, this message translates to:
  /// **'No network, or the server cannot be reached'**
  String get failNetworkTitle;

  /// No description provided for @failNetworkAdvice.
  ///
  /// In en, this message translates to:
  /// **'Check that the phone is online. If it is, the server may be down for a while.'**
  String get failNetworkAdvice;

  /// No description provided for @failBusyTitle.
  ///
  /// In en, this message translates to:
  /// **'The server is busy for now'**
  String get failBusyTitle;

  /// No description provided for @failBusyAdvice.
  ///
  /// In en, this message translates to:
  /// **'This kind of answer is temporary: the mail will try again on its own.'**
  String get failBusyAdvice;

  /// No description provided for @failTlsTitle.
  ///
  /// In en, this message translates to:
  /// **'The secure connection failed'**
  String get failTlsTitle;

  /// No description provided for @failTlsAdvice.
  ///
  /// In en, this message translates to:
  /// **'The server\'s certificate could not be checked. If it is your own server with a home-made certificate, you can allow it in the domain settings, knowing that it removes a protection.'**
  String get failTlsAdvice;

  /// No description provided for @failSenderTitle.
  ///
  /// In en, this message translates to:
  /// **'The server refused the sending address'**
  String get failSenderTitle;

  /// No description provided for @failLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Username or password refused'**
  String get failLoginTitle;

  /// No description provided for @failLoginAdvice.
  ///
  /// In en, this message translates to:
  /// **'Check them in the domain settings. Some providers ask for an app password instead of the usual one.'**
  String get failLoginAdvice;

  /// No description provided for @failRecipientsTitle.
  ///
  /// In en, this message translates to:
  /// **'The server refused the recipients'**
  String get failRecipientsTitle;

  /// No description provided for @failRecipientsAdvice.
  ///
  /// In en, this message translates to:
  /// **'Check the addresses in “To”.'**
  String get failRecipientsAdvice;

  /// No description provided for @failMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'The server refused the mail'**
  String get failMessageTitle;

  /// No description provided for @failMessageAdvice.
  ///
  /// In en, this message translates to:
  /// **'It may be too heavy, or seen as unwanted. Read the server\'s answer below.'**
  String get failMessageAdvice;

  /// No description provided for @failMaybeSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Not sure whether it left'**
  String get failMaybeSentTitle;

  /// No description provided for @failMaybeSentAdvice.
  ///
  /// In en, this message translates to:
  /// **'The connection dropped just after the mail went out. Ask a recipient before sending it again, so nobody gets it twice.'**
  String get failMaybeSentAdvice;

  /// No description provided for @failAlreadySendingTitle.
  ///
  /// In en, this message translates to:
  /// **'This mail is already leaving'**
  String get failAlreadySendingTitle;

  /// No description provided for @failAlreadySendingAdvice.
  ///
  /// In en, this message translates to:
  /// **'Wait a moment, then look in “To send” or “Sent”.'**
  String get failAlreadySendingAdvice;

  /// No description provided for @failDomainMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'The sending domain no longer exists'**
  String get failDomainMissingTitle;

  /// No description provided for @failDomainMissingAdvice.
  ///
  /// In en, this message translates to:
  /// **'Choose another domain in “From”.'**
  String get failDomainMissingAdvice;

  /// No description provided for @failNoRecipientsTitle.
  ///
  /// In en, this message translates to:
  /// **'No recipient'**
  String get failNoRecipientsTitle;

  /// No description provided for @failUnsafeAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'An address holds forbidden characters'**
  String get failUnsafeAddressTitle;

  /// No description provided for @failUnsafeAddressAdvice.
  ///
  /// In en, this message translates to:
  /// **'Remove spaces and angle brackets from: {address}'**
  String failUnsafeAddressAdvice(Object address);

  /// No description provided for @failOtherTitle.
  ///
  /// In en, this message translates to:
  /// **'The mail could not leave'**
  String get failOtherTitle;

  /// No description provided for @failOtherAdvice.
  ///
  /// In en, this message translates to:
  /// **'Read the server\'s answer, or the technical details.'**
  String get failOtherAdvice;

  /// No description provided for @sheetSendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get sheetSendingTitle;

  /// No description provided for @stepConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get stepConnecting;

  /// No description provided for @stepIdentifying.
  ///
  /// In en, this message translates to:
  /// **'Identification'**
  String get stepIdentifying;

  /// No description provided for @stepAwaitingReply.
  ///
  /// In en, this message translates to:
  /// **'Server\'s answer'**
  String get stepAwaitingReply;

  /// No description provided for @sheetCanLeave.
  ///
  /// In en, this message translates to:
  /// **'You can leave the app: sending goes on.'**
  String get sheetCanLeave;

  /// No description provided for @sentTitle.
  ///
  /// In en, this message translates to:
  /// **'Mail sent'**
  String get sentTitle;

  /// No description provided for @sentPartial.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 address was refused:} other{{count} addresses were refused:}}'**
  String sentPartial(num count);

  /// No description provided for @writeNewMail.
  ///
  /// In en, this message translates to:
  /// **'Write a new mail'**
  String get writeNewMail;

  /// No description provided for @seeInSent.
  ///
  /// In en, this message translates to:
  /// **'See in Sent'**
  String get seeInSent;

  /// No description provided for @notYetTitle.
  ///
  /// In en, this message translates to:
  /// **'Not gone yet'**
  String get notYetTitle;

  /// No description provided for @notYetStopped.
  ///
  /// In en, this message translates to:
  /// **'It is kept in “To send”. Automatic attempts have stopped: try again yourself.'**
  String get notYetStopped;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @editMail.
  ///
  /// In en, this message translates to:
  /// **'Edit the mail'**
  String get editMail;

  /// No description provided for @technicalDetails.
  ///
  /// In en, this message translates to:
  /// **'Technical details'**
  String get technicalDetails;

  /// No description provided for @hideDetails.
  ///
  /// In en, this message translates to:
  /// **'Hide details'**
  String get hideDetails;

  /// No description provided for @sentBody.
  ///
  /// In en, this message translates to:
  /// **'The server accepted it.'**
  String get sentBody;

  /// No description provided for @sentListNote.
  ///
  /// In en, this message translates to:
  /// **'If it is a moderated mailing list (Sympa…), it will send you a mail to approve the distribution.'**
  String get sentListNote;

  /// No description provided for @notYetBody.
  ///
  /// In en, this message translates to:
  /// **'It is kept in “To send” and will leave on its own. You have nothing to do.'**
  String get notYetBody;

  /// No description provided for @failSenderAdvice.
  ///
  /// In en, this message translates to:
  /// **'Check that {address} is allowed to send with this account, or pick another address in “From”. The app sent it exactly as you typed it.'**
  String failSenderAdvice(Object address);

  /// No description provided for @stepConnectingTo.
  ///
  /// In en, this message translates to:
  /// **'Connection to {host}'**
  String stepConnectingTo(Object host);

  /// No description provided for @stepSending.
  ///
  /// In en, this message translates to:
  /// **'Sending the mail'**
  String get stepSending;

  /// No description provided for @serverAnswered.
  ///
  /// In en, this message translates to:
  /// **'What it answered:'**
  String get serverAnswered;

  /// No description provided for @suggestUsed.
  ///
  /// In en, this message translates to:
  /// **'Already used'**
  String get suggestUsed;

  /// No description provided for @suggestContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get suggestContacts;

  /// No description provided for @lastSentOn.
  ///
  /// In en, this message translates to:
  /// **'Last sent on {date}'**
  String lastSentOn(Object date);

  /// No description provided for @pickContact.
  ///
  /// In en, this message translates to:
  /// **'Choose from contacts'**
  String get pickContact;

  /// No description provided for @suggestContactsSetting.
  ///
  /// In en, this message translates to:
  /// **'Suggest my contacts'**
  String get suggestContactsSetting;

  /// No description provided for @suggestContactsSettingHelp.
  ///
  /// In en, this message translates to:
  /// **'While typing an address. Nothing leaves the phone.'**
  String get suggestContactsSettingHelp;

  /// No description provided for @contactsDenied.
  ///
  /// In en, this message translates to:
  /// **'Android did not allow the contacts. You can allow them in the phone settings, under Apps, MailGyver.'**
  String get contactsDenied;

  /// No description provided for @contactsPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggest your contacts too?'**
  String get contactsPromptTitle;

  /// No description provided for @contactsPromptBody.
  ///
  /// In en, this message translates to:
  /// **'While you type an address, the app can search your contacts. They stay on the phone: nothing is sent.'**
  String get contactsPromptBody;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @contactsLater.
  ///
  /// In en, this message translates to:
  /// **'You can turn it on in Settings, under Sending.'**
  String get contactsLater;

  /// No description provided for @chooseSenderAddress.
  ///
  /// In en, this message translates to:
  /// **'Choose the sending address'**
  String get chooseSenderAddress;

  /// No description provided for @senderTitle.
  ///
  /// In en, this message translates to:
  /// **'Sending address'**
  String get senderTitle;

  /// No description provided for @failInterruptedTitle.
  ///
  /// In en, this message translates to:
  /// **'The send was interrupted'**
  String get failInterruptedTitle;

  /// No description provided for @yourDomains.
  ///
  /// In en, this message translates to:
  /// **'Your domains'**
  String get yourDomains;

  /// No description provided for @domainsReorderHint.
  ///
  /// In en, this message translates to:
  /// **'Touch and hold a domain to move it in the list.'**
  String get domainsReorderHint;

  /// No description provided for @addShort.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addShort;

  /// No description provided for @domainActions.
  ///
  /// In en, this message translates to:
  /// **'Actions for this domain'**
  String get domainActions;

  /// No description provided for @saveAndTest.
  ///
  /// In en, this message translates to:
  /// **'Save and test'**
  String get saveAndTest;

  /// No description provided for @securityShortStarttls.
  ///
  /// In en, this message translates to:
  /// **'STARTTLS'**
  String get securityShortStarttls;

  /// No description provided for @securityShortTls.
  ///
  /// In en, this message translates to:
  /// **'Direct TLS'**
  String get securityShortTls;

  /// No description provided for @securityShortNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get securityShortNone;

  /// No description provided for @sectionDefaultChoice.
  ///
  /// In en, this message translates to:
  /// **'Chosen by default'**
  String get sectionDefaultChoice;

  /// No description provided for @suggestedSender.
  ///
  /// In en, this message translates to:
  /// **'Suggested address and name'**
  String get suggestedSender;

  /// No description provided for @replyToRow.
  ///
  /// In en, this message translates to:
  /// **'Reply address'**
  String get replyToRow;

  /// No description provided for @timeoutRow.
  ///
  /// In en, this message translates to:
  /// **'Waiting time'**
  String get timeoutRow;

  /// No description provided for @timeoutValue.
  ///
  /// In en, this message translates to:
  /// **'{seconds} seconds'**
  String timeoutValue(int seconds);

  /// No description provided for @nothingSet.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get nothingSet;

  /// No description provided for @domainMenuNote.
  ///
  /// In en, this message translates to:
  /// **'Ready-made identities (addresses and names) and “Delete” are in the ⋮ menu.'**
  String get domainMenuNote;

  /// No description provided for @testingTitle.
  ///
  /// In en, this message translates to:
  /// **'Testing the connection…'**
  String get testingTitle;

  /// No description provided for @testNoMail.
  ///
  /// In en, this message translates to:
  /// **'No mail is sent during the test.'**
  String get testNoMail;

  /// No description provided for @stepConnectServer.
  ///
  /// In en, this message translates to:
  /// **'Connecting to the server'**
  String get stepConnectServer;

  /// No description provided for @stepEncrypting.
  ///
  /// In en, this message translates to:
  /// **'Encrypting the connection'**
  String get stepEncrypting;

  /// No description provided for @domainSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Domain saved'**
  String get domainSavedTitle;

  /// No description provided for @domainSavedBody.
  ///
  /// In en, this message translates to:
  /// **'The connection works. No mail was sent.'**
  String get domainSavedBody;

  /// No description provided for @domainNotSavedYet.
  ///
  /// In en, this message translates to:
  /// **'The domain is not saved yet.'**
  String get domainNotSavedYet;

  /// No description provided for @fixSettings.
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get fixSettings;

  /// No description provided for @saveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get saveAnyway;

  /// No description provided for @finished.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get finished;

  /// No description provided for @authMethodChoose.
  ///
  /// In en, this message translates to:
  /// **'Authentication method'**
  String get authMethodChoose;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
