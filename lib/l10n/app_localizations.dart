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

  /// No description provided for @signatureNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get signatureNone;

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
