# Audit de MailGyver (reprise de Manymail)

Audit fait le 21 décembre 2026, sur la branche `claude/adoring-pascal-i30iuo`, avant tout changement du code.

## État au 22 décembre 2026

Presque tout est réglé : chaque point réglé est marqué ✅, avec la version qui l'a corrigé. Ce qui reste :

- ⏳ **Version** : `pubspec.yaml` dit encore `0.2`, donc les APK sortent en `0.2.N` alors que le journal annonce la `0.3` (nouveau look, deux langues, envoi suivi).
- ⏳ **Domaines** : « + Ajouter » est une icône en haut, pas un bouton flottant ; « Enregistrer » et « Tester la connexion » sont encore deux boutons séparés (guide § 6 et § 7).
- ⏳ **États vides** : « Brouillons » et « À envoyer » vides n'ont pas de bouton (guide § 9).
- ⏳ **Grande taille de texte** : l'écran Écrire est corrigé (« Subject » ne se coupe plus), les autres écrans n'ont pas été vérifiés un par un (guide § 11).

Le texte ci-dessous est l'audit d'origine, gardé tel quel avec ses marques d'avancement.

## En bref

- **Le code est de bonne qualité.** Il est bien commenté, l'analyse automatique ne trouve rien, et les 119 tests passent avec Flutter 3.47.4.
- **Il y a quand même des défauts qui peuvent faire perdre un mail ou l'envoyer deux fois.** Un de ces défauts **bloque l'envoi de newsletters** : les lignes trop longues (voir A1).
- **Il reste beaucoup de traces du projet d'origine** : site, fiche F-Droid, dons, politique de confidentialité, et même le nom de domaine de l'auteur.
- **Côté look, presque tout est à faire** pour suivre le guide de style : couleurs du kit, en-tête, réglages, « À propos », français et anglais.
- **Il n'existe aucune fabrication GitHub Actions.** Aujourd'hui, tu ne peux donc pas récupérer d'APK à tester sur ton téléphone.

Légende : 🔴 à corriger avant de s'en servir · 🟠 important · 🟢 confort.

---

## A. L'envoi des mails

| | Problème | Ce qui peut arriver | Correction |
|---|---|---|---|
| ✅ 🔴 A1 (0.2) | Le texte et le HTML partent sans être coupés en lignes courtes. La bibliothèque choisit l'encodage « 7bit » pour un texte sans accents, sans jamais couper les lignes (`lib/smtp/message_composer.dart`). | Une ligne de plus de 998 caractères est refusée par certains serveurs, ou coupée au milieu d'une balise. Une newsletter HTML est souvent écrite en lignes très longues : **c'est presque sûr de casser**. | Toujours encoder en « quoted-printable », qui coupe les lignes proprement. |
| ✅ 🔴 A2 (0.2) | Rien n'empêche deux envois du même mail en même temps : la tâche de fond, « Réessayer » et le bouton Envoyer (`send_coordinator.dart`, `outbox_worker.dart`). | Le destinataire reçoit le mail deux fois. | Réserver le mail avant de l'envoyer : une seule opération en base, qui échoue si le mail est déjà pris. |
| ✅ 🟠 A3 (0.2) | Un mail resté « en cours d'envoi » (app fermée de force, réseau coupé) n'est jamais repris. | Il reste bloqué pour toujours. | Au démarrage, le remettre en file d'attente, ou le marquer « résultat inconnu ». |
| ✅ 🟠 A4 (0.2) | Pas de délai maximal pendant le passage en connexion chiffrée (STARTTLS), et le délai de fin d'envoi démarre avant que le message soit parti. | L'envoi se bloque environ 10 minutes, ou un gros mail est jugé « échoué » puis renvoyé alors qu'il était arrivé. | Ajouter le délai manquant et attendre la fin de l'envoi avant de compter. |
| ✅ 🟠 A5 (0.2) | Le serveur peut répondre « continue » (code 334) au mot de passe : l'app prend ça pour « connecté » (`smtp_transport.dart:31`). | La suite de l'échange est mélangée. | N'accepter que la réponse « connecté » (235). |
| ✅ 🟠 A6 (0.2) | En mode automatique, le mot de passe peut partir **en clair** si le serveur n'a pas de chiffrement. L'alerte n'apparaît que dans le test de connexion, après coup. | Mot de passe lisible sur le réseau. | Refuser l'envoi du mot de passe en clair, sauf si tu l'as autorisé exprès. |
| ✅ 🟢 A7 (0.2) | Petites protections manquantes : retour à la ligne caché dans une adresse ou un en-tête, accents coupés en deux dans les réponses du serveur, même adresse en « À » et « Cci » envoyée deux fois. | Rare. | Petites corrections ciblées. |

