// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appNameStart => 'Mail';

  @override
  String get appNameEnd => 'Gyver';

  @override
  String get settings => 'Réglages';

  @override
  String get back => 'Retour';

  @override
  String get tabWrite => 'Écrire';

  @override
  String get tabDrafts => 'Brouillons';

  @override
  String get tabOutbox => 'À envoyer';

  @override
  String get tabSent => 'Envoyés';

  @override
  String get sendingDomains => 'Domaines d\'envoi';

  @override
  String get sendingDomainsHelp => 'Tes serveurs et tes adresses';

  @override
  String get saveDraft => 'Ranger dans les brouillons';

  @override
  String get discard => 'Effacer';
}
