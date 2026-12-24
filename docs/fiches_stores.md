# Fiches des stores : réponses aux questionnaires

Réponses préparées le 19 décembre 2026 et mises à jour le 22 décembre (Crashlytics), le 23 décembre (photos de reçus dans Storage) et le 24 décembre (Google Analytics, puis Firebase Performance), d'après ce que l'app envoie vraiment (code de la version 1.0.0). Elles doivent rester d'accord avec la politique de confidentialité (`website/_pages/confidentialite.md`).

**À mettre à jour** dès qu'un de ces points change : connexion Apple (3.1), nouvel événement Analytics qui porterait une donnée personnelle.

## Ce que l'app envoie hors du téléphone

| Donnée | Où | Pourquoi |
| :--- | :--- | :--- |
| E-mail, nom affiché, identifiant du compte (uid Firebase, identifiant Google) | Firebase Authentication | Compte |
| Comptes, transactions (montant, date, note), budgets, objectifs, dettes, rappels, réglages | Cloud Firestore (`users/<uid>/…`) | Synchronisation |
| Photos de reçus jointes aux transactions (réduites à 1600 px) | Cloud Storage for Firebase (`users/<uid>/attachments/…`) | Synchronisation |
| Attestation de l'appareil (Play Integrity, App Attest) | Firebase App Check | Sécurité |
| Rapports de plantage : trace de l'erreur (e-mails effacés), modèle et système du téléphone, version, écran ouvert et précédents (modèle d'adresse, sans identifiant), identifiant d'installation Crashlytics, uid du compte | Firebase Crashlytics | Corriger les plantages (désactivé en debug) |
| Statistiques d'utilisation : écrans ouverts, actions (inscription, transaction, budget, virement, objectif, dette, rappel, export, restauration, verrou) avec leur seul type, langue, thème, devise par défaut, modèle et système, pays approximatif, identifiant d'instance Analytics. Ni montant, ni e-mail, ni uid, ni identifiant publicitaire (permission `AD_ID` retirée) | Google Analytics for Firebase | Améliorer l'app (désactivé en debug et en mode démo, désactivable dans Paramètres > Confidentialité) |
| Mesures de performance : durée du démarrage (et de chaque étape), de la première synchronisation et des demandes de taux de change (adresse sans paramètres, code, taille, type), modèle et système, type de réseau, opérateur, pays approximatif, identifiant d'installation | Firebase Performance Monitoring | Améliorer l'app (même interrupteur que les statistiques, désactivé en debug et en mode démo) |
| Code d'une devise | open.er-api.com | Taux de change (aucune donnée personnelle) |

Ce qui reste sur le téléphone et **n'est pas une collecte** au sens des stores : photo de profil, code PIN, empreinte ou visage, notifications de rappel, fichier CSV exporté (c'est l'utilisateur qui le partage).

Pas de publicité, pas de suivi entre apps, pas de vente ni de partage de données avec des tiers. Google (Firebase) agit comme sous-traitant, ce qui ne compte pas comme un « partage ».

---

## Google Play

### Sécurité des données (Contenu de l'application > Sécurité des données)

**Questions générales**
- L'app collecte ou partage des données utilisateur ? **Oui**.
- Les données sont chiffrées pendant le transfert ? **Oui** (HTTPS).
- Les utilisateurs peuvent demander la suppression de leurs données ? **Oui**. URL : `https://expense-tracker-96bbb.web.app/delete-account`.
- Type de connexion : nom d'utilisateur et mot de passe, plus connexion Google (OAuth).

