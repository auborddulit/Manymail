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

  @override
  String get sectionSending => 'Envoi';

  @override
  String get sectionHistory => 'Historique';

  @override
  String get sectionSecurity => 'Sécurité';

  @override
  String get sectionAppearance => 'Apparence';

  @override
  String get sectionLanguage => 'Langue';

  @override
  String get sectionMyData => 'Mes données';

  @override
  String get sectionTheApp => 'L\'appli';

  @override
  String get defaultDomain => 'Domaine par défaut';

  @override
  String get defaultDomainNone => 'Aucun pour l\'instant';

  @override
  String defaultDomainFirst(Object label) {
    return '$label (le premier)';
  }

  @override
  String get signature => 'Signature';

  @override
  String get signatureHelp => 'Ajoutée en bas des nouveaux mails';

  @override
  String get signatureNone => 'Aucune';

  @override
  String get signatureDialogHelp =>
      'Ajoutée à chaque nouveau mail, où tu peux encore la modifier';

  @override
  String get startRich => 'Commencer en texte enrichi';

  @override
  String get startRichHelp =>
      'Désactivé, les nouveaux mails sont en texte simple';

  @override
  String get warnAbove => 'Prévenir au-delà de';

  @override
  String megabytes(Object count) {
    return '$count Mo';
  }

  @override
  String get keepSent => 'Garder les mails envoyés';

  @override
  String get keepForever => 'Toujours';

  @override
  String keepDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get keepOneYear => 'Un an';

  @override
  String get keepAttachments => 'Garder les pièces jointes envoyées';

  @override
  String get keepAttachmentsHelp => 'Pour pouvoir renvoyer un mail en entier';

  @override
  String prunedBanner(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anciens mails envoyés effacés',
      one: '1 ancien mail envoyé effacé',
    );
    return '$_temp0';
  }

  @override
  String get lockApp => 'Verrouiller l\'appli';

  @override
  String get lockAppHelp => 'Empreinte ou code du téléphone à l\'ouverture';

  @override
  String get theme => 'Thème';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get themeHelp =>
      '« Système » suit le mode clair ou sombre du téléphone.';

  @override
  String get accent => 'Couleur d\'accent';

  @override
  String get accentSystem => 'Système';

  @override
  String get accentTeal => 'Sarcelle';

  @override
  String get accentBlue => 'Bleu';

  @override
  String get accentPlum => 'Prune';

  @override
  String get accentCopper => 'Cuivre';

  @override
  String get accentOchre => 'Ocre';

  @override
  String get accentGreen => 'Vert';

  @override
  String get accentHelpSystem => 'Système · la couleur de ton fond d\'écran';

  @override
  String get accentHelpNoSystem =>
      'Système · sarcelle, ton téléphone ne donne pas de couleur';

  @override
  String get languageSystem => 'Système';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageEnglish => 'English';

  @override
  String get backup => 'Sauvegarder';

  @override
  String get backupHelp => 'Fichier chiffré, mots de passe compris';

  @override
  String get backupPlain => 'Sauvegarder sans chiffrement';

  @override
  String get backupPlainHelp => 'Sans les mots de passe';

  @override
  String get restore => 'Restaurer';

  @override
  String get restoreHelp => 'Depuis un fichier de sauvegarde MailGyver';

  @override
  String get about => 'À propos';

  @override
  String versionFooter(Object version) {
    return 'MailGyver $version · GPL-3.0';
  }

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get continueLabel => 'Continuer';

  @override
  String get close => 'Fermer';

  @override
  String get passphraseChooseTitle => 'Choisis une phrase secrète';

  @override
  String get passphraseChooseMessage =>
      'La sauvegarde est verrouillée par cette phrase. Sans elle, personne ne peut ouvrir le fichier, pas même toi.';

  @override
  String get passphrase => 'Phrase secrète';

  @override
  String get passphraseRepeat => 'Répète la phrase secrète';

  @override
  String get passphraseEmpty => 'Tape une phrase secrète.';

  @override
  String get passphraseMismatch => 'Les deux ne sont pas pareilles.';

  @override
  String get passphraseAskMessage =>
      'Cette sauvegarde est chiffrée. Tape sa phrase secrète.';

  @override
  String get encrypting => 'Chiffrement…';

  @override
  String get backupCancelled => 'Sauvegarde annulée. Rien n\'a été écrit.';

  @override
  String get backupFailed =>
      'La sauvegarde n\'a pas pu être écrite. Réessaie, ou choisis un autre dossier.';

  @override
  String get plainConfirmTitle => 'Sauvegarder sans chiffrement ?';

  @override
  String get plainConfirmBody =>
      'Toute personne qui a le fichier peut le lire, donc les mots de passe n\'y sont pas. Après la restauration, tu retaperas chaque mot de passe.';

  @override
  String get plainConfirmButton => 'Sauvegarder sans les mots de passe';

  @override
  String get savedTitle => 'Sauvegarde enregistrée';

  @override
  String get savedPlainNote => 'Les mots de passe n\'y sont pas.';

  @override
  String get saveSheetTitle => 'Enregistrer la sauvegarde MailGyver';

  @override
  String restoreTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restaurer $count domaines ?',
      one: 'Restaurer 1 domaine ?',
    );
    return '$_temp0';
  }

  @override
  String get restoreNoPasswords =>
      'Ce fichier n\'a pas de mots de passe. Tu les retaperas après la restauration.';

  @override
  String get restoreMerge => 'Ajouter';

  @override
  String get restoreMergeHelp =>
      'Garder tes domaines et ajouter ceux du fichier.';

  @override
  String get restoreReplace => 'Tout remplacer';

  @override
  String get restoreReplaceHelp =>
      'Effacer d\'abord tous les domaines, identités et mots de passe enregistrés.';

  @override
  String restoredBanner(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count domaines restaurés',
      one: '1 domaine restauré',
    );
    return '$_temp0';
  }

  @override
  String get problemNotMailGyver =>
      'Ce fichier n\'est pas une sauvegarde MailGyver. Choisis un autre fichier.';

  @override
  String get problemWrongPassphrase =>
      'Phrase secrète fausse, ou fichier modifié après la sauvegarde. Réessaie.';

  @override
  String get problemDamaged =>
      'Cette sauvegarde n\'a pas pu être lue. Elle est peut-être abîmée : essaie une autre copie.';

  @override
  String get tagline => 'Un trombone, un élastique, et la lettre part.';

  @override
  String get version => 'Version';

  @override
  String get whatsNew => 'Quoi de neuf';

  @override
  String get internetTitle => 'Ce que l\'appli envoie sur Internet';

  @override
  String get internetServers => 'Tes serveurs d\'envoi';

  @override
  String get internetServersHelp =>
      'Seulement quand tu envoies un mail ou testes la connexion.';

  @override
  String get internetImages => 'Les images de tes newsletters';

  @override
  String get internetImagesHelp =>
      'Seulement dans la vignette et l\'aperçu : elles viennent de leurs sites.';

  @override
  String get internetNothingElse =>
      'Rien d\'autre : pas de statistiques, pas de pistage, pas de rapport de plantage. Tes mots de passe restent dans le coffre-fort d\'Android.';

  @override
  String get licence => 'Licence';

  @override
  String get licenceHelp => 'Logiciel libre, sans garantie';

  @override
  String get sourceCode => 'Code source';

  @override
  String get author => 'Auteur';

  @override
  String get libraries => 'Bibliothèques';

  @override
  String get librariesHelp => 'Chacune avec sa licence';

  @override
  String get creditFork => 'D\'après Manymail, de Bunny Pranav';

  @override
  String get creditFont => 'Police Outfit · licence SIL OFL';

  @override
  String linkNotOpened(Object url) {
    return 'Aucune appli n\'a pu ouvrir ce lien : $url';
  }
}
