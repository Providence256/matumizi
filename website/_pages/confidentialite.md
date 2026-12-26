---
layout: page
lang: fr
title: Politique de confidentialité
permalink: /confidentialite/
alternate: /en/privacy/
---
{% include legal/fields.html %}

# Politique de confidentialité

<p class="lastUpdated">Dernière mise à jour : {{ updated }}</p>

Matumizi est une application de suivi des dépenses et de budget, publiée par {{ name }}, basé en République démocratique du Congo, ci-après « nous ». Cette page explique quelles données l'application utilise, pourquoi, où elles sont gardées et comment les supprimer.

En bref : vos données servent uniquement à faire fonctionner l'application. Nous ne les vendons pas, nous n'affichons pas de publicité et nous ne vous suivons pas d'une application à l'autre.

## 1. Les données que nous utilisons

### Votre compte
- **Adresse e-mail et mot de passe**, si vous créez un compte avec votre e-mail. Le mot de passe est géré par Firebase Authentication : nous ne le voyons jamais en clair.
- **Nom, adresse e-mail et identifiant Google**, si vous vous connectez avec Google.
- **Le nom que vous choisissez** d'afficher dans l'application.

### Vos données financières
Tout ce que vous saisissez dans l'application : comptes et soldes, catégories, transactions (montant, date, note), virements, budgets, objectifs d'épargne, dettes et remboursements, rappels, dépenses récurrentes et réglages.

Ces données sont gardées sur votre téléphone, chiffrées, et **synchronisées avec votre compte** pour que vous les retrouviez sur un autre téléphone.

### Les photos de reçus
Les photos que vous joignez à une transaction sont réduites (1600 pixels au plus) puis **enregistrées avec votre compte**, pour que vous les retrouviez sur un autre téléphone. Vous seul pouvez les voir. Quand vous retirez une photo ou supprimez la transaction, la photo est aussi effacée en ligne.

### Ce qui reste sur votre téléphone
- **Votre photo de profil** reste sur votre téléphone. Elle n'est envoyée nulle part.
- **Votre code PIN** est gardé dans le stockage sécurisé du téléphone, sous une forme qui ne permet pas de le retrouver. L'empreinte et la reconnaissance faciale sont vérifiées par le téléphone lui-même : l'application ne les reçoit jamais.
- **Les notifications de rappel** sont programmées sur le téléphone.

### Les rapports de plantage
Quand l'application plante ou rencontre une erreur grave, elle envoie un rapport technique : la trace de l'erreur dans le code, le modèle et le système du téléphone, la version de l'application, l'écran de l'application ouvert au moment de l'erreur et les précédents, un identifiant technique de l'installation et l'identifiant de votre compte (jamais votre e-mail). Les e-mails éventuellement présents dans un message d'erreur sont effacés avant l'envoi. Ces rapports ne contiennent pas vos montants, vos notes ni vos photos.

### Les statistiques d'utilisation
Pour savoir quelles fonctions servent et où l'application peut être améliorée, elle envoie des statistiques anonymes d'utilisation : les écrans ouverts et quelques actions (par exemple « une transaction a été ajoutée », « un budget a été créé », avec seulement leur type : dépense ou revenu, mensuel ou hebdomadaire), la langue, le thème, la devise par défaut, le modèle et le système du téléphone, le pays approximatif et un identifiant technique de l'installation. Elles ne contiennent **jamais vos montants, vos notes, vos noms de comptes, votre e-mail ni l'identifiant de votre compte**. Elles n'utilisent pas l'identifiant publicitaire du téléphone et ne servent pas à la publicité.

Avec ces statistiques, l'application mesure aussi ses performances : la durée de son démarrage, de la première synchronisation et des demandes de taux de change (adresse sans paramètres, code de réponse, taille), avec le modèle et le système du téléphone, le type de réseau (Wi-Fi ou mobile), l'opérateur et le pays approximatif.

Vous pouvez désactiver les statistiques et ces mesures à tout moment : Profil, Paramètres, Confidentialité, puis « Partager des statistiques anonymes ».

### Les autorisations demandées
- **Appareil photo et photos** : seulement quand vous ajoutez un reçu ou une photo de profil.
- **Notifications** : pour vos rappels de paiement.
- **Face ID / empreinte** : seulement si vous choisissez de verrouiller l'application.

## 2. Pourquoi nous utilisons ces données

- Vous connecter et protéger votre compte.
- Garder vos données et les synchroniser entre vos appareils.
- Vous envoyer les e-mails nécessaires au compte : confirmation de l'adresse, nouveau mot de passe, changement d'adresse.
- Trouver et corriger les plantages et les erreurs (rapports de plantage).
- Comprendre quelles fonctions sont utilisées, pour améliorer l'application (statistiques d'utilisation).

