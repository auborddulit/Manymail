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
}
