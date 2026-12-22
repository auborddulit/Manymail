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
  String get transcriptTitle => 'Technical details (SMTP exchange)';

  @override
  String get transcriptHelp => 'Passwords are hidden';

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

  @override
  String sharedFilesAdded(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shared files attached',
      one: '1 shared file attached',
    );
    return '$_temp0';
  }

  @override
  String get sharedTextAdded => 'Shared text added';

  @override
  String get movedBackToDrafts => 'Moved back to drafts while you edit it';

  @override
  String get beingSentNoChanges =>
      'This mail is leaving right now: changes will not be kept.';

  @override
  String get toPlainTitle => 'Switch to plain text?';

  @override
  String get toPlainBody =>
      'Formatting, links and images in the text will be removed. The text itself stays.';

  @override
  String get toRichTitle => 'Switch back to rich text?';

  @override
  String get toRichBody =>
      'Your changes stay, but the earlier formatting, links and images cannot come back.';

  @override
  String get switchLabel => 'Switch';

  @override
  String get useHtmlFile => 'Use an HTML file';

  @override
  String get fileUnreadable => 'This file could not be read. Try another one.';

  @override
  String get htmlTooLarge =>
      'This file is larger than 5 MB. Choose a lighter one.';

  @override
  String get htmlNotHtml =>
      'This file is not an HTML page. Choose a .html file.';

  @override
  String get replaceTextTitle => 'Replace the text with this file?';

  @override
  String get replaceTextBody =>
      'What you typed in the mail will be replaced by the HTML file.';

  @override
  String get replace => 'Replace';

  @override
  String get removeHtmlTitle => 'Remove the HTML file?';

  @override
  String get removeHtmlBody =>
      'The mail goes back to an empty text that you write yourself.';

  @override
  String get remove => 'Remove';

  @override
  String get attachFiles => 'Attach files';

  @override
  String get insertImage => 'Insert an image';

  @override
  String get chooseDomainFirst => 'Choose a domain to send from.';

  @override
  String get addRecipientFirst => 'Add at least one recipient.';

  @override
  String get savedToDrafts => 'Saved in Drafts';

  @override
  String get discardTitle => 'Erase this mail?';

  @override
  String get discardBody =>
      'It will not be kept, and you start again from an empty mail.';

  @override
  String get to => 'To';

  @override
  String get cc => 'Cc';

  @override
  String get bcc => 'Bcc';

  @override
  String get showCcBcc => 'Cc/Bcc';

  @override
  String get hideCcBcc => 'Hide Cc/Bcc';

  @override
  String get subject => 'Subject';

  @override
  String get replyTo => 'Reply-To';

  @override
  String get replyToHelp => 'Where replies should go instead';

  @override
  String get send => 'Send';

  @override
  String get sending => 'Sending…';

  @override
  String get replyToAndHeaders => 'Reply address and custom headers';

  @override
  String get noDomainsCompose =>
      'Add a domain and its sending server before writing a mail.';

  @override
  String sizeBytes(Object count) {
    return '$count B';
  }

  @override
  String sizeKb(Object value) {
    return '$value KB';
  }

  @override
  String sizeMb(Object value) {
    return '$value MB';
  }

  @override
  String sizeGb(Object value) {
    return '$value GB';
  }

  @override
  String get aliasEmpty => 'The alias is empty';

  @override
  String aliasTooLong(Object count) {
    return 'The alias is longer than $count characters';
  }

  @override
  String get aliasLeadingDot => 'Cannot start with a dot';

  @override
  String get aliasTrailingDot => 'Cannot end with a dot';

  @override
  String get aliasDoubleDot => 'Cannot have two dots in a row';

  @override
  String aliasBadCharacter(Object character) {
    return '“$character” is not allowed here';
  }

  @override
  String get headerMalformed =>
      'Not a valid header name. Use letters, digits and hyphens.';

  @override
  String headerReserved(Object name) {
    return '“$name” is set by the app and cannot be changed here.';
  }

  @override
  String headerDuplicated(Object name) {
    return '“$name” already has its own field above. Setting both would send it twice.';
  }

  @override
  String get headerValueMissing => 'Give the header a value.';

  @override
  String get headerName => 'Header';

  @override
  String get headerValue => 'Value';

  @override
  String get headerAdd => 'Add the header';

  @override
  String get headerHelp =>
      'X-* headers, In-Reply-To, References, List-Unsubscribe and Sender are fine. From, To, Subject, Date and Content-* are filled in by the app.';

  @override
  String get htmlEmailKicker => 'HTML NEWSLETTER';

  @override
  String get htmlFile => 'HTML file';

  @override
  String onlineImages(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count online images',
      one: '1 online image',
    );
    return '$_temp0';
  }

  @override
  String brokenImages(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count images will not show: only https:// links reach your readers.',
      one: '1 image will not show: only https:// links reach your readers.',
    );
    return '$_temp0';
  }

  @override
  String get preview => 'Preview';

  @override
  String get htmlNotEditable =>
      'The text cannot be changed here: fix the file, then “Replace”.';

  @override
  String get textVersion => 'Text version';

  @override
  String get htmlVersion => 'HTML version';

  @override
  String get attachments => 'Attachments';

  @override
  String get inlineMark => 'in the text';

  @override
  String attachmentsTooLarge(Object limit, Object total) {
    return 'These attachments weigh $total. Many servers refuse mails above $limit, so this one may come back.';
  }

  @override
  String get from => 'From';

  @override
  String get address => 'Address';

  @override
  String get chooseDomain => 'Choose a domain';

  @override
  String get recipientsWillSee => 'Recipients will see';

  @override
  String get message => 'Message';

  @override
  String get rich => 'Rich';

  @override
  String get plain => 'Plain';

  @override
  String get writeYourMessage => 'Write your mail…';

  @override
  String get addressHint => 'name@example.org';

  @override
  String get addressInvalid => 'This does not look like a valid address';

  @override
  String inlineImage(Object reference) {
    return 'Image in the text · $reference';
  }

  @override
  String get noRecipients => 'No recipient';

  @override
  String toRecipient(Object address) {
    return 'to $address';
  }

  @override
  String toRecipients(Object address, Object count) {
    return 'to $address +$count';
  }

  @override
  String get noSubject => '(no subject)';

  @override
  String delaySeconds(Object count) {
    return '$count s';
  }

  @override
  String delayMinutes(Object count) {
    return '$count min';
  }

  @override
  String delayHours(Object count) {
    return '$count h';
  }

  @override
  String get draftDeleted => 'Draft erased';

  @override
  String get undo => 'Undo';

  @override
  String get noDraftsTitle => 'No draft';

  @override
  String get noDraftsBody =>
      'Whatever you start writing is kept here on its own.';

  @override
  String attempts(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attempts',
      one: '1 attempt',
    );
    return '$_temp0';
  }

  @override
  String get serverSaid => 'The server answered';

  @override
  String get lastAttemptFailed => 'The last attempt did not work';

  @override
  String get retryNow => 'Try again now';

  @override
  String get backToDrafts => 'Stop and put back in drafts';

  @override
  String get retryStopped => 'No more automatic attempts: try again yourself';

  @override
  String get willSendWhenOnline =>
      'Will leave as soon as there is a connection';

  @override
  String get dueNow => 'Leaving now';

  @override
  String nextAttemptIn(Object delay) {
    return 'Next attempt in $delay';
  }

  @override
  String get sentBanner => 'Sent';

  @override
  String get stillFailing => 'Still not sent';

  @override
  String get noOutboxTitle => 'Nothing waiting';

  @override
  String get noOutboxBody =>
      'Mails that could not leave wait here instead of being lost.';

  @override
  String get clearSentLog => 'Clear the sent list';

  @override
  String get searchSent => 'Search a sender, recipient, subject or text';

  @override
  String get clearSentTitle => 'Clear the sent list?';

  @override
  String get clearSentBody =>
      'Every entry on this phone is erased. Mails that already left are not called back.';

  @override
  String get clear => 'Clear';

  @override
  String get nothingMatches => 'Nothing matches';

  @override
  String get nothingSentTitle => 'Nothing sent yet';

  @override
  String get nothingSentBody =>
      'The mails you send are listed here, with the address each one left from.';

  @override
  String get writeMail => 'Write a mail';

  @override
  String get bccNote =>
      'Delivered through the envelope only, never in the headers.';

  @override
  String get sentAt => 'Sent';

  @override
  String get server => 'Server';

  @override
  String get serverResponse => 'Server\'s answer';

  @override
  String get emptyBody => '(empty)';

  @override
  String get resend => 'Send again';

  @override
  String get deleteEntry => 'Erase this entry';

  @override
  String get unlockReason => 'Unlock MailGyver';

  @override
  String get notUnlocked => 'Not unlocked. Try again.';

  @override
  String get cannotAuthenticate =>
      'This phone could not check who you are. Check its screen lock in Android\'s settings.';

  @override
  String get locked => 'MailGyver is locked';

  @override
  String get unlock => 'Unlock';

  @override
  String copyName(Object name) {
    return '$name (copy)';
  }

  @override
  String get failNetworkTitle => 'No network, or the server cannot be reached';

  @override
  String get failNetworkAdvice =>
      'Check that the phone is online. If it is, the server may be down for a while.';

  @override
  String get failBusyTitle => 'The server is busy for now';

  @override
  String get failBusyAdvice =>
      'This kind of answer is temporary: the mail will try again on its own.';

  @override
  String get failTlsTitle => 'The secure connection failed';

  @override
  String get failTlsAdvice =>
      'The server\'s certificate could not be checked. If it is your own server with a home-made certificate, you can allow it in the domain settings, knowing that it removes a protection.';

  @override
  String get failSenderTitle => 'The server refused the sending address';

  @override
  String get failLoginTitle => 'Username or password refused';

  @override
  String get failLoginAdvice =>
      'Check them in the domain settings. Some providers ask for an app password instead of the usual one.';

  @override
  String get failRecipientsTitle => 'The server refused the recipients';

  @override
  String get failRecipientsAdvice => 'Check the addresses in “To”.';

  @override
  String get failMessageTitle => 'The server refused the mail';

  @override
  String get failMessageAdvice =>
      'It may be too heavy, or seen as unwanted. Read the server\'s answer below.';

  @override
  String get failMaybeSentTitle => 'Not sure whether it left';

  @override
  String get failMaybeSentAdvice =>
      'The connection dropped just after the mail went out. Ask a recipient before sending it again, so nobody gets it twice.';

  @override
  String get failAlreadySendingTitle => 'This mail is already leaving';

  @override
  String get failAlreadySendingAdvice =>
      'Wait a moment, then look in “To send” or “Sent”.';

  @override
  String get failDomainMissingTitle => 'The sending domain no longer exists';

  @override
  String get failDomainMissingAdvice => 'Choose another domain in “From”.';

  @override
  String get failNoRecipientsTitle => 'No recipient';

  @override
  String get failUnsafeAddressTitle => 'An address holds forbidden characters';

  @override
  String failUnsafeAddressAdvice(Object address) {
    return 'Remove spaces and angle brackets from: $address';
  }

  @override
  String get failOtherTitle => 'The mail could not leave';

  @override
  String get failOtherAdvice =>
      'Read the server\'s answer, or the technical details.';

  @override
  String get sheetSendingTitle => 'Sending…';

  @override
  String get stepConnecting => 'Connection';

  @override
  String get stepIdentifying => 'Identification';

  @override
  String get stepAwaitingReply => 'Server\'s answer';

  @override
  String get sheetCanLeave => 'You can leave the app: sending goes on.';

  @override
  String get sentTitle => 'Mail sent';

  @override
  String sentPartial(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count addresses were refused:',
      one: '1 address was refused:',
    );
    return '$_temp0';
  }

  @override
  String get writeNewMail => 'Write a new mail';

  @override
  String get seeInSent => 'See in Sent';

  @override
  String get notYetTitle => 'Not gone yet';

  @override
  String get notYetStopped =>
      'It is kept in “To send”. Automatic attempts have stopped: try again yourself.';

  @override
  String get ok => 'OK';

  @override
  String get editMail => 'Edit the mail';

  @override
  String get technicalDetails => 'Technical details';

  @override
  String get hideDetails => 'Hide details';

  @override
  String get sentBody => 'The server accepted it.';

  @override
  String get sentListNote =>
      'If it is a moderated mailing list (Sympa…), it will send you a mail to approve the distribution.';

  @override
  String get notYetBody =>
      'It is kept in “To send” and will leave on its own. You have nothing to do.';

  @override
  String failSenderAdvice(Object address) {
    return 'Check that $address is allowed to send with this account, or pick another address in “From”. The app sent it exactly as you typed it.';
  }

  @override
  String stepConnectingTo(Object host) {
    return 'Connection to $host';
  }

  @override
  String get stepSending => 'Sending the mail';

  @override
  String get serverAnswered => 'What it answered:';

  @override
  String get suggestUsed => 'Already used';

  @override
  String get suggestContacts => 'Contacts';

  @override
  String lastSentOn(Object date) {
    return 'Last sent on $date';
  }

  @override
  String get pickContact => 'Choose from contacts';

  @override
  String get suggestContactsSetting => 'Suggest my contacts';

  @override
  String get suggestContactsSettingHelp =>
      'While typing an address. Nothing leaves the phone.';

  @override
  String get contactsDenied =>
      'Android did not allow the contacts. You can allow them in the phone settings, under Apps, MailGyver.';

  @override
  String get contactsPromptTitle => 'Suggest your contacts too?';

  @override
  String get contactsPromptBody =>
      'While you type an address, the app can search your contacts. They stay on the phone: nothing is sent.';

  @override
  String get later => 'Later';

  @override
  String get allow => 'Allow';

  @override
  String get contactsLater => 'You can turn it on in Settings, under Sending.';

  @override
  String get chooseSenderAddress => 'Choose the sending address';

  @override
  String get senderTitle => 'Sending address';

  @override
  String get failInterruptedTitle => 'The send was interrupted';

  @override
  String get yourDomains => 'Your domains';

  @override
  String get domainsReorderHint =>
      'Touch and hold a domain to move it in the list.';

  @override
  String get addShort => 'Add';

  @override
  String get domainActions => 'Actions for this domain';

  @override
  String get saveAndTest => 'Save and test';

  @override
  String get securityShortStarttls => 'STARTTLS';

  @override
  String get securityShortTls => 'Direct TLS';

  @override
  String get securityShortNone => 'None';

  @override
  String get sectionDefaultChoice => 'Chosen by default';

  @override
  String get suggestedSender => 'Suggested address and name';

  @override
  String get replyToRow => 'Reply address';

  @override
  String get timeoutRow => 'Waiting time';

  @override
  String timeoutValue(int seconds) {
    return '$seconds seconds';
  }

  @override
  String get nothingSet => 'None';

  @override
  String get domainMenuNote =>
      'Ready-made identities (addresses and names) and “Delete” are in the ⋮ menu.';

  @override
  String get testingTitle => 'Testing the connection…';

  @override
  String get testNoMail => 'No mail is sent during the test.';

  @override
  String get stepConnectServer => 'Connecting to the server';

  @override
  String get stepEncrypting => 'Encrypting the connection';

  @override
  String get domainSavedTitle => 'Domain saved';

  @override
  String get domainSavedBody => 'The connection works. No mail was sent.';

  @override
  String get domainNotSavedYet => 'The domain is not saved yet.';

  @override
  String get fixSettings => 'Fix';

  @override
  String get saveAnyway => 'Save anyway';

  @override
  String get finished => 'Done';

  @override
  String get authMethodChoose => 'Authentication method';
}
