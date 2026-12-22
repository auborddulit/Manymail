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

  @override
  String get securityNone => 'Aucune (non chiffrée)';

  @override
  String get securityImplicitTls => 'TLS direct (SSL)';

  @override
  String get authAuto => 'Automatique';

  @override
  String get authNone => 'Sans identification';

  @override
  String get statusDraft => 'Brouillon';

  @override
  String get statusQueued => 'En attente';

  @override
  String get statusSending => 'En cours d\'envoi';

  @override
  String get statusSent => 'Envoyé';

  @override
  String get statusFailed => 'Pas parti';

  @override
  String get stageConnect => 'Connexion';

  @override
  String get stageGreeting => 'Accueil du serveur';

  @override
  String get stageAuthenticate => 'Identification';

  @override
  String get stageSender => 'Expéditeur (MAIL FROM)';

  @override
  String get stageRecipient => 'Destinataire (RCPT TO)';

  @override
  String get stageData => 'Envoi du mail';

  @override
  String get stageQuit => 'Déconnexion';

  @override
  String get domainAdd => 'Ajouter un domaine';

  @override
  String get domainEdit => 'Modifier le domaine';

  @override
  String get identities => 'Identités';

  @override
  String get sectionIdentity => 'Identité';

  @override
  String get domainLabel => 'Nom';

  @override
  String get domainLabelHelp =>
      'Affiché quand tu écris, par exemple « lettre »';

  @override
  String get domainLabelMissing => 'Donne un nom à ce domaine.';

  @override
  String get domainField => 'Domaine';

  @override
  String get domainFieldHelp => 'Sert à former l\'adresse d\'envoi';

  @override
  String get domainMissing => 'Tape un domaine.';

  @override
  String get domainInvalid =>
      'Ça ne ressemble pas à un domaine, comme exemple.fr.';

  @override
  String get sectionSmtpServer => 'Serveur d\'envoi (SMTP)';

  @override
  String get host => 'Serveur';

  @override
  String get hostMissing => 'Tape l\'adresse du serveur.';

  @override
  String get securityField => 'Chiffrement';

  @override
  String get port => 'Port';

  @override
  String portHelp(Object port, Object security) {
    return 'Habituel pour $security : $port';
  }

  @override
  String get portInvalid => 'Tape un port entre 1 et 65535.';

  @override
  String get unencryptedWarning =>
      'Cette connexion n\'est pas chiffrée. Tout ce qui y passe, ton mot de passe compris, peut être lu en chemin.';

  @override
  String get sectionAuthentication => 'Identification';

  @override
  String get authHelp =>
      'Ces informations ouvrent seulement la connexion. Elles ne limitent pas l\'adresse d\'où tu peux envoyer.';

  @override
  String get authMethod => 'Méthode';

  @override
  String get username => 'Identifiant';

  @override
  String get password => 'Mot de passe';

  @override
  String get passwordHelpNew =>
      'Gardé dans le coffre-fort d\'Android, jamais dans la base de l\'appli';

  @override
  String get passwordHelpReplace => 'Sera remplacé à l\'enregistrement';

  @override
  String get passwordHelpKeep =>
      'Laisse vide pour garder le mot de passe enregistré';

  @override
  String get domainIsDefault => 'Domaine par défaut';

  @override
  String get domainIsDefaultHelp => 'Choisi d\'office quand tu écris un mail';

  @override
  String get advanced => 'Avancé';

  @override
  String get defaultAlias => 'Alias par défaut';

  @override
  String get defaultDisplayName => 'Nom affiché par défaut';

  @override
  String get defaultReplyTo => 'Adresse de réponse par défaut (Reply-To)';

  @override
  String get timeoutSeconds => 'Délai de connexion (secondes)';

  @override
  String get allowBadCertificates => 'Accepter les certificats invalides';

  @override
  String get allowBadCertificatesHelp =>
      'Accepte les certificats expirés, auto-signés ou pour un autre nom. Ça retire la protection de TLS contre une connexion détournée.';

  @override
  String get allowBadCertificatesWarning =>
      'Avec ceci activé, l\'appli ne peut pas distinguer le vrai serveur d\'un imposteur.';

  @override
  String get domains => 'Domaines d\'envoi';

  @override
  String get defaultChip => 'Par défaut';

  @override
  String get cleartextWarning => 'Le mot de passe passerait sans chiffrement';

  @override
  String get edit => 'Modifier';

  @override
  String get duplicate => 'Dupliquer';

  @override
  String get makeDefault => 'Mettre par défaut';

  @override
  String get delete => 'Supprimer';

  @override
  String deleteDomainTitle(Object name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String get deleteDomainBody =>
      'Ses identités et son mot de passe enregistré seront effacés aussi.';

  @override
  String deleteDomainUsed(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count mails (brouillons, en attente ou envoyés) utilisent ce domaine. Ils seront gardés, mais ne pourront plus partir.',
      one: '1 mail (brouillon, en attente ou envoyé) utilise ce domaine. Il sera gardé, mais ne pourra plus partir.',
    );
    return '$_temp0';
  }

  @override
  String get noDomainsTitle => 'Aucun domaine pour l\'instant';

  @override
  String get noDomainsBody =>
      'Ajoute un domaine et son serveur d\'envoi. Tu choisis la partie avant le @ à chaque mail que tu écris.';

  @override
  String get domainsNotLoaded =>
      'Les domaines n\'ont pas pu être chargés. Ferme l\'appli et rouvre-la.';

  @override
  String get identityAdd => 'Ajouter une identité';

  @override
  String get identityNew => 'Nouvelle identité';

  @override
  String get identityEdit => 'Modifier l\'identité';

  @override
  String get noIdentities =>
      'Aucune identité enregistrée.\n\nUne identité est un raccourci qui remplit l\'adresse et le nom quand tu écris un mail. Tu peux toujours taper autre chose.';

  @override
  String get identityName => 'Nom de l\'identité';

  @override
  String get identityNameHelp =>
      'Affiché sur le raccourci, par exemple « Factures »';

  @override
  String get identityNameMissing => 'Donne un nom à cette identité.';

  @override
  String get alias => 'Alias';

  @override
  String get aliasMissing => 'Tape un alias.';

  @override
  String get displayName => 'Nom affiché';

  @override
  String get replyToOptional => 'Adresse de réponse, Reply-To (facultatif)';

  @override
  String get signatureOverride => 'Signature propre (facultatif)';

  @override
  String get signatureOverrideHelp =>
      'Remplace la signature habituelle pour cette identité';

  @override
  String get fromPreview => 'L\'expéditeur s\'affichera ainsi';

  @override
  String get loadFailed =>
      'Ceci n\'a pas pu être chargé. Ferme l\'appli et rouvre-la.';

  @override
  String get cleartextSentTitle => 'Mot de passe envoyé sans chiffrement';

  @override
  String get cleartextSentBody =>
      'Ce serveur a accepté ton mot de passe sur une connexion sans TLS. N\'importe qui en chemin pouvait le lire.';

  @override
  String get transcriptTitle => 'Détails techniques (échange SMTP)';

  @override
  String get transcriptHelp => 'Les mots de passe sont masqués';

  @override
  String milliseconds(Object count) {
    return '$count ms';
  }

  @override
  String get transcriptEmpty => '(rien d\'enregistré)';

  @override
  String get transcriptCopied => 'Détails copiés';

  @override
  String get copy => 'Copier';

  @override
  String sharedFilesAdded(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers partagés joints',
      one: '1 fichier partagé joint',
    );
    return '$_temp0';
  }

  @override
  String get sharedTextAdded => 'Texte partagé ajouté';

  @override
  String get movedBackToDrafts => 'Remis en brouillon le temps de le modifier';

  @override
  String get beingSentNoChanges =>
      'Ce mail est en train de partir : les modifications ne seront pas gardées.';

  @override
  String get toPlainTitle => 'Passer en texte simple ?';

  @override
  String get toPlainBody =>
      'La mise en forme, les liens et les images du texte seront retirés. Le texte lui-même reste.';

  @override
  String get toRichTitle => 'Revenir au texte enrichi ?';

  @override
  String get toRichBody =>
      'Tes modifications restent, mais l\'ancienne mise en forme, les liens et les images ne reviendront pas.';

  @override
  String get switchLabel => 'Changer';

  @override
  String get useHtmlFile => 'Utiliser un fichier HTML';

  @override
  String get fileUnreadable =>
      'Ce fichier n\'a pas pu être lu. Essaie un autre fichier.';

  @override
  String get htmlTooLarge =>
      'Ce fichier dépasse 5 Mo. Choisis-en un plus léger.';

  @override
  String get htmlNotHtml =>
      'Ce fichier n\'est pas une page HTML. Choisis un fichier .html.';

  @override
  String get replaceTextTitle => 'Remplacer le texte par ce fichier ?';

  @override
  String get replaceTextBody =>
      'Ce que tu as tapé dans le mail sera remplacé par le fichier HTML.';

  @override
  String get replace => 'Remplacer';

  @override
  String get removeHtmlTitle => 'Retirer le fichier HTML ?';

  @override
  String get removeHtmlBody =>
      'Le mail revient à un texte vide que tu écris toi-même.';

  @override
  String get remove => 'Retirer';

  @override
  String get attachFiles => 'Joindre des fichiers';

  @override
  String get insertImage => 'Insérer une image';

  @override
  String get chooseDomainFirst => 'Choisis le domaine d\'où envoyer.';

  @override
  String get addRecipientFirst => 'Ajoute au moins un destinataire.';

  @override
  String get savedToDrafts => 'Rangé dans les brouillons';

  @override
  String get discardTitle => 'Effacer ce mail ?';

  @override
  String get discardBody =>
      'Il ne sera pas gardé, et tu repars d\'un mail vide.';

  @override
  String get to => 'À';

  @override
  String get cc => 'Cc';

  @override
  String get bcc => 'Cci';

  @override
  String get showCcBcc => 'Cc/Cci';

  @override
  String get hideCcBcc => 'Masquer Cc/Cci';

  @override
  String get subject => 'Objet';

  @override
  String get replyTo => 'Adresse de réponse (Reply-To)';

  @override
  String get replyToHelp => 'Où doivent arriver les réponses, à la place';

  @override
  String get send => 'Envoyer';

  @override
  String get sending => 'Envoi…';

  @override
  String get replyToAndHeaders => 'Adresse de réponse et en-têtes perso';

  @override
  String get noDomainsCompose =>
      'Ajoute un domaine et son serveur d\'envoi avant d\'écrire un mail.';

  @override
  String sizeBytes(Object count) {
    return '$count o';
  }

  @override
  String sizeKb(Object value) {
    return '$value Ko';
  }

  @override
  String sizeMb(Object value) {
    return '$value Mo';
  }

  @override
  String sizeGb(Object value) {
    return '$value Go';
  }

  @override
  String get aliasEmpty => 'L\'alias est vide';

  @override
  String aliasTooLong(Object count) {
    return 'L\'alias dépasse $count caractères';
  }

  @override
  String get aliasLeadingDot => 'Ne peut pas commencer par un point';

  @override
  String get aliasTrailingDot => 'Ne peut pas finir par un point';

  @override
  String get aliasDoubleDot => 'Ne peut pas avoir deux points de suite';

  @override
  String aliasBadCharacter(Object character) {
    return '« $character » n\'est pas permis ici';
  }

  @override
  String get headerMalformed =>
      'Ce n\'est pas un nom d\'en-tête valable. Utilise des lettres, des chiffres et des tirets.';

  @override
  String headerReserved(Object name) {
    return '« $name » est rempli par l\'appli et ne se change pas ici.';
  }

  @override
  String headerDuplicated(Object name) {
    return '« $name » a déjà son propre champ plus haut. Remplir les deux l\'enverrait deux fois.';
  }

  @override
  String get headerValueMissing => 'Donne une valeur à l\'en-tête.';

  @override
  String get headerName => 'En-tête';

  @override
  String get headerValue => 'Valeur';

  @override
  String get headerAdd => 'Ajouter l\'en-tête';

  @override
  String get headerHelp =>
      'Les en-têtes X-*, In-Reply-To, References, List-Unsubscribe et Sender sont permis. From, To, Subject, Date et Content-* sont remplis par l\'appli.';

  @override
  String get htmlEmailKicker => 'NEWSLETTER HTML';

  @override
  String get htmlFile => 'Fichier HTML';

  @override
  String onlineImages(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images en ligne',
      one: '1 image en ligne',
    );
    return '$_temp0';
  }

  @override
  String brokenImages(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count images ne s\'afficheront pas : seuls les liens https:// arrivent chez tes lecteurs.',
      one: '1 image ne s\'affichera pas : seuls les liens https:// arrivent chez tes lecteurs.',
    );
    return '$_temp0';
  }

  @override
  String get preview => 'Aperçu';

  @override
  String get htmlNotEditable =>
      'Le texte ne se modifie pas ici : corrige le fichier, puis « Remplacer ».';

  @override
  String get textVersion => 'Version texte';

  @override
  String get htmlVersion => 'Version HTML';

  @override
  String get attachments => 'Pièces jointes';

  @override
  String get inlineMark => 'dans le texte';

  @override
  String attachmentsTooLarge(Object limit, Object total) {
    return 'Ces pièces jointes pèsent $total. Beaucoup de serveurs refusent les mails au-delà de $limit, celui-ci risque donc de revenir.';
  }

  @override
  String get from => 'De';

  @override
  String get address => 'Adresse';

  @override
  String get chooseDomain => 'Choisis un domaine';

  @override
  String get recipientsWillSee => 'Tes destinataires verront';

  @override
  String get message => 'Message';

  @override
  String get rich => 'Enrichi';

  @override
  String get plain => 'Simple';

  @override
  String get writeYourMessage => 'Écris ton mail…';

  @override
  String get addressHint => 'nom@exemple.fr';

  @override
  String get addressInvalid => 'Ça ne ressemble pas à une adresse valable';

  @override
  String inlineImage(Object reference) {
    return 'Image dans le texte · $reference';
  }

  @override
  String get noRecipients => 'Aucun destinataire';

  @override
  String toRecipient(Object address) {
    return 'à $address';
  }

  @override
  String toRecipients(Object address, Object count) {
    return 'à $address +$count';
  }

  @override
  String get noSubject => '(sans objet)';

  @override
  String delaySeconds(Object count) {
    return '$count s';
  }

  @override
  String delayMinutes(Object count) {
    return '$count min';
  }

  @override
  String delayHours(Object count) {
    return '$count h';
  }

  @override
  String get draftDeleted => 'Brouillon effacé';

  @override
  String get undo => 'Annuler';

  @override
  String get noDraftsTitle => 'Aucun brouillon';

  @override
  String get noDraftsBody =>
      'Ce que tu commences à écrire est gardé ici tout seul.';

  @override
  String attempts(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count essais',
      one: '1 essai',
    );
    return '$_temp0';
  }

  @override
  String get serverSaid => 'Le serveur a répondu';

  @override
  String get lastAttemptFailed => 'Le dernier essai n\'a pas marché';

  @override
  String get retryNow => 'Réessayer maintenant';

  @override
  String get backToDrafts => 'Arrêter et remettre en brouillon';

  @override
  String get retryStopped => 'Plus d\'essais automatiques : réessaie toi-même';

  @override
  String get willSendWhenOnline => 'Partira dès qu\'il y aura du réseau';

  @override
  String get dueNow => 'Part maintenant';

  @override
  String nextAttemptIn(Object delay) {
    return 'Prochain essai dans $delay';
  }

  @override
  String get sentBanner => 'Envoyé';

  @override
  String get stillFailing => 'Toujours pas parti';

  @override
  String get noOutboxTitle => 'Rien en attente';

  @override
  String get noOutboxBody =>
      'Les mails qui n\'ont pas pu partir attendent ici au lieu d\'être perdus.';

  @override
  String get clearSentLog => 'Vider la liste des envoyés';

  @override
  String get searchSent =>
      'Chercher un expéditeur, un destinataire, un objet ou un texte';

  @override
  String get clearSentTitle => 'Vider la liste des envoyés ?';

  @override
  String get clearSentBody =>
      'Toutes les entrées de ce téléphone sont effacées. Les mails déjà partis ne sont pas rappelés.';

  @override
  String get clear => 'Vider';

  @override
  String get nothingMatches => 'Aucun résultat';

  @override
  String get nothingSentTitle => 'Rien d\'envoyé pour l\'instant';

  @override
  String get nothingSentBody =>
      'Les mails que tu envoies sont listés ici, avec l\'adresse d\'où chacun est parti.';

  @override
  String get writeMail => 'Écrire un mail';

  @override
  String get bccNote =>
      'Remis seulement par l\'enveloppe, jamais dans les en-têtes.';

  @override
  String get sentAt => 'Envoyé le';

  @override
  String get server => 'Serveur';

  @override
  String get serverResponse => 'Réponse du serveur';

  @override
  String get emptyBody => '(vide)';

  @override
  String get resend => 'Renvoyer';

  @override
  String get deleteEntry => 'Effacer cette entrée';

  @override
  String get unlockReason => 'Déverrouiller MailGyver';

  @override
  String get notUnlocked => 'Pas déverrouillé. Réessaie.';

  @override
  String get cannotAuthenticate =>
      'Ce téléphone n\'a pas pu vérifier que c\'est toi. Vérifie son verrouillage d\'écran dans les réglages d\'Android.';

  @override
  String get locked => 'MailGyver est verrouillé';

  @override
  String get unlock => 'Déverrouiller';

  @override
  String copyName(Object name) {
    return '$name (copie)';
  }

  @override
  String get failNetworkTitle => 'Pas de réseau, ou serveur injoignable';

  @override
  String get failNetworkAdvice =>
      'Vérifie que le téléphone a du réseau. Si oui, le serveur est peut-être en panne un moment.';

  @override
  String get failBusyTitle => 'Le serveur est occupé pour l\'instant';

  @override
  String get failBusyAdvice =>
      'Ce genre de réponse est passager : le mail réessaiera tout seul.';

  @override
  String get failTlsTitle => 'La connexion sécurisée a échoué';

  @override
  String get failTlsAdvice =>
      'Le certificat du serveur n\'a pas pu être vérifié. Si c\'est ton propre serveur avec un certificat fait maison, tu peux l\'autoriser dans les réglages du domaine, en sachant que ça retire une protection.';

  @override
  String get failSenderTitle => 'Le serveur a refusé l\'adresse d\'envoi';

  @override
  String get failLoginTitle => 'Identifiant ou mot de passe refusé';

  @override
  String get failLoginAdvice =>
      'Vérifie-les dans les réglages du domaine. Certains services demandent un mot de passe d\'application à la place du mot de passe habituel.';

  @override
  String get failRecipientsTitle => 'Le serveur a refusé les destinataires';

  @override
  String get failRecipientsAdvice => 'Vérifie les adresses dans « À ».';

  @override
  String get failMessageTitle => 'Le serveur a refusé la lettre';

  @override
  String get failMessageAdvice =>
      'Elle est peut-être trop lourde, ou jugée indésirable. Lis la réponse du serveur ci-dessous.';

  @override
  String get failMaybeSentTitle => 'On ne sait pas si elle est partie';

  @override
  String get failMaybeSentAdvice =>
      'La connexion a coupé juste après l\'envoi. Demande à un destinataire avant de la renvoyer, pour que personne ne la reçoive deux fois.';

  @override
  String get failAlreadySendingTitle => 'Ce mail est déjà en train de partir';

  @override
  String get failAlreadySendingAdvice =>
      'Attends un instant, puis regarde dans « À envoyer » ou « Envoyés ».';

  @override
  String get failDomainMissingTitle => 'Le domaine d\'envoi n\'existe plus';

  @override
  String get failDomainMissingAdvice => 'Choisis un autre domaine dans « De ».';

  @override
  String get failNoRecipientsTitle => 'Aucun destinataire';

  @override
  String get failUnsafeAddressTitle =>
      'Une adresse contient des caractères interdits';

  @override
  String failUnsafeAddressAdvice(Object address) {
    return 'Enlève les espaces et les chevrons de : $address';
  }

  @override
  String get failOtherTitle => 'La lettre n\'a pas pu partir';

  @override
  String get failOtherAdvice =>
      'Lis la réponse du serveur, ou les détails techniques.';

  @override
  String get sheetSendingTitle => 'Envoi en cours…';

  @override
  String get stepConnecting => 'Connexion';

  @override
  String get stepIdentifying => 'Identification';

  @override
  String get stepAwaitingReply => 'Réponse du serveur';

  @override
  String get sheetCanLeave => 'Tu peux quitter l\'appli : l\'envoi continue.';

  @override
  String get sentTitle => 'Lettre envoyée';

  @override
  String sentPartial(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adresses ont été refusées :',
      one: '1 adresse a été refusée :',
    );
    return '$_temp0';
  }

  @override
  String get writeNewMail => 'Écrire un nouveau mail';

  @override
  String get seeInSent => 'Voir dans Envoyés';

  @override
  String get notYetTitle => 'Pas encore partie';

  @override
  String get notYetStopped =>
      'Elle est rangée dans « À envoyer ». Les essais automatiques sont arrêtés : réessaie toi-même.';

  @override
  String get ok => 'OK';

  @override
  String get editMail => 'Modifier le mail';

  @override
  String get technicalDetails => 'Détails techniques';

  @override
  String get hideDetails => 'Masquer les détails';

  @override
  String get sentBody => 'Le serveur l\'a acceptée.';

  @override
  String get sentListNote =>
      'Si c\'est une liste de diffusion modérée (Sympa…), elle t\'enverra un mail pour valider la distribution.';

  @override
  String get notYetBody =>
      'Elle est rangée dans « À envoyer » et partira toute seule. Tu n\'as rien à faire.';

  @override
  String failSenderAdvice(Object address) {
    return 'Vérifie que $address a le droit d\'envoyer avec ce compte, ou choisis une autre adresse dans « De ». L\'appli l\'a envoyée telle que tu l\'as tapée.';
  }

  @override
  String stepConnectingTo(Object host) {
    return 'Connexion à $host';
  }

  @override
  String get stepSending => 'Envoi de la lettre';

  @override
  String get serverAnswered => 'Ce qu\'il a répondu :';

  @override
  String get suggestUsed => 'Déjà utilisées';

  @override
  String get suggestContacts => 'Contacts';

  @override
  String lastSentOn(Object date) {
    return 'Dernier envoi le $date';
  }

  @override
  String get pickContact => 'Choisir dans les contacts';

  @override
  String get suggestContactsSetting => 'Proposer mes contacts';

  @override
  String get suggestContactsSettingHelp =>
      'En tapant une adresse. Rien ne quitte le téléphone.';

  @override
  String get contactsDenied =>
      'Android n\'a pas autorisé les contacts. Tu peux les autoriser dans les réglages du téléphone, Applis, MailGyver.';

  @override
  String get contactsPromptTitle => 'Proposer aussi tes contacts ?';

  @override
  String get contactsPromptBody =>
      'En tapant une adresse, l\'appli peut chercher dans tes contacts. Ils restent sur le téléphone : rien n\'est envoyé.';

  @override
  String get later => 'Plus tard';

  @override
  String get allow => 'Autoriser';

  @override
  String get contactsLater =>
      'Tu pourras l\'activer dans les réglages, section Envoi.';

  @override
  String get chooseSenderAddress => 'Choisis l\'adresse d\'envoi';

  @override
  String get senderTitle => 'Adresse d\'envoi';

  @override
  String get failInterruptedTitle => 'L\'envoi a été interrompu';

  @override
  String get yourDomains => 'Tes domaines';

  @override
  String get domainsReorderHint =>
      'Appuie longuement sur un domaine pour le déplacer dans la liste.';

  @override
  String get addShort => 'Ajouter';

  @override
  String get domainActions => 'Actions sur ce domaine';

  @override
  String get saveAndTest => 'Enregistrer et tester';

  @override
  String get securityShortStarttls => 'STARTTLS';

  @override
  String get securityShortTls => 'TLS direct';

  @override
  String get securityShortNone => 'Aucun';

  @override
  String get sectionDefaultChoice => 'Choix d\'office';

  @override
  String get suggestedSender => 'Adresse et nom proposés';

  @override
  String get replyToRow => 'Adresse de réponse';

  @override
  String get timeoutRow => 'Délai d\'attente';

  @override
  String timeoutValue(int seconds) {
    return '$seconds secondes';
  }

  @override
  String get nothingSet => 'Aucune';

  @override
  String get domainMenuNote =>
      'Les identités (adresses et noms tout prêts) et « Supprimer » sont dans le menu ⋮.';

  @override
  String get testingTitle => 'Test de la connexion…';

  @override
  String get testNoMail => 'Aucun mail n\'est envoyé pendant le test.';

  @override
  String get stepConnectServer => 'Connexion au serveur';

  @override
  String get stepEncrypting => 'Chiffrement de la connexion';

  @override
  String get domainSavedTitle => 'Domaine enregistré';

  @override
  String get domainSavedBody => 'La connexion marche. Aucun mail n\'est parti.';

  @override
  String get domainNotSavedYet => 'Le domaine n\'est pas encore enregistré.';

  @override
  String get fixSettings => 'Corriger';

  @override
  String get saveAnyway => 'Enregistrer quand même';

  @override
  String get finished => 'Terminé';

  @override
  String get authMethodChoose => 'Méthode d\'identification';
}