**Types de données collectées** (aucune n'est partagée ; toutes sont obligatoires, sauf le nom)

| Catégorie Play | Type | Traitement éphémère | Obligatoire | Finalités |
| :--- | :--- | :--- | :--- | :--- |
| Informations personnelles | Adresse e-mail | Non | Oui | Fonctionnalité de l'app, Gestion du compte |
| Informations personnelles | Nom | Non | Non (facultatif) | Fonctionnalité de l'app, Gestion du compte |
| Informations personnelles | Identifiants utilisateur | Non | Oui | Gestion du compte |
| Informations financières | Autres informations financières | Non | Oui | Fonctionnalité de l'app |
| Photos et vidéos | Photos | Non | Non (facultatif : seulement si l'utilisateur joint un reçu) | Fonctionnalité de l'app |
| Infos et performances de l'app | Journaux de plantage | Non | Oui | Analyse |
| Infos et performances de l'app | Diagnostics (dont les mesures de performance) | Non | Oui | Analyse |
| Identifiants de l'appareil ou autres | Identifiants de l'appareil ou autres (identifiants d'installation Crashlytics et Analytics) | Non | Oui | Analyse |
| Activité dans l'app | Interactions avec l'app | Non | Non (désactivable dans les paramètres) | Analyse |

Ne pas cocher :
- Historique des achats : l'app ne vend rien.
- Position, contacts : rien de tout cela n'est collecté. Le pays approximatif d'Analytics est déduit de l'adresse IP, sans position précise : Google ne le compte pas comme « position » ; à vérifier sur la page des SDK ci-dessous.
- Identifiant publicitaire : non collecté (permission `com.google.android.gms.permission.AD_ID` retirée dans le manifeste). Répondre **Non** à la question « Votre app utilise-t-elle l'identifiant publicitaire ? ».

**À vérifier au moment de remplir** : la page de Google sur ce que les SDK Firebase déclarent eux-mêmes (https://firebase.google.com/docs/android/play-data-disclosure). Si Firebase Authentication, App Check, Crashlytics, Analytics ou Performance Monitoring y indiquent une donnée en plus (par exemple l'adresse IP ou un identifiant d'appareil), il faut l'ajouter ici.

### Classification du contenu (questionnaire IARC)
- Catégorie : **Utilitaire, productivité, communication ou autre**.
- Violence, sexe, langage grossier, drogues, jeux d'argent : **Non** partout.
- Les utilisateurs peuvent communiquer ou échanger du contenu entre eux ? **Non**.
- Partage de la position avec d'autres utilisateurs ? **Non**.
- Achat de biens numériques ? **Non**.
- Résultat attendu : **Tout public** (PEGI 3, ESRB Everyone).

### Public cible et contenu
- Tranche d'âge visée : **18 ans et plus**. Une app de finances personnelles ne vise pas les enfants, et cocher une tranche de moins de 13 ans ferait passer l'app sous les règles du programme Familles.
- L'app pourrait-elle attirer les enfants ? **Non**.

### Autres déclarations
- Publicités : **Non**.
- Alarmes exactes : sans objet (permission retirée en 2.5).
- Accès à l'app pour la revue : fournir un compte de test (e-mail et mot de passe) qui a déjà vérifié son e-mail.
- App financière : déclarer « Aucune de ces fonctionnalités » (pas de prêt, de banque, de cryptomonnaie ni de paiement).

---

## App Store

### Étiquettes de confidentialité (App Store Connect > App Privacy)
- Collectez-vous des données ? **Oui**.
- Suivi (« tracking ») : **Non** pour chaque type.

| Catégorie Apple | Type | Liée à l'identité | Finalité |
| :--- | :--- | :--- | :--- |
| Contact Info | Email Address | Oui | App Functionality |
| Contact Info | Name | Oui | App Functionality |
| Identifiers | User ID | Oui | App Functionality |
| Financial Info | Other Financial Info | Oui | App Functionality |
| User Content | Photos or Videos | Oui | App Functionality |
| Diagnostics | Crash Data | Oui (uid du compte joint) | App Functionality |
| Diagnostics | Other Diagnostic Data | Oui | App Functionality |
| Usage Data | Product Interaction | Non | Analytics |
| Diagnostics | Performance Data | Non | Analytics |

Google Analytics n'utilise pas l'IDFA (produit `FirebaseAnalytics` sans `IdentitySupport`) et l'app ne reçoit aucun uid : **non liée à l'identité, pas de suivi**, donc pas de demande App Tracking Transparency.

Ne pas cocher (pour les mêmes raisons que sur Google Play) : Purchases, Location, Device ID (les identifiants de Crashlytics et d'Analytics sont propres à l'installation, ce ne sont pas des identifiants de l'appareil au sens d'Apple), Advertising Data.

### Chiffrement (export compliance)
- `ITSAppUsesNonExemptEncryption = NO` est dans `ios/Runner/Info.plist` : App Store Connect ne posera plus la question à chaque build.
- Pourquoi « non » : l'app utilise HTTPS (fourni par iOS) et le chiffrement AES des données gardées sur le téléphone, Hive et le trousseau iOS. Ce chiffrement protège les données de l'utilisateur dans une app dont la fonction principale est le suivi de dépenses, pas la sécurité informatique. Ce cas est exempté par les règles américaines d'exportation (Category 5, Part 2, Note 3). C'est une déclaration faite en votre nom : si un jour l'app ajoute un chiffrement « propriétaire » ou de bout en bout, il faudra la revoir.

### Classement par âge
- Toutes les réponses à **Aucun** ou **Non**, accès web non restreint **Non** (l'app n'ouvre que nos pages légales et le site des taux). Résultat : **4+**.

### Fiche
- URL de la politique de confidentialité : `https://expense-tracker-96bbb.web.app/confidentialite/` (FR), `/en/privacy/` (EN).
- URL de support : le site, ou `mailto:softrafiki@gmail.com`.
- Compte de démonstration pour la revue : le même que pour Google Play.
- Apple impose aussi la suppression du compte dans l'app : c'est déjà fait (3.3).