Nous le faisons parce que c'est nécessaire au service que vous demandez en utilisant l'application. Pour les rapports de plantage et les statistiques d'utilisation, c'est notre intérêt légitime à fournir une application qui fonctionne et qui s'améliore ; vous pouvez désactiver les statistiques dans les paramètres.

## 3. Les services qui nous aident

| Service | À quoi il sert | Données concernées |
| :--- | :--- | :--- |
| **Firebase Authentication** (Google) | Connexion et e-mails du compte | E-mail, nom, identifiant Google |
| **Cloud Firestore** (Google) | Synchronisation de vos données | Vos données financières |
| **Cloud Storage for Firebase** (Google) | Enregistrement des photos de reçus | Les photos que vous joignez à vos transactions |
| **Firebase Crashlytics** (Google) | Rapports de plantage et d'erreurs graves | Trace technique de l'erreur, modèle et système du téléphone, version de l'application, identifiant d'installation, identifiant du compte |
| **Google Analytics for Firebase** (Google) | Statistiques anonymes d'utilisation (désactivables) | Écrans ouverts et types d'actions, langue, thème, devise par défaut, modèle et système du téléphone, pays approximatif, identifiant d'installation. Sans montant, sans e-mail, sans identifiant publicitaire. |
| **Firebase Performance Monitoring** (Google) | Mesures de performance (désactivables avec les statistiques) | Durées du démarrage, de la synchronisation et des demandes de taux de change, modèle et système du téléphone, type de réseau, opérateur, pays approximatif, identifiant d'installation. Sans montant ni e-mail. |
| **Firebase App Check** (Google) | Vérifier que les demandes viennent bien de l'application officielle ou de la page de suppression du compte | Dans l'application : une attestation fournie par le téléphone (Play Integrity ou App Attest), sans donnée personnelle saisie par vous. Sur la page de suppression : reCAPTCHA Enterprise de Google, qui analyse le navigateur et l'utilisation de la page (adresse IP, informations techniques du navigateur) pour distinguer une personne d'un robot ([règles de confidentialité de Google](https://policies.google.com/privacy)) |
| **Firebase Hosting** (Google) | Ce site et les pages ouvertes depuis les e-mails | Les informations techniques de toute visite d'un site (adresse IP) |
| **Exchange Rate API** ([open.er-api.com](https://www.exchangerate-api.com)) | Taux de change pour convertir vos montants | Aucune donnée personnelle : seulement le code d'une devise. Comme pour tout site, le service voit l'adresse IP de votre téléphone. |

Google agit comme sous-traitant : il traite ces données pour nous, selon nos instructions ([conditions de traitement des données de Firebase](https://firebase.google.com/terms/data-processing-terms)).

## 4. Où sont gardées vos données

Les données synchronisées sont gardées par Google Cloud **aux États-Unis**. Pour les personnes de l'Union européenne, ce transfert est encadré par les clauses contractuelles types de la Commission européenne, prévues dans les conditions de Google.

## 5. Combien de temps

Vos données sont gardées tant que votre compte existe. Quand vous supprimez votre compte, elles sont effacées de nos serveurs et du téléphone. Les sauvegardes techniques de Google sont effacées ensuite, dans les délais prévus par Google.

Les rapports de plantage sont effacés automatiquement après 90 jours, les statistiques d'utilisation détaillées après 2 mois.

## 6. Supprimer votre compte

Vous pouvez supprimer votre compte et toutes vos données à tout moment :
- **dans l'application** : Profil, Paramètres, puis Supprimer mon compte ;
- **sur le web**, si vous n'avez plus l'application : [page de suppression du compte]({{ '/delete-account/' | relative_url }}).

La suppression est définitive.

## 7. Vos droits

Vous pouvez à tout moment accéder à vos données, les corriger, les supprimer ou les récupérer : l'application permet d'exporter toutes vos données en fichier JSON (Réglages > Compte > Exporter mes données), et vos transactions en fichier CSV. Pour toute autre demande, écrivez-nous à {{ email }}. Nous répondons sous 30 jours.

Si vous estimez que vos droits ne sont pas respectés, vous pouvez aussi vous adresser à l'autorité de protection des données de votre pays (en France, la [CNIL](https://www.cnil.fr)).

## 8. Sécurité

Les échanges avec nos serveurs sont chiffrés (HTTPS). Les données gardées sur le téléphone sont chiffrées, avec une clé conservée dans le stockage sécurisé du téléphone. Sur nos serveurs, vos données ne sont lisibles qu'avec votre compte. Vous pouvez aussi verrouiller l'application avec un code PIN, votre empreinte ou votre visage.

## 9. Enfants

Matumizi ne s'adresse pas aux enfants de moins de 13 ans, et nous ne collectons pas sciemment leurs données.

## 10. Changements

Si cette politique change, nous mettons à jour la date en haut de cette page. Pour un changement important, nous vous en informons dans l'application ou par e-mail.

## 11. Contact

{{ name }} — {{ email }}