## B. Les données sur le téléphone

| | Problème | Ce qui peut arriver | Correction |
|---|---|---|---|
| ✅ 🔴 B1 (0.2) | Les pièces jointes ne sont **jamais effacées** : ni après l'envoi, ni quand tu supprimes un brouillon ou l'historique. | Le stockage de l'app grossit sans fin. | Effacer les fichiers avec le mail, et faire un ménage au démarrage. |
| ✅ 🔴 B2 (0.2) | « Abandonner » un nouveau mail laisse l'écran dans un état cassé : l'ancien texte reste affiché, il n'est plus enregistré, et joindre un fichier plante. | Mail perdu, plantage. | Repartir d'un écran vraiment vide. |
| ✅ 🔴 B3 (0.2) | Un fichier partagé vers l'app quand elle est fermée peut être **perdu**, parce que le partage arrive avant que l'écran soit prêt. | Le fichier ou le texte partagé disparaît. | Attendre que l'écran soit prêt avant de prendre le partage. **Indispensable pour « Ouvrir avec ».** |
| ✅ 🟠 B4 (0.2) | Enregistrement automatique : deux brouillons peuvent être créés pour le même mail, et une modification faite pendant l'enregistrement peut être écrasée. | Brouillon en double ou modification perdue. | Un seul enregistrement à la fois. |
| ✅ 🟠 B5 (0.2) | Avec une signature réglée, chaque mail ouvert puis quitté devient un brouillon. | Brouillons fantômes. | Ignorer un mail qui ne contient que la signature. |
| ✅ 🟠 B6 (0.2) | « Modifier » un mail en file d'attente : les changements ne sont pas enregistrés. | Changements perdus sans prévenir. | Le remettre en brouillon à l'ouverture. |
| ✅ 🟠 B7 (0.2) | Texte enrichi → texte simple → modification → texte enrichi : la modification est perdue. | Texte perdu. | Reprendre le texte modifié, en prévenant que la mise en forme saute. |
| ✅ 🟠 B8 (0.2) | « Renvoyer » un mail envoyé oublie ses pièces jointes. | Mail renvoyé incomplet. | Copier les pièces jointes. |
| ✅ 🟠 B9 (0.2) | La sauvegarde automatique d'Android est active : base de données, serveurs, historique. | Données envoyées dans une sauvegarde. Après une restauration, les mots de passe ne se lisent plus. | Désactiver la sauvegarde Android, puisque l'app a sa propre sauvegarde chiffrée. |
| ✅ 🟠 B10 (0.2) | « Restaurer en remplaçant » efface tout avant d'importer, sans vérifier le fichier. | Une erreur au milieu, et toute ta configuration est perdue. | Vérifier d'abord, puis tout faire d'un seul coup. |

## C. Traces du projet d'origine

✅ Tout est retiré (0.1), sauf ce qui doit rester : le copyright de Bunny Pranav et les noms internes.

- 🔴 `docs/CNAME` réclame le nom de domaine de l'auteur d'origine (`manymail.bunnyorg.in`) dès que les pages GitHub sont activées. **À supprimer.**
- `.github/FUNDING.yml` : bouton « Sponsor » vers l'auteur d'origine.
- `docs/` contient le site de Manymail, son badge Google Play et sa politique de confidentialité pour le Play Store. `tool/build_privacy_page.py` ne sert qu'à fabriquer cette politique.
- `PRIVACY.md`, `SECURITY.md` et `CONTRIBUTING.md` donnent les adresses mail et l'identifiant de l'auteur d'origine.
- `fastlane/` : fiche F-Droid de Manymail, avec ses textes, ses notes de version et ses captures de l'ancienne interface. `tool/fdroid_changelogs.py` est lié à sa recette F-Droid.
- `README.md` est celui de Manymail, avec les badges Google Play et F-Droid.
- Il reste le nom « Manymail » en tête de chaque fichier de code et dans `THIRD-PARTY-NOTICES.md`. Le copyright de Bunny Pranav reste, comme le veut la licence GPL.
- Signature d'exemple « — Bunny » dans les réglages.
- **À garder** : les noms internes (`manymail.config`, etc.). Ils sont invisibles et permettent de restaurer une sauvegarde faite avec Manymail.

## D. Code mort et dépendances inutiles

