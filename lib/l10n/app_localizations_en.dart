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

  @override
  String get securityNone => 'None (not encrypted)';

  @override
  String get securityImplicitTls => 'Implicit TLS (SSL)';

  @override
  String get authAuto => 'Automatic';

  @override
  String get authNone => 'No sign-in';

  @override
  String get statusDraft => 'Draft';

  @override
  String get statusQueued => 'Waiting';

  @override
  String get statusSending => 'Sending';

  @override
  String get statusSent => 'Sent';

  @override
  String get statusFailed => 'Not sent';

  @override
  String get stageConnect => 'Connection';

  @override
  String get stageGreeting => 'Server greeting';

  @override
  String get stageAuthenticate => 'Sign-in';

  @override
  String get stageSender => 'Sender (MAIL FROM)';

  @override
  String get stageRecipient => 'Recipient (RCPT TO)';

  @override
  String get stageData => 'Message';

  @override
  String get stageQuit => 'Disconnect';

  @override
  String get domainAdd => 'Add a domain';

  @override
  String get domainEdit => 'Edit the domain';

  @override
  String get identities => 'Identities';

  @override
  String get sectionIdentity => 'Identity';

  @override
  String get domainLabel => 'Name';

  @override
  String get domainLabelHelp => 'Shown when writing, e.g. “newsletter”';

  @override
  String get domainLabelMissing => 'Give this domain a name.';

  @override
  String get domainField => 'Domain';

  @override
  String get domainFieldHelp => 'Used to build the From address';

  @override
  String get domainMissing => 'Type a domain.';

  @override
  String get domainInvalid =>
      'This does not look like a domain, such as example.org.';

  @override
  String get sectionSmtpServer => 'Sending server (SMTP)';

  @override
  String get host => 'Server';

  @override
  String get hostMissing => 'Type the server\'s address.';

  @override
  String get securityField => 'Encryption';

  @override
  String get port => 'Port';

  @override
  String portHelp(Object port, Object security) {
    return 'Usual for $security: $port';
  }

  @override
  String get portInvalid => 'Type a port between 1 and 65535.';

  @override
  String get unencryptedWarning =>
      'This connection is not encrypted. Everything sent over it, your password included, can be read on the way.';

  @override
  String get sectionAuthentication => 'Sign-in';

  @override
  String get authHelp =>
      'These details only open the connection. They do not limit which address you can send from.';

  @override
  String get authMethod => 'Method';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get passwordHelpNew =>
      'Kept in Android\'s vault, never in the app\'s database';

  @override
  String get passwordHelpReplace => 'Will be replaced when you save';

  @override
  String get passwordHelpKeep => 'Leave empty to keep the saved password';

  @override
  String get domainIsDefault => 'Default domain';

  @override
  String get domainIsDefaultHelp => 'Chosen first when you write a mail';

  @override
  String get advanced => 'Advanced';

  @override
  String get defaultAlias => 'Default alias';

  @override
  String get defaultAliasHelp =>
      'Filled in when you write; you can still change it there';

  @override
  String get defaultDisplayName => 'Default display name';

  @override
  String get defaultReplyTo => 'Default reply address (Reply-To)';

  @override
  String get timeoutSeconds => 'Connection timeout (seconds)';

  @override
  String get allowBadCertificates => 'Accept invalid certificates';

  @override
  String get allowBadCertificatesHelp =>
      'Accepts expired, self-signed or mismatched certificates. This removes TLS\'s protection against a hijacked connection.';

  @override
  String get allowBadCertificatesWarning =>
      'With this on, the app cannot tell the real server from one pretending to be it.';

  @override
  String get testConnection => 'Test the connection';

  @override
  String get domains => 'Sending domains';

  @override
  String get defaultChip => 'Default';

  @override
  String get cleartextWarning => 'The password would travel unencrypted';

  @override
  String get edit => 'Edit';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get makeDefault => 'Make default';

  @override
  String get delete => 'Delete';

  @override
  String deleteDomainTitle(Object name) {
    return 'Delete “$name”?';
  }

  @override
  String get deleteDomainBody =>
      'Its identities and its saved password will be erased too.';

  @override
  String deleteDomainUsed(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count mails (drafts, waiting or sent) use this domain. They will be kept, but can no longer be sent.',
      one: '1 mail (draft, waiting or sent) uses this domain. It will be kept, but can no longer be sent.',
    );
    return '$_temp0';
  }

  @override
  String get noDomainsTitle => 'No domain yet';

  @override
  String get noDomainsBody =>
      'Add a domain and its sending server. You choose the part before the @ each time you write a mail.';

  @override
  String get domainsNotLoaded =>
      'The domains could not be loaded. Close the app and open it again.';

  @override
  String get identityAdd => 'Add an identity';

  @override
  String get identityNew => 'New identity';

  @override
  String get identityEdit => 'Edit the identity';

  @override
  String get noIdentities =>
      'No identity saved.\n\nAn identity is a shortcut that fills in the address and the name when you write a mail. You can always type something else.';

  @override
  String get identityName => 'Name of the identity';

  @override
  String get identityNameHelp => 'Shown on the shortcut, e.g. “Invoices”';

  @override
  String get identityNameMissing => 'Give this identity a name.';

  @override
  String get alias => 'Alias';

  @override
  String get aliasMissing => 'Type an alias.';

  @override
  String get displayName => 'Display name';

  @override
  String get replyToOptional => 'Reply address, Reply-To (optional)';

  @override
  String get signatureOverride => 'Own signature (optional)';

  @override
  String get signatureOverrideHelp =>
      'Replaces the usual signature for this identity';

  @override
  String get fromPreview => 'The sender will read';

  @override
  String get loadFailed =>
      'This could not be loaded. Close the app and open it again.';

  @override
  String get cleartextSentTitle => 'Password sent unencrypted';

  @override
  String get cleartextSentBody =>
      'This server accepted your password over a connection without TLS. Anyone on the way could read it.';

  @override
  String get whatItMeans => 'What this usually means';

  @override
  String get serverCapabilities => 'What the server can do';

  @override
  String capabilitiesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capabilities',
      one: '1 capability',
    );
    return '$_temp0';
  }

  @override
  String get transcriptTitle => 'Technical details (SMTP exchange)';

  @override
  String get transcriptHelp => 'Passwords are hidden';

  @override
  String get testSucceeded => 'Connection works';

  @override
  String get testSucceededBody =>
      'The server accepted the connection and these details. No mail was sent.';

  @override
  String stageFailed(Object stage) {
    return 'Failed at: $stage';
  }

  @override
  String get unknownError =>
      'Something went wrong, with no explanation from the server.';

  @override
  String milliseconds(Object count) {
    return '$count ms';
  }

  @override
  String get transcriptEmpty => '(nothing recorded)';

  @override
  String get transcriptCopied => 'Details copied';

  @override
  String get copy => 'Copy';
}
