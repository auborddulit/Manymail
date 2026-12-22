<img src="docs/icon-160.png" alt="" width="96" align="right">

# MailGyver

Une app Android qui envoie des mails depuis **n'importe quelle adresse de tes propres domaines**, **sans Google et sans compte**.

*Un trombone, un élastique, et la lettre part.*

MailGyver est une reprise de [Manymail](https://github.com/bunnypranav/Manymail), de Bunny Pranav.

## Ce qu'elle fait

Tu règles une fois un domaine et son serveur d'envoi (SMTP). Ensuite, à chaque mail, tu choisis l'adresse d'expédition : le nom affiché et la partie avant le `@` sont libres.

```
"Facturation" <facturation@exemple.fr>
```

- N'importe quel alias et nom affiché, sur chaque domaine réglé.
- **Newsletter HTML faite ailleurs** : « Utiliser un fichier HTML » sous le texte, ou « Ouvrir avec » MailGyver depuis Android (Fichiers, Nextcloud…). La lettre part telle quelle, l'objet est repris de son titre et une version texte est faite toute seule.
- **Un envoi qu'on suit** : chaque étape s'affiche, puis « Lettre envoyée », « Pas encore partie » (elle attend dans « À envoyer » et repart toute seule), ou le refus du serveur avec sa réponse et ce que tu peux faire.
- Suggestions d'adresses en tapant : celles déjà utilisées, et tes contacts si tu le permets.
- Réglages SMTP par domaine : STARTTLS, TLS direct ou aucun, avec PLAIN, LOGIN ou CRAM-MD5.
- Un test de connexion qui montre chaque étape et les réponses exactes du serveur.
- Texte enrichi ou texte simple, avec pièces jointes, images intégrées, adresse de réponse et en-têtes personnalisés.
- Identités enregistrées pour chaque domaine.
- Brouillons, file d'attente qui réessaie toute seule, et historique des envois où chercher.
- Sauvegarde et restauration chiffrées des réglages.
- Verrouillage facultatif par empreinte ou code du téléphone.
- En français ou en anglais, en clair ou en sombre, avec la couleur du téléphone ou une des six du kit.

Ce qu'elle ne fait pas, exprès :

- **Pas de boîte de réception.** Ni IMAP, ni POP : elle envoie, elle ne reçoit pas.
- **Pas de compte**, et aucun serveur à nous.
- **Elle ne devine pas à la place de ton serveur.** Elle envoie l'adresse telle que tu l'as écrite et te montre la réponse du serveur, mot pour mot.

### Ton serveur décide

La plupart des fournisseurs refusent une adresse d'expédition qui n'appartient pas au compte connecté, quelle que soit l'app :

| Fournisseur | Comportement habituel |
|---|---|
| Gmail, Google Workspace | Seulement l'adresse du compte ou un alias vérifié. |
| Microsoft 365, Outlook | Seulement la boîte ou une adresse avec le droit « Envoyer en tant que ». |
| Fastmail, Zoho, Proton Bridge | L'adresse du compte ou un alias réglé. |
| Amazon SES, Postmark, Mailgun, SendGrid | Toute adresse d'un **domaine vérifié** : ce sont souvent ceux qui marchent. |
| Ton propre serveur (Postfix…) | Ce que tu as réglé (`smtpd_sender_login_maps` pour Postfix). |

En cas de refus, MailGyver affiche la réponse du serveur et l'échange complet.

## Installer

Depuis le téléphone, télécharge [MailGyver.apk](https://github.com/auborddulit/mail-gyver/releases/latest/download/MailGyver.apk) et ouvre-le. Chaque version a aussi un fichier `.sha256` pour vérifier le téléchargement. Les changements sont dans [`CHANGELOG.md`](CHANGELOG.md).

## Vie privée

- **Ce qui sort du téléphone :** uniquement les mails que tu envoies, vers le serveur SMTP que tu as réglé, avec ton identifiant et ton mot de passe pour t'y connecter. Rien d'autre : ni statistiques, ni rapport de plantage, ni publicité, ni vérification de mise à jour.
- **Les mots de passe** sont chiffrés par le coffre-fort du téléphone (Android Keystore). Ils ne vont jamais dans la base de données, dans un journal ou dans une sauvegarde non chiffrée.
- **Tout le reste** (domaines, identités, brouillons, historique) reste dans l'espace privé de l'app. Désinstaller l'app efface tout.
- **Tes contacts** ne sont lus que si tu le permets (« Autoriser » en tapant une adresse, ou Réglages › Envoi › Proposer mes contacts), et seulement pour proposer des adresses pendant que tu tapes. Le bouton 👤 ouvre le choix de contacts d'Android, qui ne prête à l'appli que l'adresse touchée, sans autorisation. Rien de tes contacts ne quitte le téléphone.
- **Autorisations** accordées à l'installation, sans aucune question :
  - `INTERNET`, pour joindre tes serveurs SMTP ;
  - `ACCESS_NETWORK_STATE`, pour attendre le réseau avant de réessayer ;
  - `WAKE_LOCK` et `RECEIVE_BOOT_COMPLETED`, pour réessayer en arrière-plan, même après un redémarrage ;
  - `USE_BIOMETRIC` et `USE_FINGERPRINT`, seulement pour le verrouillage facultatif.
- **Autorisation demandée seulement si tu acceptes :** `READ_CONTACTS`, pour les suggestions tirées de tes contacts.

## Fabriquer l'app soi-même

Il faut Flutter (la version est dans [`.flutter-version`](.flutter-version)), le SDK Android avec le NDK `28.2.13676358`, et un compilateur C. SQLite est compilé à partir de ses sources ([`third_party/sqlite/`](third_party/sqlite/README.md)).

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
```

Pour essayer sans vrai serveur, un faux serveur SMTP est fourni :

```bash
dart tool/fake_smtp_server.dart --port 2525
```

Le détail technique est dans [`ARCHITECTURE.md`](ARCHITECTURE.md), et la façon de contribuer dans [`CONTRIBUTING.md`](CONTRIBUTING.md).

## Licence

Logiciel libre sous **GNU GPL v3.0 ou ultérieure** ([`LICENSE`](LICENSE)). Les licences des bibliothèques utilisées sont dans [`THIRD-PARTY-NOTICES.md`](THIRD-PARTY-NOTICES.md).

```
Copyright (C) 2026 Bunny Pranav (Manymail)
Copyright (C) 2026 auborddulit (MailGyver)
```

---

## English

An Android app that sends mail from **any address on domains you own**, **with no Google and no account**.

*A paperclip, a rubber band, and off it goes.*

MailGyver is a fork of [Manymail](https://github.com/bunnypranav/Manymail) by Bunny Pranav.

Configure a domain and its SMTP server once. After that, the display name and the part before the `@` are free text on every message. It is send-only: no inbox, no account, no telemetry. The only network connections go to the SMTP servers you enter, and the server's reply is shown word for word when it refuses a sender.

- **HTML newsletters made elsewhere**: "Use an HTML file" below the message, or "Open with" MailGyver from Android. The letter is sent as is, with a text version made automatically.
- **A send you can follow**: each step is shown, then "Mail sent", "Not gone yet" (it waits in "To send" and leaves on its own), or the server's refusal with its answer and what to do.
- Address suggestions while typing: the ones already used, and your contacts if you allow it. Contacts never leave the phone.
- In French or English, light or dark.

Free software under the GNU GPL v3.0 or later.