✅ Réglé (0.1 et 0.2) : bibliothèques et fonctions inutiles retirées, version écrite à un seul endroit (`pubspec.yaml`). Les morceaux d'écran dupliqués ont été remplacés par le kit (0.3).

- **Bibliothèques jamais utilisées** : `cupertino_icons`, `connectivity_plus`, `collection`. `intl` est à garder pour la traduction.
- **Fonctions jamais appelées** : `copyAll` (utile pour B8), `totalSize`, `countByStatus`, `scheduleFor`, `deleteAll`, `rset`, deux « fournisseurs » de données, et la branche « 8BITMIME », qui ne sert plus après A1.
- **Petits morceaux d'écran dupliqués** (titres de section, pastilles, états vides) : le kit les remplacera.
- **Le numéro de version est écrit à deux endroits** : il faudra n'en garder qu'un.

## E. Écarts avec le guide de style

✅ Réglé (0.3) : couleurs et thème, Outfit, en-tête et quatre onglets, ordre des réglages, Apparence et Langue, « À propos », environ 370 textes en français et en anglais avec tutoiement, messages d'erreur expliqués, fabrication GitHub Actions avec un seul `MailGyver.apk` et `CHANGELOG.md`. ⏳ Reste ouvert : voir « État » en haut.

- **Couleurs (§ 3)** : une seule couleur bleue fixe. Il faut « Système », les 6 accents, les fonds blanc et noir purs, et le choix du thème.
- **Nom en Outfit (§ 4)** : la police n'est pas fournie dans l'app.
- **Accueil et navigation (§ 6)** :
  - 6 onglets en bas, dont Réglages, alors que la roue dentée ⚙ doit être le seul chemin vers les réglages ;
  - pas d'en-tête avec l'icône et le nom ;
  - « + Ajouter » est une simple icône au lieu d'un bouton flottant.
- **Réglages (§ 7)** :
  - l'ordre des sections n'est pas le bon ;
  - il n'y a pas de sections Apparence ni Langue ;
  - « Test de connexion » et « Enregistrer » sont séparés, au lieu d'un seul bouton « Enregistrer et tester ».
- **« À propos » (§ 8)** : pas d'écran à part, le contenu est mélangé aux réglages.
- **Textes (§ 9)** :
  - **environ 370 textes écrits en dur, en anglais seulement**, sans tutoiement ;
  - des messages d'erreur techniques bruts (« Export failed: … ») ;
  - des états vides sans bouton.
- **Accessibilité (§ 11)** : presque bon. Il manque une description sur un bouton, et le comportement en grande taille de texte n'est pas vérifié.
- **Fabrication (§ 13)** :
  - pas de workflow GitHub Actions ;
  - version `1.0.0+1` au lieu de `0.1.N` ;
  - un APK par type de processeur au lieu d'un seul `MailGyver.apk` ;
  - pas de `CHANGELOG.md`.
  - La fabrication commune du kit est faite pour Gradle : il faudra vérifier qu'elle accepte une app Flutter.

---

## F. Ordre proposé

✅ Les cinq étapes sont faites.

1. **Nettoyage** : sections C et D. Sans risque, aucun changement visible dans l'app.
2. **Fabrication GitHub Actions** : version `0.1.N` et un seul APK, pour que tu puisses tester sur ton téléphone. Il faudra une clé de signature dans les Secrets GitHub.
3. **Fiabilité** : A1 à A6 et B1 à B10.
4. **Import de newsletter HTML** et « Ouvrir avec » : dépend de A1 et B3.
5. **Le look** : thème du kit, en-tête, réglages, « À propos », français et anglais. Avec des maquettes validées avant chaque écran.

### Comment se fera l'import de newsletter (aperçu)

- **Ce qu'il fait** : le fichier .html devient le corps du mail tel quel. L'objet est pré-rempli avec le `<title>`. La version texte est créée automatiquement : liens écrits en clair, images remplacées par leur texte de remplacement.
- **Les champs du mail existent déjà** : aucun changement de la base de données n'est nécessaire.
- **À l'écran** : à la place de l'éditeur, une carte montre le titre, la taille et le nombre d'images, avec « Aperçu », « Remplacer » et « Retirer ».
- **« Ouvrir avec »** : l'app se déclare capable d'ouvrir les fichiers .html. Un .html partagé vers l'app devient lui aussi une newsletter, au lieu d'une pièce jointe.
- **Point à vérifier en le faisant** : la bibliothèque de partage reçoit-elle aussi les « Ouvrir avec » ? Sinon, il faudra quelques lignes de Kotlin.
