# Journal des changements · Changelog

## 0.3 — décembre 2026

### Français

Un nouveau look, aux couleurs des autres applis d'auborddulit.

- En-tête MailGyver avec la roue dentée des réglages, et quatre onglets en bas : Écrire, Brouillons, À envoyer, Envoyés.
- Réglages rangés : Envoi, Historique, Sécurité, Apparence, Langue, Mes données, L'appli. Les domaines d'envoi s'y trouvent.
- Choix du thème (Système, Clair, Sombre), de la couleur d'accent (celle du téléphone ou une des six), et de la langue (français ou anglais).
- Nouvel écran « À propos », avec ce que l'appli envoie sur Internet et ce « Quoi de neuf ».
- Plus d'écran rouge qui clignote quand tu ouvres un fichier avec « Ouvrir avec ».
- **Envoi pas à pas** : on voit chaque étape (connexion, identification, envoi, réponse du serveur), puis une issue claire : « Lettre envoyée », « Pas encore partie » (elle attend dans « À envoyer » et partira toute seule), ou le refus du serveur avec sa réponse et ce que tu peux faire.
- **Écran Écrire rangé** : De, À et Objet dans une même carte. « De » montre l'expéditeur en une ligne ; le toucher ouvre le choix du domaine, de l'adresse et du nom. Le texte et les pièces jointes ont chacun leur carte.
- **Suggestions d'adresses** dans « À » : celles déjà utilisées d'abord, puis tes contacts si tu le permets. Le bouton 👤 choisit un contact sans aucune autorisation.
- « À envoyer » explique en français ou en anglais pourquoi un mail n'est pas parti.
- En anglais avec un grand texte, « Subject » ne se coupe plus en deux sur l'écran Écrire.
- **Domaines d'envoi rangés** : chaque domaine dans une carte, un bouton « + Ajouter », et ses choix dans un panneau du bas. La fiche n'a plus qu'un bouton, « Enregistrer et tester » : le domaine est enregistré quand la connexion marche, ou si tu choisis « Enregistrer quand même ».
- L'aide du port et l'alerte sur les pièces jointes trop lourdes n'inversent plus leurs deux valeurs.
- Les onglets vides (Brouillons, À envoyer, Envoyés) ont la même forme, avec un bouton « Écrire un mail ».
- **Grande taille de texte** : tous les écrans ont été vérifiés à 200 %, en français et en anglais. L'adresse « À » garde toute sa largeur, le choix du chiffrement et « Enrichi · Simple » passent en colonne, l'expéditeur et les identités ne débordent plus.

### English

A new look, matching auborddulit's other apps.

- MailGyver header with the settings cog, and four tabs at the bottom: Write, Drafts, To send, Sent.
- Tidier settings: Sending, History, Security, Appearance, Language, My data, The app. Sending domains are there now.
- Choose the theme (System, Light, Dark), the accent colour (the phone's or one of six), and the language (French or English).
- New About screen, with what the app sends over the Internet and this "What's new".
- No more red screen flashing when you open a file with "Open with".
- **Step-by-step sending**: each step is shown (connection, identification, sending, server's answer), then a clear ending: "Mail sent", "Not gone yet" (it waits in "To send" and will leave on its own), or the server's refusal with its answer and what you can do.
- **Tidier Write screen**: From, To and Subject in one card. "From" shows the sender on one line; tapping it opens the domain, address and name. The text and the attachments each have their own card.
- **Address suggestions** in "To": the ones already used first, then your contacts if you allow it. The 👤 button picks a contact with no permission at all.
- "To send" explains in French or English why a mail did not leave.
- In English with large text, "Subject" no longer breaks in two on the Write screen.
- **Tidier sending domains**: each domain in a card, an "+ Add" button, and its choices in a sheet from the bottom. The form has a single button, "Save and test": the domain is saved once the connection works, or if you choose "Save anyway".
- The port hint and the warning about heavy attachments no longer swap their two values.
- Empty tabs (Drafts, To send, Sent) share one look, with a "Write a mail" button.
- **Large text**: every screen was checked at 200 %, in French and English. The "To" address keeps its full width, the encryption and "Rich · Plain" choices stack up, and the sender and identities no longer overflow.

## 0.2 — décembre 2026

### Français

Nouveau : envoyer une newsletter faite ailleurs, et une version plus fiable.

- **Newsletter HTML** : « Utiliser un fichier HTML » sous le texte du mail, ou « Ouvrir avec » MailGyver depuis Android. Le fichier part tel quel, l'objet est rempli avec son titre, une version texte est faite automatiquement. Une carte montre la lettre en petit, avec « Aperçu », « Remplacer » et « Retirer ». L'appli prévient si des images ne s'afficheront pas.
- Un fichier texte partagé vers l'appli est bien joint, au lieu de mettre son chemin dans le mail.
- Un fichier venant de Nextcloud, d'une carte SD ou d'un autre stockage en ligne est bien reçu, par partage comme par « Ouvrir avec ».
- Les mails aux lignes très longues, comme les newsletters en HTML, ne sont plus refusés par les serveurs.
- Un mail ne peut plus partir deux fois, ni rester bloqué « en cours d'envoi ».
- Si la connexion coupe juste après l'envoi, le mail n'est plus renvoyé tout seul : tu décides.
- Sans chiffrement, ton mot de passe n'est plus envoyé lisible, sauf si tu l'autorises exprès.
- Une seule copie par destinataire, même s'il est en « À » et en « Cci ».
- Les pièces jointes sont effacées avec leur mail, et gardées quand tu renvoies un mail.
- La durée de conservation des mails envoyés s'applique vraiment.
- Écran de rédaction : « Abandonner » repart d'un écran vide, un partage n'est plus perdu, plus de brouillons en double ou fantômes, « Modifier » un mail en attente le remet en brouillon.
- La sauvegarde automatique d'Android est coupée ; la restauration vérifie le fichier et se fait d'un seul coup.

### English

New: send a newsletter made elsewhere, plus a more reliable app.

- **HTML newsletter**: "Use an HTML file" below the message, or "Open with" MailGyver from Android. The file is sent as is, the subject is filled from its title, and a text version is made automatically. A card shows the letter in small, with Preview, Replace and Remove. The app warns when images will not show.
- A text file shared to the app is attached, instead of its path ending up in the message.
- Files from Nextcloud, an SD card or another cloud storage are received properly, whether shared or opened with the app.
- Mail with very long lines, such as HTML newsletters, is no longer refused by servers.
- A message can no longer go out twice, or stay stuck "sending".
- If the connection drops right after sending, the message is not resent on its own: you decide.
- Without encryption, your password is no longer sent readably unless you allow it explicitly.
- One copy per recipient, even when listed in both To and Bcc.
- Attachments are deleted with their message, and kept when you resend one.
- The sent-mail retention period is now really applied.
- Compose screen: "Discard" starts from a blank screen, shares are no longer lost, no duplicate or ghost drafts, editing a queued message moves it back to drafts.
- Android's automatic backup is off; restoring checks the file first and applies it all at once.

## 0.1 — décembre 2026

### Français

Première version de MailGyver, reprise de Manymail de Bunny Pranav.

- Nouveau nom et nouvelle icône : un arobase et sa coupe mulet.
- L'app s'installe à côté de Manymail sans la remplacer.
- Ménage : plus de traces du projet d'origine, trois bibliothèques et du code inutiles en moins.

### English

First release of MailGyver, a fork of Manymail by Bunny Pranav.

- New name and new icon: an at sign with a mullet.
- Installs alongside Manymail without replacing it.
- Clean-up: no leftovers of the original project, three unused libraries and dead code removed.
