// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appNameStart => 'Mail';

  @override
  String get appNameEnd => 'Gyver';

  @override
  String get settings => 'Settings';

  @override
  String get back => 'Back';

  @override
  String get tabWrite => 'Write';

  @override
  String get tabDrafts => 'Drafts';

  @override
  String get tabOutbox => 'To send';

  @override
  String get tabSent => 'Sent';

  @override
  String get sendingDomains => 'Sending domains';

  @override
  String get sendingDomainsHelp => 'Your servers and your addresses';

  @override
  String get saveDraft => 'Save as draft';

  @override
  String get discard => 'Discard';

  @override
  String get sectionSending => 'Sending';

  @override
  String get sectionHistory => 'History';

  @override
  String get sectionSecurity => 'Security';

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get sectionLanguage => 'Language';

  @override
  String get sectionMyData => 'My data';

  @override
  String get sectionTheApp => 'The app';

  @override
  String get defaultDomain => 'Default domain';

  @override
  String get defaultDomainNone => 'None yet';

  @override
  String defaultDomainFirst(Object label) {
    return '$label (the first one)';
  }

  @override
  String get signature => 'Signature';

  @override
  String get signatureHelp => 'Added at the bottom of new mails';

  @override
  String get signatureNone => 'None';

  @override
  String get signatureDialogHelp =>
      'Added to each new mail, where you can still change it';

  @override
  String get startRich => 'Start in rich text';

  @override
  String get startRichHelp => 'Off, new mails are plain text only';

  @override
  String get warnAbove => 'Warn above';

  @override
  String megabytes(Object count) {
    return '$count MB';
  }

  @override
  String get keepSent => 'Keep sent mails';

  @override
  String get keepForever => 'Forever';

  @override
  String keepDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get keepOneYear => 'One year';

  @override
  String get keepAttachments => 'Keep sent attachments';

  @override
  String get keepAttachmentsHelp => 'To resend a mail in full';

  @override
  String prunedBanner(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count older sent mails erased',
      one: '1 older sent mail erased',
    );
    return '$_temp0';
  }

  @override
  String get lockApp => 'Lock the app';

  @override
  String get lockAppHelp => 'Fingerprint or phone code when opening';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeHelp => '“System” follows the phone\'s light or dark mode.';

  @override
  String get accent => 'Accent colour';

  @override
  String get accentSystem => 'System';

  @override
  String get accentTeal => 'Teal';

  @override
  String get accentBlue => 'Blue';

  @override
  String get accentPlum => 'Plum';

  @override
  String get accentCopper => 'Copper';

  @override
  String get accentOchre => 'Ochre';

  @override
  String get accentGreen => 'Green';

  @override
  String get accentHelpSystem => 'System · your wallpaper\'s colour';

  @override
  String get accentHelpNoSystem => 'System · teal, your phone gives no colour';

  @override
  String get languageSystem => 'System';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageEnglish => 'English';

  @override
  String get backup => 'Back up';

  @override
  String get backupHelp => 'Encrypted file, passwords included';

  @override
  String get backupPlain => 'Back up without encryption';

  @override
  String get backupPlainHelp => 'Without the passwords';

  @override
  String get restore => 'Restore';

  @override
  String get restoreHelp => 'From a MailGyver backup file';

  @override
  String get about => 'About';

  @override
  String versionFooter(Object version) {
    return 'MailGyver $version · GPL-3.0';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get continueLabel => 'Continue';

  @override
  String get close => 'Close';

  @override
  String get passphraseChooseTitle => 'Choose a passphrase';

  @override
  String get passphraseChooseMessage =>
      'The backup is locked with this passphrase. Without it, nobody can open the file, not even you.';

  @override
  String get passphrase => 'Passphrase';

  @override
  String get passphraseRepeat => 'Repeat the passphrase';

  @override
  String get passphraseEmpty => 'Type a passphrase.';

  @override
  String get passphraseMismatch => 'The two are not the same.';

  @override
  String get passphraseAskMessage =>
      'This backup is encrypted. Type its passphrase.';

  @override
  String get encrypting => 'Encrypting…';

  @override
  String get backupCancelled => 'Backup cancelled. Nothing was written.';

  @override
  String get backupFailed =>
      'The backup could not be written. Try again, or choose another folder.';

  @override
  String get plainConfirmTitle => 'Back up without encryption?';

  @override
  String get plainConfirmBody =>
      'Anyone who gets the file can read it, so the passwords stay out. After restoring, you will type each password again.';

  @override
  String get plainConfirmButton => 'Back up without passwords';

  @override
  String get savedTitle => 'Backup saved';

  @override
  String get savedPlainNote => 'The passwords are not in it.';

  @override
  String get saveSheetTitle => 'Save the MailGyver backup';

  @override
  String restoreTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restore $count domains?',
      one: 'Restore 1 domain?',
    );
    return '$_temp0';
  }

  @override
  String get restoreNoPasswords =>
      'This file has no passwords. You will type each one after restoring.';

  @override
  String get restoreMerge => 'Add';

  @override
  String get restoreMergeHelp =>
      'Keep your domains and add the ones from the file.';

  @override
  String get restoreReplace => 'Replace everything';

  @override
  String get restoreReplaceHelp =>
      'Erase every domain, identity and saved password first.';

  @override
  String restoredBanner(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count domains restored',
      one: '1 domain restored',
    );
    return '$_temp0';
  }

  @override
  String get problemNotMailGyver =>
      'This file is not a MailGyver backup. Choose another file.';

  @override
  String get problemWrongPassphrase =>
      'Wrong passphrase, or the file was changed after the backup. Try again.';

  @override
  String get problemDamaged =>
      'This backup could not be read. It may be damaged: try another copy.';

  @override
  String get tagline => 'A paperclip, a rubber band, and off it goes.';

  @override
  String get version => 'Version';

  @override
  String get whatsNew => 'What\'s new';

  @override
  String get internetTitle => 'What the app sends over the Internet';

  @override
  String get internetServers => 'Your sending servers';

  @override
  String get internetServersHelp =>
      'Only when you send a mail or test the connection.';

  @override
  String get internetImages => 'Your newsletters\' images';

  @override
  String get internetImagesHelp =>
      'Only in the thumbnail and the preview: they come from their own websites.';

  @override
  String get internetNothingElse =>
      'Nothing else: no statistics, no tracking, no crash reports. Your passwords stay in Android\'s vault.';

  @override
  String get licence => 'Licence';

  @override
  String get licenceHelp => 'Free software, with no warranty';

  @override
  String get sourceCode => 'Source code';

  @override
  String get author => 'Author';

  @override
  String get libraries => 'Libraries';

  @override
  String get librariesHelp => 'Each with its licence';

  @override
  String get creditFork => 'Based on Manymail, by Bunny Pranav';

  @override
  String get creditFont => 'Outfit font · SIL Open Font License';

  @override
  String linkNotOpened(Object url) {
    return 'No app could open this link: $url';
  }
}
