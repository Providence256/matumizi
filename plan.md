# Plan de mise en production — Expense Tracker

État de départ (relevé le 3 décembre 2026) : `flutter analyze` ne signale rien, 262 tests passent, tous les écrans ont été refaits et vérifiés en clair et en sombre.
Ce plan liste ce qui reste à faire pour publier sur le Play Store et l'App Store, phase par phase. Chaque sous-tâche a sa propre case, et chaque tâche se termine par un critère « Fini quand ».

**Légende**

- `[x]` : fait (déjà présent dans le code, vérifié le 3 décembre 2026)
- `[ ]` : à faire
- **P0** = bloque la publication · **P1** = à faire avant la publication · **P2** = juste après

**Méthode** : une tâche à la fois. Après chaque tâche terminée, je m'arrête pour que vous relisiez avant de passer à la suivante.

---

## Règles de code (valables pour toutes les tâches)

- **Séparation des responsabilités, selon l'architecture Riverpod d'Andrea Bizzotto** (feature-first, 4 couches ; voir le détail juste après).
- **Petits widgets composables** : un widget public par fichier, environ 150 lignes au plus par fichier d'écran. Une partie d'écran qui a un nom (en-tête, carte, ligne) devient un widget dans `widgets/`.
- **Flex plutôt que des tailles fixes** : dans les `Row` et `Column`, utiliser `Expanded`/`Flexible` avec des valeurs `flex`. Les tailles fixes ne restent que pour les icônes, les badges et les espacements venant du thème.
- **Journalisation** : `log()` de `dart:developer` (avec `name:`, `error:`, `stackTrace:`), jamais `print` ni `debugPrint`.
- **Thème** : les couleurs, styles de texte, rayons et espacements sont définis dans le `ThemeData` passé à `MaterialApp`, via les thèmes de composants et des `ThemeExtension`. Les widgets lisent `Theme.of(context)` au lieu de coder en dur des `Colors.*`, des `Color(0x…)`, des `fontSize:` ou des tests `Brightness.dark`.

### Architecture (Andrea Bizzotto, « Flutter App Architecture with Riverpod »)

**Organisation feature-first.** Une fonctionnalité correspond à ce que fait l'utilisateur (transactions, budgets, comptes…), pas à un écran. Chaque fonctionnalité a jusqu'à 4 couches, et une couche n'est créée que si elle sert.

```
lib/
  main.dart                     # appelle seulement AppBootstrap
  src/
    app.dart                    # MaterialApp.router, thème clair/sombre, l10n
    app_bootstrap.dart          # initialisation (Firebase, Hive, fuseaux, notifications)
    app_bootstrap_firebase.dart # variante production
    app_bootstrap_fakes.dart    # variante avec dépôts factices (démo, captures, tests)
    common_widgets/             # widgets partagés entre fonctionnalités
    constants/                  # clés, chemins des assets (pas de couleurs : voir theme/)
    exceptions/                 # AppException, ErrorLogger, AsyncErrorLogger
    localization/               # fichiers .arb et code l10n généré
    routing/                    # go_router, AppRoute, redirections, coquille des onglets
    theme/                      # ThemeData, ThemeExtension, palette
    utils/                      # formatage, Hive, Dio, extensions d'AsyncValue
    features/
      <feature>/
        presentation/           # widgets, écrans, contrôleurs (AsyncNotifier), état d'interface
        application/            # services qui coordonnent plusieurs dépôts
        domain/                 # modèles immuables et leur logique pure
        data/                   # dépôts (interface + implémentations), DTO, sources
```

**Règles de chaque couche.** Les dépendances vont dans un seul sens : presentation → application → data → domain.

- **domain** :
  - modèles immuables (`final`, `copyWith`, `==`/`hashCode`) ;
  - logique pure, en méthodes ou extensions (par exemple `BudgetProgress`) ;
  - aucun import de Riverpod, Firestore ou Hive (Hive sera retiré en 1.1 bis) ; Flutter seulement pour des types de valeur (`Color`, `TimeOfDay`, `Locale`).
- **data** :
  - un dépôt par source de données, chacun avec son provider (`xRepositoryProvider`) ;
  - les dépôts communiquent avec Hive, Firestore, Dio, Storage, et convertissent les DTO en modèles du domaine ;
  - chaque dépôt utile aux tests a une interface abstraite, plus une implémentation réelle (`HiveXRepository`, `FirestoreXRepository`) et une factice (`FakeXRepository`).
- **application** :
  - services sans état d'interface, qui coordonnent plusieurs dépôts (synchronisation, suppression de compte, planificateurs, conversion de devise) ;
  - aucun import de widgets.
- **presentation** :
  - les widgets ne font qu'afficher : ils lisent des providers (`watch`) et appellent les méthodes des contrôleurs ;
  - les contrôleurs (`AsyncNotifier` ou `Notifier`) gèrent l'état de l'écran (chargement, erreur) et appellent les services ou les dépôts ;
  - un widget peut lire directement le flux d'un dépôt pour un simple affichage, mais toute écriture passe par un contrôleur ;
  - les erreurs s'affichent via une extension `AsyncValueUI.showToastOnError(context)` appelée dans `ref.listen`.
- **Riverpod** :
  - plus de `StateNotifier` ni de `StateProvider` (API legacy) : uniquement `Notifier`, `AsyncNotifier`, `StreamNotifier` et des `Provider` simples ;
  - les dépendances sont injectées via les providers, et remplacées par des versions factices dans les tests (`overrides`).

---

## Décisions à prendre avant de commencer

Ces choix sont les vôtres. Ils conditionnent les phases 1.2, 2, 3 et 5.

- [x] Nom de l'app : **Matumizi** (votre décision du 4 décembre 2026). En swahili, « matumizi » veut dire « dépenses ». Sous-titre pour les stores : « Matumizi — Dépenses & Budget ». « Nzimbu » a été abandonné parce qu'une app porte déjà ce nom sur l'App Store.
- [ ] Faire valider le sens et la prononciation par des locuteurs, et vérifier que le nom est libre (Play Store, App Store, nom de domaine, réseaux sociaux).
- [x] Domaine : **matumizi.app** (votre décision du 4 décembre 2026 ; libre ce jour-là d'après Google Registry).
- [ ] Acheter `matumizi.app` chez un registraire (Cloudflare, Namecheap, OVH ou Gandi). En option, acheter aussi `matumizi.com` (libre aussi), pour que personne d'autre ne le prenne.
- [x] Identifiant de l'app : **`app.matumizi`** (le domaine écrit à l'envers), confirmé le 5 décembre 2026. Il ne pourra plus changer après la publication.
- [x] Dossier du projet renommé en `matumizi` (`~/Projects/flutter_projects/matumizi`), package Dart renommé en `matumizi` (imports `package:matumizi/...`), et `expense_tracker.iml` renommé en `matumizi.iml` (4 décembre 2026).
- [ ] Prévoir sur `matumizi.app` la politique de confidentialité, les CGU, la page de suppression de compte et l'e-mail de support (`support@matumizi.app`).
- [x] Projet Firebase : `expense-tracker-96bbb` devient **le projet de Matumizi seul** (votre décision du 14 décembre 2026, qui remplace celle du 5 décembre de créer un nouveau projet). Moteki en est retiré et aura plus tard son propre projet. L'identifiant `expense-tracker-96bbb` ne peut pas changer, mais seuls les développeurs le voient ; le nom affiché du projet et le nom public peuvent devenir « Matumizi » (voir 2.1).
- [ ] Connexion Google et Apple : les mettre en place, ou retirer les boutons. Apple impose « Se connecter avec Apple » dès qu'une autre connexion sociale est proposée sur iOS. « Se connecter avec Apple » demande l'Apple Developer Program payant (voir 2.3).
- [x] Adresse publique de la politique de confidentialité et des CGU : https://expense-tracker-96bbb.web.app/confidentialite/ et /conditions/ (anglais : /en/privacy/, /en/terms/), le 19 décembre 2026 ; `matumizi.app` plus tard.
- [ ] Apple Developer Program (99 $ par an) : pas encore inscrit (5 décembre 2026). Nécessaire pour l'App Store, TestFlight et « Se connecter avec Apple » (voir 2.3).
- [x] Plateformes : **uniquement Android et iOS** (votre décision du 28 décembre 2026). Les dossiers `macos/`, `linux/`, `windows/` et `web/` sont supprimés (branche `remove-desktop-platforms`). La page de suppression du compte n'en dépend pas (`hosting/`, `website/`).
- [x] Génération de code Riverpod : **oui**, `riverpod_generator` et l'annotation `@riverpod` (votre décision du 3 décembre 2026). Les contrôleurs de 1.2 sont écrits ainsi.
- [x] `hive_generator` retiré (votre décision du 4 décembre 2026) : il bloquait `analyzer` en 6.4.1, incompatible avec `riverpod_generator` 4. Les 4 adaptateurs qu'il avait générés (`category`, `currency`, `exchange_rates`, `reminder`) restent dans le code et se modifient désormais à la main. Un `build.yaml` empêche `build_runner` d'écrire dans les dossiers `domain/`.

---

## Phase 1 — Fondations du code (P1)

À faire en premier : toutes les phases suivantes s'appuient dessus. L'ordre compte : on déplace d'abord les fichiers vers l'architecture cible (1.1), ensuite tout le reste se fait directement aux bons endroits.

### 1.1 Passer à l'architecture d'Andrea Bizzotto (`lib/src/`, feature-first) — ✅ faite le 3 décembre 2026

Résultat : `lib/` ne contient plus que `main.dart`, `firebase_options.dart` (généré par FlutterFire, qui l'attend à cet endroit) et `src/`. `flutter analyze` ne signale rien et les 262 tests passent. Une sauvegarde de l'état d'avant est dans le scratchpad (`backup/before_1_1.tgz`).

**Socle `lib/src/`**

- [x] Créer `lib/src/` et y déplacer `lib/features/`.
- [x] `lib/common/widgets/` vers `lib/src/common_widgets/`.
- [x] `lib/routing/` vers `lib/src/routing/`.
- [x] `lib/constants/app_assets.dart` vers `lib/src/constants/`.
- [x] `lib/themes/*` et `lib/constants/app_colors.dart` vers `lib/src/theme/`.
- [x] `lib/l10n/` vers `lib/src/localization/` (`arb-dir` mis à jour dans `l10n.yaml`, `flutter gen-l10n` relancé).
- [x] `money_format.dart`, `convert_currency_helper.dart`, `readable_color.dart` et `format_date_provider.dart` vers `lib/src/utils/`.
- [x] `lib/core/network/dio_client.dart` vers `lib/src/utils/dio_provider.dart`.
- [x] `lib/persistence/hive_data_store.dart` vers `lib/src/utils/local_storage/`.
- [x] `lib/core/domain/app_error.dart` vers `lib/src/exceptions/app_exception.dart`, avec l'enum `AppError` renommé en `AppException`.

**Point d'entrée**

- [x] `lib/main.dart` réduit de 310 à 12 lignes.
- [x] `lib/src/app.dart` : `MyApp` (`MaterialApp.router`, thèmes, l10n).
- [x] `lib/src/app_bootstrap.dart` : classe `AppBootstrap` avec `initCommon()`, `createRootWidget()` et `startServices()` (rappels, transactions récurrentes, widget d'accueil, planificateurs).
- [x] `lib/src/app_bootstrap_firebase.dart` : extension `createFirebaseProviderContainer()` (Firebase, Hive, notifications, verrouillage, synchronisation, session, suppression de compte).
- [x] `lib/src/app_bootstrap_fakes.dart` : reporté en 7.1, puis fait le 22 décembre 2026 (extension `createFakesProviderContainer()`, utilisée par le mode démo).
- [x] L'ouverture d'un écran depuis une notification ou depuis le widget d'accueil est dans `lib/src/routing/launch_route_handler.dart`. Je l'ai mise dans `routing/` plutôt que dans `home_widget/application/`, parce qu'elle gère aussi les notifications et pilote le routeur.

**Modèles vers le `domain/` de leur fonctionnalité**

- [x] `transaction.dart` vers `features/transaction/domain/`.
- [x] `transaction_state.dart` vers `features/transaction/presentation/`.
- [x] `account.dart` vers `features/account/domain/`.
- [x] `category.dart` et `category.g.dart` vers `features/category/domain/`.
- [x] `category_state.dart` vers `features/category/presentation/`.
- [x] `currency.dart`, `exchange_rates.dart` et leurs `.g.dart` vers `features/currency/domain/`.
- [x] `color_adapter.dart` vers `lib/src/utils/local_storage/adapters/`.
- [x] Fichiers `.g.dart` déplacés avec leur modèle (`part of` relatif, inchangé) ; identifiants des adaptateurs Hive inchangés.

**Services transverses vers des fonctionnalités**

- [x] Taux de change : dépôts local et distant vers `currency/data/`, `exchange_rate_service.dart` et `currency_service.dart` vers `currency/application/`, `currency_convertor_state.dart` vers `currency/presentation/`.
- [x] Synchronisation : `remote_store`, `firestore_remote_store` et `sync_codecs` vers `features/sync/data/` ; `sync_service` et `user_sync` vers `features/sync/application/`.
- [x] Notifications : `notification_service.dart` et `notification_utils.dart` vers `features/notifications/data/`. `notification_utils` dépend du plugin de notifications, donc il va dans `data/`, pas dans `domain/`.
- [x] Pièces jointes : `attachment_storage.dart` vers `features/transaction/data/attachment_repository.dart`, avec `AttachmentStorage` renommé en `AttachmentRepository`.
- [x] Session : `session.dart` vers `features/authentication/data/`, et non dans `application/` comme prévu, parce que tous les dépôts la lisent (une couche `data` ne doit pas dépendre d'`application`).

**Fichiers rangés dans la mauvaise couche**

- [x] `reminder_save_provider.dart` de `reminder/domain/` vers `reminder/presentation/`.
- [x] `home_widget_updater.dart` vers `home_widget/application/`.
- [x] Les adaptateurs Hive `time_of_day_adapter.dart` et `reminder_frequency_option_adapter.dart` de `reminder/domain/` vers `reminder/data/`.
- [x] `transaction_type_adapter.dart` de `transaction/presentation/widgets/` vers `transaction/data/`.
- [x] L'enum `FrequencyOptions`, déclaré dans un widget, déplacé dans `reminder/domain/frequency_options.dart`.
- [x] Les états de formulaire de `domain/` vers `presentation/` : `reminder_form_data`, `budget_form_data`, `category_form_state`, `category_args`, `transfer_form_data`.
- [x] Préférences séparées en trois parties : modèle (`domain/`), dépôt Hive (`data/`) et contrôleur :
  - [x] `AppPreferences` : `settings/domain`, `AppPreferencesRepository`, puis `AppPreferencesController` dans `settings/application` (et `app_locale.dart` pour `appLocaleProvider` et `appLocalizationsProvider`).
  - [x] `NotificationSettings` : `settings/domain`, `NotificationSettingsRepository`, `NotificationSettingsController` dans `settings/application`.
  - [x] `DailyReminderSettings` : `reminder/domain`, `DailyReminderSettingsRepository`, `DailyReminderSettingsController` dans `reminder/application`.
  - [x] « Masquer les montants » : `AmountsVisibilityRepository`, puis `AmountsHiddenController` dans `home/presentation`.
  - [x] Photo de profil : `ProfilePhotoRepository`, puis `ProfilePhotoController` dans `profile/presentation`.
  - Les contrôleurs lus par des services (planificateurs, alertes) sont dans `application/`, ceux lus seulement par l'interface dans `presentation/`.
- [x] Verrouillage : `AppLockState` et `PinCheck` vers `lock/domain/app_lock_state.dart`, stockage sécurisé dans `lock/data/app_lock_repository.dart`. `AppLockController` reste dans `application/` : c'est un état global, lu par l'écran de verrouillage, les réglages et le widget d'accueil, pas un état propre à un écran.

**Navigation (centralisée, comme chez Andrea)**

- [x] `app_router.dart` découpé (de 507 à 397 lignes) :
  - `app_route.dart` (l'enum `AppRoute`) ;
  - `app_startup_redirect.dart` (`appRedirect`) ;
  - `fade_through_page.dart` (la transition) ;
  - `scaffold_with_nested_navigation.dart` (la coquille des onglets, ex-`ApplicationScreen`).

**Vérification**

- [x] Aucun `domain/` n'importe Riverpod, Firestore ou une autre couche.
- [x] Aucun `domain/` n'importe Hive : fait le 26 décembre 2026 (tâche 1.1 bis ci-dessous).
- [x] Les imports Flutter restants dans `domain/` ne servent qu'à des types de valeur (`Color`, `TimeOfDay`, `IconData`, `ThemeMode`, `Locale`). On les garde.
- [x] Aucune couche `data/` n'importe `application/` ou `presentation/`.
- [x] Aucun `application/` n'importe `presentation/` (fait en 1.2).
- [x] Aucun widget n'écrit directement dans un dépôt (fait en 1.2). Il y avait 7 appels :
  - `add_goal_screen.dart:95` et `goal_details_screen.dart:70` ;
  - `add_debt_screen.dart:96`, `debt_details_screen.dart:68` et `debt_details_screen.dart:260` ;
  - `edit_recurring_screen.dart:75` et `edit_recurring_screen.dart:101`.
- [x] Dossiers vides supprimés : `lib/models`, `lib/service`, `lib/persistence`, `lib/core`, `lib/common`, `lib/constants`, `lib/themes`, `lib/routing`, `lib/l10n` et `lib/features`.
- [x] Imports des tests mis à jour (les tests qui construisaient un contrôleur avec une boîte Hive passent maintenant par le dépôt).
- **Fini quand** : ✅ `lib/` ne contient que `main.dart`, `firebase_options.dart` et `src/` ; `analyze` ne signale rien ; les 262 tests passent.

### 1.1 bis Sortir Hive du `domain/` — ✅ faite le 26 décembre 2026 (branche `hive-out-of-domain`)

Les modèles `Account`, `Category`, `Transaction`, `Currency`, `ExchangeRates`, `Budget`, `Debt`, `SavingsGoal`, `RecurringTransaction`, `Reminder` et `Transfer` portaient leurs annotations ou adaptateurs Hive. Leurs adaptateurs sont maintenant dans `data/`, avec exactement les mêmes `typeId` et numéros de champs : les données déjà enregistrées restent lisibles. Rien ne change pour les utilisateurs.

- [x] Les 13 adaptateurs (11 modèles, plus les versements des objectifs et des dettes) sont dans `<feature>/data/` (`account_adapter.dart`, `debt_adapters.dart`…), recopiés tels quels : mêmes `typeId`, mêmes numéros de champs. Les 4 qui étaient générés (`Category`, `Currency`, `ExchangeRates`, `Reminder`) sont maintenant écrits à la main ; plus de `*.g.dart` Hive. Chaque fichier rappelle en tête que ces numéros ne doivent jamais changer.
- [x] `@HiveType`, `@HiveField`, les `part '*.g.dart'` et les imports de Hive retirés des modèles : aucun `domain/` n'importe plus Hive.
- [x] Test de compatibilité (`test/hive_compatibility_test.dart`) : `test/fixtures/hive_records.json` garde les octets exacts écrits par les anciens adaptateurs pour les données du mode démo (66 enregistrements, les 13 types). Chacun doit être relu comme le même type et réécrit à l'octet près. Vérifié : un numéro de champ changé fait échouer le test.

### 1.2 Contrôleurs Riverpod modernes (plus d'API legacy) — ✅ faite le 4 décembre 2026

Résultat : plus aucun `StateNotifier` ni `StateProvider`. Tous les contrôleurs sont des `Notifier` ou `AsyncNotifier` générés avec `@Riverpod`. `flutter analyze` ne signale rien et 266 tests passent (262 + 4 nouveaux).

**Fondations**

- [x] `riverpod_annotation` 4.0.8 et `riverpod_generator` 4.0.10 ajoutés (`flutter_riverpod` passe en 3.5.0), et `hive_generator` retiré (voir les décisions).
- [x] `build.yaml` : la génération ne touche pas aux dossiers `domain/`.
- [x] Les noms des providers ne changent pas (`@Riverpod(name: 'accountSaveProvider')`…), donc les écrans gardent leurs appels.
- [x] `src/utils/async_value_ui.dart` : l'extension `AsyncValueUI.showToastOnError(context)`.
- [x] Les 7 `ref.listen` qui affichaient les erreurs à la main l'utilisent : compte, catégorie, rappel, transaction, virement, budget et connexion.
- [x] `src/utils/id_generator.dart` : `idGeneratorProvider` remplace les `generatedId` injectés par constructeur. Les tests le remplacent pour avoir des identifiants prévisibles.
- [x] Les contrôleurs en auto-dispose lisent leurs dépendances avant le premier `await` et ne modifient leur état que si `ref.mounted`.

**Contrôleurs d'enregistrement** (`AsyncNotifier`, classes renommées en `…Controller`)

- [x] `account_save_provider.dart` (`AccountSaveController`)
- [x] `category_save_provider.dart` (`CategorySaveController`)
- [x] `reminder_save_provider.dart` (`ReminderSaveController`)
- [x] `transaction_save_notifier.dart` (`TransactionSaveController`) : le moteur des récurrences passe par `recurringEngineProvider`, et non plus par un rappel injecté.
- [x] `transfer_save_notifier.dart` (`TransferSaveController`)
- [x] `auth_controller.dart`
- [x] En plus du plan : `budget_providers.dart` (`BudgetFormController`, `BudgetSaveController`).

**Contrôleurs de formulaire** (`Notifier`, en famille quand ils éditent un élément)

- [x] `account_form_controller.dart`
- [x] `category_form_controller.dart`
- [x] `reminder_form_controller.dart`
- [x] `transaction_controller.dart`
- [x] `transfer_form_controller.dart`

**Listes et filtres**

- [x] `account_controller.dart` : la liste des comptes et les soldes vont dans `account/application/accounts_service.dart`, et les montants convertis des formulaires dans `account/presentation/converted_amount_providers.dart`.
- [x] `transaction_list_controller.dart` : supprimé (inutilisé).
- [x] `all_transactions_providers.dart` : `TransactionFilterController` (`update`, `clear`).
- [x] `transaction_type_provider.dart` : `TransactionTypeController`.
- [x] `budget_providers.dart`
- [x] `overview_providers.dart` : `SelectedMonthController.select` porte maintenant la règle « jamais après le mois en cours », qui était dans le widget. `OverviewPeriodController` et `ChartStyleController` aussi.

**Préférences et état global**

- [x] `AppPreferencesController`, `NotificationSettingsController`, `DailyReminderSettingsController`, `AmountsHiddenController` et `ProfilePhotoController` : ils lisent leur dépôt via son provider. Les tests remplacent donc le dépôt (`xRepositoryProvider.overrideWithValue`), plus le contrôleur.
- [x] `AppLockController` : `appLockRepositoryProvider` et `biometricAuthProvider` ajoutés dans `lock/data/`. L'amorçage appelle `load()` via le conteneur, avant le premier écran.
- [x] `SessionController` : surchargé dans l'amorçage avec `sessionProvider.overrideWith(() => SessionController(...))`.
- [x] `currency_service.dart` : `DefaultCurrencyController`. `selectedCurrencyProvider` et `currentCurrencyProvider` supprimés (inutilisés).

**Reportés depuis 1.1**

- [x] `GoalController`, `DebtController` et `RecurringController`. Ils couvrent les 7 appels prévus, plus l'ajout et la suppression de versements (objectifs et dettes), qui écrivaient aussi directement. La création des identifiants et le calcul d'une nouvelle règle de récurrence ont quitté les widgets.
- [x] En plus du plan : `ForgotPasswordController` pour l'envoi de l'e-mail de réinitialisation.
- [x] Providers dérivés déplacés dans `application/` : `account/application/accounts_service.dart` et `overview/application/reports_service.dart`.

**Vérification**

- [x] Plus aucun import de `flutter_riverpod/legacy.dart`.
- [x] Les tests des contrôleurs passent par `ProviderContainer` et des `overrides` de dépôts. Nouveaux tests : borne du mois sélectionné (`overview_controllers_test.dart`) et changement de règle d'une récurrence (`recurring_test.dart`). Les dépôts factices `FakeXRepository` restent prévus en 7.1.
- **Fini quand** : ✅ `grep -rn "legacy.dart\|StateNotifier\|StateProvider" lib` ne trouve rien, et les tests passent.

### 1.3 Journalisation avec `dart:developer` — ✅ faite le 4 décembre 2026

Résultat : plus aucun `print` ni `debugPrint` dans `lib/`. `flutter analyze` ne signale rien et 269 tests passent (266 + 3 nouveaux).

- [x] `src/exceptions/error_logger.dart` : `ErrorLogger` (`logError`, `logAppException`) écrit avec `log()` de `dart:developer` (`name: 'matumizi'`, `level`, `error`, `stackTrace`), et `errorLoggerProvider`. Une erreur attendue (hors ligne, widget non pris en charge) est un avertissement (900), les autres sont graves (1000).
- [x] `src/exceptions/async_error_logger.dart` : `ProviderObserver` enregistré sur le conteneur de `app_bootstrap_firebase.dart`. Riverpod 3 passe par `providerDidFail` à la fois pour un provider qui lève une exception et pour un contrôleur en `AsyncError`. Il n'écoute donc que celui-là (un test vérifie qu'une erreur n'est journalisée qu'une fois).
- [x] L'appel de `debugPrint` du lancement depuis le widget d'accueil (ancien `main.dart:175`) : déjà disparu en 1.1.
- [x] `dio_provider.dart` : `LogInterceptor` écrit avec `log()` (`name: 'matumizi.http'`), toujours seulement en mode debug.
- [x] `exchange_rate_remote_repository.dart` : `print` remplacé (avertissement, les taux en cache prennent le relais).
- [x] `sync_service.dart` : les 4 appels passent par `ErrorLogger`, transmis par `UserSync` à `SyncService` et `SettingsSync`.
- [x] `home_widget_updater.dart`, `daily_tracking_scheduler.dart`, `payment_reminder_scheduler.dart`, `weekly_summary_scheduler.dart`, `budget_alert_service.dart` : remplacés, avec la pile d'appels en plus (`catch (e, st)`).
- [x] Les services reçoivent `ErrorLogger` en paramètre facultatif (par défaut `const ErrorLogger()`, donc les tests existants ne changent pas), et leurs providers passent `errorLoggerProvider`. L'amorçage crée une seule instance pour le conteneur, `UserSync` et le widget d'accueil : la phase 6 n'aura qu'à la remplacer pour envoyer vers Crashlytics.
- [x] Règle de lint `avoid_print` activée explicitement. Aucune règle n'existe pour `debugPrint` : la CI le cherchera (voir 7.3).
- **Fini quand** : ✅ `grep -rnE "print\(|debugPrint\(" lib` ne trouve rien.

### 1.4 Thème centralisé dans `MaterialApp` — ✅ faite le 4 décembre 2026, thèmes de composants le 23 décembre 2026

Résultat : hors des exceptions, `grep -rnE "Colors\.|Color\(0x|Brightness\.dark|fontSize:" lib/src/features lib/src/common_widgets` ne trouve plus rien (460 occurrences avant). Les 60 captures (30 écrans, clair et sombre) sont identiques au pixel près à celles prises avant. `flutter analyze` ne signale rien et 269 tests passent, plus le nouveau test de contraste.

**Regroupement**

- [x] `lib/src/theme/` contient tout le thème, avec un `README.md` (rôle de chaque fichier, ajout d'un jeton, exceptions).
- [x] `AppColors` est la palette brute, que seul le thème lit (sauf les couleurs choisies par l'utilisateur, voir les exceptions).

**Extensions de thème** (chacune avec ses versions clair et sombre, `copyWith` et `lerp`)

- [x] `AppPalette` (`app_palette.dart`) : les couleurs par rôle. Celles du plan (`income`, `expense`, `transfer`, `heroBackground`, `card` pour `surfaceGroup`, `cardBorder` pour `outlineSubtle`, `textMuted`, `success`, `warning`, `danger`, `chartIncome` et `chartExpense` pour `chartSeries`), plus celles trouvées en migrant (surfaces de contrôle, ombres, squelette, photos, aperçus de l'écran Apparence, bouton Apple…).
- [x] Teintes : `palette.tint(couleur, Tint.x)`, plus les raccourcis `badgeTint`, `fieldTint` et `selectedTint`. On trouvait 9 couples d'opacité clair/sombre différents (0,12/0,2 pour les badges, 0,14/0,22 pour les champs…). Les fusionner en un seul couple 0,1/0,2 aurait changé le rendu. L'énumération `Tint` garde donc les 9 niveaux, nommés.
- [x] `AppShapes` : `card` 20, `itemCard` 22, `hero` 28, `field` 14, `pill` 16, `badge` 12 (valeurs réelles, utilisées par les widgets communs).
- [x] `AppSpacing` : `xs` 4, `sm` 8, `md` 12, `lg` 20, `xl` 24 et `screen` 24. Ces valeurs ne sont pas encore utilisées par les écrans : elles le seront en 1.5, au fil des découpages.
- [x] `AppTextStyles` : `heroLabel`, `heroAmount`, `heroCaption` (l'ancienne extension `HeroText` sur `TextTheme` est supprimée), les styles des cartes (`itemTitle`, `itemMuted`, `itemAmount` et leurs tailles, l'ancienne classe `ItemText` est supprimée), et un style nommé pour chaque `fontSize:` qu'il y avait dans les widgets. Ces styles sont construits à partir du thème de texte final, géométrie typographique comprise, sinon le texte se décalait d'un pixel.
- [x] `AppMenuColors` : la couleur d'icône de chaque entrée des menus Profil et Paramètres.
- [x] Accès court : `extension ThemeX on BuildContext` (`context.palette`, `context.shapes`, `context.spacing`, `context.textStyles`, `context.menuIcons`), dans `theme_x.dart`. Avec un `MaterialApp` sans `AppTheme` (les tests de widgets), on obtient les valeurs claires ou sombres par défaut.
- [x] Extensions enregistrées dans `AppTheme.lightTheme` et `AppTheme.darkTheme`.

**Thèmes de composants** — ✅ faits le 23 décembre 2026 (branche `component-themes`)
Inventaire de chaque composant de la liste dans l'app, puis captures des sélecteurs et des dialogues avant et après (`test_regression/components_golden_test.dart`, nouveau, puisque les captures d'écrans ne les ouvrent pas). Les 64 captures d'écrans restent identiques au pixel près.

- [x] Décidé le 23 décembre 2026 : **accent orange** sur tous les sélecteurs de date et d'heure, et **coins à 20** (ceux des cartes) sur tous les dialogues et sélecteurs. Avant : orange pour les transactions et les rappels, violet pour les dettes, objectifs, récurrences et le rappel quotidien ; coins à 10, 20 ou 28 selon le dialogue.
- [x] `dialogTheme`, `datePickerTheme`, `timePickerTheme` (clair et sombre) : `lib/src/theme/picker_theme.dart`. La surcharge orange de `date_time_card.dart` et l'arrondi écrit dans `custom_dialog.dart` sont retirés. Les dialogues de `calendar_date_picker2` reçoivent les coins et la couleur du thème (en sombre, leur fond était plus noir que celui des autres dialogues).
- [x] Défaut corrigé au passage : en clair, l'heure sélectionnée du cadran était blanche sur violet pâle (presque illisible), et le cadran et la minute n'avaient pas de fond visible.
- [x] Pas utiles, car le composant n'est pas utilisé : `cardTheme` (aucune `Card`), `chipTheme` (les chips sont nos `AnimatedChoiceChip`), `snackBarTheme` (les messages passent par toastification), `navigationBarTheme` (l'app utilise `BottomNavigationBar`, déjà thémée), `segmentedButtonTheme`.
- [x] Pas utiles, car les valeurs par défaut sont déjà les bonnes : `iconTheme`, `bottomSheetTheme` (clair : fond blanc et poignée grise déjà réglés), `progressIndicatorTheme` (violet par défaut ; les anneaux d'objectifs gardent leur couleur), `dividerTheme` (clair : `outlineVariant` est déjà la couleur par défaut, et chaque séparateur choisit la sienne).
- [x] Laissés dans les widgets, car ce sont des variantes voulues et pas un style commun : `outlinedButtonTheme`, `textButtonTheme`, `iconButtonTheme` (boutons de suppression teintés en rouge, boutons violets teintés, bouton Apple).

**Migration des composants communs**

- [x] `item_card.dart`, `hero_card.dart`, `segmented_pill.dart`, `animated_choice_chip.dart`, `picker_field.dart`, `menu_group.dart`, `skeleton.dart`, `custom_dialog.dart`, `empty_screen_widget.dart`, plus `title_widget.dart`, `primary_button.dart`, `icon_container.dart`, `dialog_actions.dart`.

**Migration des écrans les plus chargés**

- [x] `home_dashboard.dart`, `profile_screen.dart`, `appearance_screen.dart` (les mini-aperçus clair et sombre lisent `AppPalette.light` et `AppPalette.dark`, quel que soit le mode en cours), `settings_screen.dart`, `overview_screen.dart`, `bar_chart_widget.dart`, `add_goal_screen.dart`, `date_time_card.dart`.

**Migration des autres fonctionnalités**

- [x] transfer, transaction, budget, reminder et recurring, lock, currency, debts et goals, account, auth et onboarding, home.
- [x] `Colors.transparent` remplacé par la même couleur à opacité nulle (`couleur.withValues(alpha: 0)`) : rendu identique au repos, et les animations ne passent plus par du noir transparent.

**Exceptions à garder telles quelles**

- [x] Documentées dans `lib/src/theme/README.md` :
  - les couleurs choisies par l'utilisateur : `AppColors.allColors` (comptes, catégories, couleur par défaut d'une catégorie) et `AppColors.goalColors` (objectifs, liste sortie de `add_goal_screen.dart`) ;
  - les couleurs de marque : le bouton Apple lit `palette.appleButton` (noir en clair, blanc en sombre, comme Apple l'exige) ;
  - `default_categories.dart` (ce sont des données).

**Tests**

- [x] `test/theme/contrast_test.dart` : texte principal, liens, cartes héros, bouton Apple et visionneuse de photos sont au-dessus de 4,5:1 dans les deux modes. **Dix couples sont en dessous aujourd'hui.** Les remonter change le rendu : c'est une décision de design. Le test les liste (ignorés, avec leur ratio) :
  - gris atténué sur carte, en clair (2,75) ;
  - gris d'aide sur carte (4,61 en clair, 3,61 en sombre) ;
  - gris neutre sur carte, en clair (2,68) ;
  - blanc sur l'orange (2,83) ;
  - blanc sur le vert « succès » (3,21) ;
  - montant vert en clair (3,30) ;
  - montant rouge (4,23 en clair, 3,93 en sombre).
- [x] Captures : `test_regression/screens_golden_test.dart` (lancé à part, pas par `flutter test`). Il reprend 30 écrans, en clair et en sombre, sur des données Hive réelles et fixes. Les 60 captures sont identiques à celles prises avant la migration. Une tolérance de 0,01 % s'applique à « Budgets » seulement : son repère « où on devrait en être » bouge à chaque seconde. La base pourra servir en 7.1.

- **Fini quand** : ✅ hors de `lib/src/theme/` et des exceptions, le `grep` ne trouve rien, et les captures sont inchangées.

### 1.5 Découper les gros widgets en petits composants — ✅ faite le 4 décembre 2026

Résultat : plus aucun fichier de `lib/src/features` ne dépasse 300 lignes (le plus long en fait 294 ; il y en avait 16 au-dessus, jusqu'à 913). `flutter analyze` ne signale rien, et 289 tests passent, dont `home_fits_screen_test`, `long_text_test` et `french_layout_test` (10 tests de contraste restent ignorés, voir 1.4). Les 60 captures sont identiques à celles d'avant, sauf le changement voulu du champ de montant (voir plus bas).

Méthode : chaque widget sorti devient un fichier de `widgets/`. Il devient public s'il est utilisé ailleurs, avec un nom précis (`FilterOption`, `AppearanceGroup`, `TransactionTotals`… plutôt que `Option`, `Group`, `Totals`) et une `key`.

**`home_dashboard.dart` (913 lignes), un fichier par widget**

- [x] `home_header.dart`
- [x] `balance_hero.dart` (avec `_MonthPill`)
- [x] `quick_actions.dart`
- [x] `glance_cards.dart`
- [x] `monthly_budget_card.dart`
- [x] `savings_goal_card.dart`
- [x] `gradient_bar.dart`
- [x] `goal_ring.dart`
- [x] `dashboard_card.dart` (avec `EmptyCardContent` et les styles communs des cartes)
- [x] `home_dashboard.dart` ne garde que `BudgetAndGoalCards` (18 lignes).

**`all_transactions_screen.dart` (691)**

- [x] Pastilles de filtre : `transaction_filter_bar.dart`
- [x] `_TotalPill` : `transaction_totals.dart`
- [x] Liste groupée par jour : `grouped_transaction_list.dart`
- [x] Feuille de filtres : `transaction_filter_sheet.dart` (`pickOneInSheet`, `pickManyInSheet`)
- [x] `no_results.dart`

**`overview_screen.dart` (624)**

- [x] Sélecteur de période : `period_selector.dart`
- [x] Cartes revenus et dépenses : `overview_totals.dart`
- [x] Carte du graphique : `statistics_card.dart`, plus `chart_style_card.dart` et `chart_filter_sheet.dart`
- [x] Liste des catégories : `categories_card.dart`
- [x] `overview_content.dart` assemble les trois cartes (60 lignes) ; `overview_section_card.dart`

**Autres fichiers de plus de 300 lignes**

- [x] `appearance_screen.dart` : `theme_card.dart`, `theme_preview.dart`, `language_row.dart`, `appearance_section.dart`
- [x] `history_summary_card.dart` : `transfer_row.dart`, `transfer_detail_sheet.dart`
- [x] `profile_screen.dart` : `profile_header.dart`, qui est lui-même découpé en `profile_avatar_button.dart`, `email_chip.dart` et `profile_photo_picker.dart` ; plus `edit_name_dialog.dart`
- [x] `debt_details_screen.dart` : `debt_summary_card.dart`, `debt_payment_row.dart`, `repayment_sheet.dart`
- [x] `account_wallet.dart` : remplacé par `account_card_carousel.dart`, `account_bank_card.dart` et `accounts_breakdown.dart`
- [x] `bar_chart_widget.dart` : un fichier par style. `period_bar_chart.dart` (barres), `period_line_chart.dart` (courbe) et `income_expense_donut.dart` (camembert), avec `chart_series.dart` pour les données, les axes et la grille. `BarChartWidget` ne fait plus que choisir le style.
- [x] `goal_details_screen.dart` : `goal_summary_card.dart`, `goal_move_row.dart`, `goal_amount_sheet.dart`
- [x] `transaction_details_screen.dart` : `transaction_details_body.dart`
- [x] `transaction_screen.dart` : `transaction_form_fields.dart` (les champs du formulaire)
- [x] `auth_screen.dart` : `app_logo_badge.dart`, `or_divider.dart`, `social_sign_in_buttons.dart`
- [x] `home_screen.dart` : `transaction_list.dart`, `transaction_tile.dart`
- [x] `add_goal_screen.dart` : déjà sous 300 lignes après la 1.4 (sa palette est passée dans `AppColors.goalColors`)
- [x] Hors présentation, pour tenir le critère :
  - `sync_codecs.dart` : les codecs passent dans `money_codecs.dart` et `planning_codecs.dart` ;
  - `sync_service.dart` : `collection_sync.dart` et `settings_sync.dart` ;
  - `notification_service.dart` : les quatre messages de l'app (alerte de budget, récap, rappel quotidien, rappels de paiement) passent dans une extension, `notification_messages.dart`, un fichier `part` pour garder l'accès aux méthodes privées de planification.

**Tailles fixes → `Flex`**

- [x] Le bouton de devise à côté d'un champ de montant (92 px) prend maintenant une part de la ligne (`Expanded(flex: 2)` contre `flex: 5` pour le champ). Il change de moins de 3 px sur un téléphone moyen, mais suit la largeur de l'écran. Les captures des 7 formulaires qui l'utilisent ont été vérifiées puis mises à jour.
- [x] Gardées fixes, comme prévu : les icônes, les badges et les pastilles, les éléments des listes horizontales (cartes « en un coup d'œil », vignettes de photos), le texte au centre des anneaux (limité par le trou), et la colonne des pourcentages de la répartition des comptes (elle aligne les lignes entre elles).

**Reste, pour plus tard (P2)** : plusieurs écrans de formulaire ont encore une méthode `build` de 160 à 215 lignes (`add_category_screen`, `add_debt_screen`, `edit_recurring_screen`, `add_goal_screen`, `add_account_screen`, `new_tranfer_screen`, `add_budget_screen`, `default_account_screen`), ainsi que `TransferDetailSheet` (187), `TransactionDetailsBody` (184), `RepeatSection` (180) et `FilterBar` (161). Ils restent sous 300 lignes. À découper au fil des modifications.

- **Fini quand** : ✅ aucun fichier de `lib/src/features` ne dépasse 300 lignes (hors fichiers générés), et `home_fits_screen_test`, `long_text_test` et `french_layout_test` passent.

### 1.6 Nettoyage — ✅ faite le 5 décembre 2026

- [x] Supprimer `test/failures/` (8 images de différences restées d'anciennes exécutions).
- [x] Ajouter `test/failures/` au `.gitignore`.
- [x] Remplacer `description: "A new Flutter project."` dans `pubspec.yaml` (fait le 4 décembre 2026).
- [x] Passer `package_info_plus` de `dev_dependencies` à `dependencies` (il servira à afficher la version, voir 5.3).
- [x] Réécrire `README.md` : présentation, architecture, installation, commandes (`gen-l10n`, `build_runner`, analyse, format, tests, captures) et publication (renvoie aux phases 2 et 9).
- [x] Ajouter dans `analysis_options.yaml` les règles `prefer_const_constructors`, `require_trailing_commas`, `use_build_context_synchronously`, `unawaited_futures`, `prefer_final_locals` et `sort_child_properties_last`.
- [x] Corriger tout ce que ces nouvelles règles signalent (214 remarques) :
  - 207 `const` manquants, ajoutés par `dart fix`, puis 39 `const` devenus inutiles retirés ;
  - 5 `Future` non attendus : `await` sur la feuille d'icônes, l'ouverture d'un rappel et l'activation d'un rappel (une erreur n'est plus perdue) ; `unawaited(...)` explicite pour les vibrations (`HapticFeedback`), qu'on ne veut pas attendre ;
  - 1 `var` devenu `final`.
  - `require_trailing_commas`, `use_build_context_synchronously` et `sort_child_properties_last` ne signalaient rien (le formateur et le travail précédent s'en chargeaient déjà).
- **Vérifié** : `flutter analyze` ne signale rien, 289 tests passent, les 60 captures sont identiques (seules les dates du jour ont changé, la référence a été refaite le 5 décembre).

**À noter** : les captures de `test_regression` affichent la date du jour (`DateTime.now()`), donc une référence faite la veille échoue sur 24 écrans. À corriger quand la CI arrivera (7.3) : figer la date dans le test.

---

## Phase 2 — Identité de l'app et configuration de publication (P0)

### 2.1 Identifiant et nom — ✅ faite le 5 décembre 2026 (Firebase : projet réservé à Matumizi le 14 décembre 2026, étapes de la console à faire par vous)

- [x] Android : changer `namespace` de `com.example.expense_tracker` vers `app.matumizi`.
- [x] Android : changer `applicationId` de la même façon.
- [x] Android : déplacer `MainActivity.kt` dans le nouveau package (avec `BalanceWidgetProvider.kt`, le widget d'écran d'accueil) : `android/app/src/main/kotlin/app/matumizi/`.
- [x] iOS : changer `PRODUCT_BUNDLE_IDENTIFIER` de Runner en `app.matumizi` (Debug, Release, Profile).
- [x] iOS : changer `PRODUCT_BUNDLE_IDENTIFIER` de RunnerTests en `app.matumizi.RunnerTests`.
- [x] iOS : changer `PRODUCT_BUNDLE_IDENTIFIER` de l'extension du widget, s'il y en a une : il n'y en a pas (le widget n'existe que sur Android).
- [x] Projet Firebase : `expense-tracker-96bbb` est réservé à Matumizi (14 décembre 2026). Fait dans le code : `firestore.rules` ne contient plus que les règles de Matumizi, et `google-services.json` ne liste plus que l'app `app.matumizi`.
- [x] Fait par vous dans la console Firebase (confirmé le 15 décembre 2026), pour retirer Moteki :
  - si les données de test de Moteki vous servent encore, les exporter d'abord ;
  - supprimer la collection Firestore `boutiques` (données de Moteki) ;
  - Paramètres du projet > Vos apps : supprimer l'app Android `cd.moteki.app` et, s'il y en a une, l'app iOS de Moteki ;
  - Authentication : supprimer les comptes de test créés pour Moteki (les comptes sont communs aux deux apps, rien ne permet de les trier automatiquement) ;
  - Paramètres du projet > Général : renommer le projet en « Matumizi » et mettre « Matumizi » comme nom public (il apparaît dans les e-mails d'Authentication, utile pour 3.2) ;
  - déployer les nouvelles règles : `firebase login --reauth`, puis `firebase deploy --only firestore:rules`. Dès ce moment, Moteki ne peut plus lire ni écrire ses données dans ce projet.
- [x] Ré-enregistrer les apps dans Firebase, pour l'instant dans `expense-tracker-96bbb` : `flutterfire configure --project=expense-tracker-96bbb --platforms=android,ios --android-package-name=app.matumizi --ios-bundle-id=app.matumizi` (5 décembre 2026). Nouvelles apps : Android `1:567896834896:android:0084b78e6d1c8d475ae255`, iOS `1:567896834896:ios:32c17f26598e7c565ae255`.
- [x] Régénérer `google-services.json`, `GoogleService-Info.plist` et `firebase_options.dart` (fait par la commande ci-dessus). Vérifié : `flutter build apk --debug` et `flutter build ios --debug --no-codesign` passent.
- [x] Supprimer dans la console Firebase les anciennes apps `com.example.expense_tracker` (Android) et `com.example.expenseTracker` (iOS) : vérifié le 31 décembre 2026, elles n'y sont plus. Le projet n'a que `matumizi (android)` (`app.matumizi`), `matumizi (ios)` (`app.matumizi`) et `matumizi (web)`.
- Moteki retiré (14 décembre 2026) : les comptes et les données ne sont plus partagés avec une autre app, étapes de la console faites le 15 décembre 2026.
- [x] Remplacer `android:label="expense_tracker"` par « Matumizi ».
- [x] Remplacer `CFBundleName` (`expense_tracker`) et `CFBundleDisplayName` (« Expense Tracker ») par « Matumizi ».
- [x] Remplacer `appTitle` (« Expense Tracker ») par « Matumizi » dans `app_fr.arb` et `app_en.arb`, puis relancer `flutter gen-l10n`. Aussi `exportSubject` (« Transactions Matumizi ») et `unlockReason` (« Déverrouiller Matumizi »).
- [x] Remplacer « Expense Tracker » dans les descriptions d'autorisations iOS : seule celle de Face ID le contenait. Celles de l'appareil photo et des photos sont à réécrire en 2.5.
- [x] Traduire le nom de l'app si besoin : inutile, « Matumizi » est le même en français et en anglais.
- [x] Le canal entre Android et Dart pour les liens du widget s'appelle maintenant `matumizi/launch` (des deux côtés).
- Plateformes (décision du 28 décembre 2026 : Android et iOS seulement) : `macos/`, `linux/`, `windows/` et `web/` (l'app Flutter pour le web, qui n'est pas la page de suppression) supprimés. Plus aucun `expense_tracker` ni `com.example` dans le projet.

### 2.2 Signature Android — ✅ faite le 5 décembre 2026 (sauf Play App Signing, à faire dans la Play Console)

- [x] Générer une clé d'upload (`keytool`) : `~/keys/matumizi-upload.jks` (hors du projet), RSA 2048, alias `upload`, valable 10 000 jours, mot de passe aléatoire de 32 caractères.
  - Empreintes (à donner à Firebase pour la connexion Google, voir 3.1) : SHA-1 `4E:2A:88:61:85:5D:1B:2F:08:CA:E3:0A:30:6B:AC:BE:1D:34:85:DD`, SHA-256 `DC:FE:0E:A1:90:45:1C:EE:D5:95:85:78:97:B0:00:4F:2C:C6:9A:46:22:30:29:F6:19:99:07:3C:0C:BA:AD:7A`.
  - [ ] **À faire par vous** : sauvegarder le `.jks` et le mot de passe (dans `android/key.properties`) dans votre gestionnaire de mots de passe.
- [x] Créer `android/key.properties`, hors git (droits `600`).
- [x] Ajouter `key.properties` et `*.jks` au `.gitignore` (déjà dans `android/.gitignore`, ajoutés aussi au `.gitignore` racine avec `*.keystore`).
- [x] Ajouter `signingConfigs.release` dans `build.gradle.kts` qui lit `key.properties`.
- [x] Retirer la signature debug de la build release. Sans `key.properties`, une build release s'arrête avec un message clair ; la build debug n'est pas touchée.
- [ ] Activer Play App Signing dans la Play Console (à la création de l'app sur Google Play ; c'est le choix par défaut pour les nouvelles apps). Ensuite, ajouter aussi l'empreinte SHA-1 de la clé de signature de Google dans Firebase (3.1).
- [x] Activer `isMinifyEnabled` et `isShrinkResources`.
- [x] Ajouter les règles ProGuard pour Firebase, local_auth et flutter_local_notifications : `android/app/proguard-rules.pro`. Aucune règle propre n'est nécessaire (Firebase et Gson, utilisé par flutter_local_notifications 19+, fournissent les leurs ; local_auth n'utilise pas la réflexion) : le fichier l'explique et ne contient que `-dontwarn` pour Play Core. L'icône de notification était déjà protégée par `res/raw/keep.xml`.
- [x] Vérifier qu'une build release signée s'installe et fonctionne : `flutter build appbundle --release` et `flutter build apk --release` passent, signées par la clé d'upload (`CN=Matumizi`). L'APK installé sur un émulateur (Pixel 6, Android 15) démarre et va jusqu'à la connexion, et Firebase Auth répond (« Incorrect email or password »). Aucune erreur dans les journaux. L'icône de notification et la mise en page du widget sont bien dans l'APK.
- À noter pour 7.4 : l'APK release pèse 73 Mo et l'AAB 72 Mo (Google Play découpe l'AAB par appareil, le téléchargement sera plus léger). À examiner (`flutter build appbundle --analyze-size`).

### 2.3 Signature iOS — préparée le 5 décembre 2026, bloquée par l'inscription à l'Apple Developer Program

État constaté : l'équipe du projet (`RL4TP42H3S`) est une « Personal Team » gratuite, et son certificat de développement a expiré le 4 février 2026. Une équipe gratuite ne permet ni l'App Store, ni TestFlight, ni « Se connecter avec Apple ». Vous n'êtes pas encore inscrit (5 décembre 2026).

- [ ] **À faire par vous** : s'inscrire à l'Apple Developer Program (99 $ par an, validation en 1 à 2 jours), puis ajouter le compte dans Xcode > Settings > Accounts.
- [ ] Configurer l'équipe de développement pour Runner : remplacer `RL4TP42H3S` par le Team ID payant (Debug, Release, Profile), dans Xcode > Runner > Signing & Capabilities.
- [x] Configurer l'équipe de développement pour l'extension du widget : sans objet, il n'y a pas d'extension iOS (le widget d'accueil n'existe que sur Android).
- [ ] Certificats et profils : garder la signature automatique (`CODE_SIGN_STYLE = Automatic`, déjà en place). Au premier archivage (`flutter build ipa`), Xcode crée le certificat de distribution et le profil App Store, et enregistre l'identifiant `app.matumizi` chez Apple.
- [ ] Capacité Sign in with Apple (si retenue) : dépend de la décision de 3.1 et du compte payant. Obligatoire sur iOS si la connexion Google y est proposée.
- [x] Capacité App Groups (widget d'accueil) : sans objet tant qu'il n'y a pas de widget iOS. À ajouter si on en crée un (phase 8).
- [x] Capacité des notifications : aucune n'est nécessaire. L'app n'envoie que des notifications locales (flutter_local_notifications), qui ne demandent ni la capacité Push Notifications ni l'entitlement `aps-environment`. La permission est demandée à l'exécution.
- [x] Retiré de `Info.plist` : `UIBackgroundModes` (`fetch` et `remote-notification`). Rien dans l'app ne s'en sert (ni notifications push, ni tâche en arrière-plan), et Apple refuse les modes d'arrière-plan déclarés sans usage (règle 2.5.4). `flutter build ios --no-codesign` passe.
- [ ] Vérifier qu'une archive signée se construit : `flutter build ipa --release`, puis l'envoyer sur TestFlight (phase 9).

### 2.4 Icônes, écran de lancement, version
- [x] Logo (5 décembre 2026, d'après votre modèle) : un reçu qui se glisse dans un porte-monnaie orange à fermoir, avec deux traits d'éclat, sur le dégradé violet de la marque. Le modèle a été épuré (formes et arrondis harmonisés, l'arc blanc retiré car il devenait une tache aux petites tailles). Dessiné en SVG par `tool/render_brand.py`, qui produit toutes les images dans `assets/brand/` (Chrome sert au rendu). Pour le modifier : changer le script, puis relancer les commandes du README.
- [x] Icône Android adaptative avec `flutter_launcher_icons` (`flutter_launcher_icons.yaml`) : fond en dégradé, symbole au premier plan, et variante monochrome (détails découpés) pour les icônes thématiques d'Android 13+.
- [x] Icônes iOS, toutes tailles, avec `flutter_launcher_icons` (sans transparence, exigé par l'App Store).
- [x] Icône de la fiche Google Play : `assets/brand/play_store_icon.png` (512 × 512, carrée, sans transparence, 145 Ko), à envoyer dans la Play Console. Vérifié le 11 décembre 2026 : icônes iOS complètes (iPhone, iPad, 1024) sans transparence ; icône adaptative Android dans la zone de sécurité (30,8 dp pour 33) ; `targetSdkVersion` 36.
- [x] Image de présentation Google Play (1024 × 500, sans transparence) : `assets/brand/play_feature_graphic_fr.png` et `play_feature_graphic_en.png`, une par langue de la fiche, générées par `tool/render_brand.py`. À envoyer dans la Play Console. Reste à faire : les captures d'écran des deux stores.
- [x] Textes d'autorisation iOS (caméra, photos, Face ID) : ils citent maintenant les reçus en plus de la photo de profil (règle 5.1.1 d'Apple) et sont traduits en français dans `ios/Runner/fr.lproj/InfoPlist.strings` (anglais dans `en.lproj`, à garder alignés avec `Info.plist`). L'iPad reste pris en charge : Apple testera l'app sur iPad, donc vérifier les écrans sur un simulateur iPad avant l'envoi.
- [x] Écran de lancement clair et sombre, d'après votre modèle, en deux temps :
  - natif (`flutter_native_splash.yaml`) : le fond lavande `#F7F4FB` seul (ou `#0E0D12` en sombre), sans logo, y compris sur Android 12+ (icône vide `splash_blank.png`) ;
  - puis l'écran de bienvenue Flutter (`lib/src/routing/welcome_splash.dart`), complet dès sa première image : le logo, « matumizi », « Suivi des dépenses et du budget », la phrase « Voyez où va votre argent, et gardez le cap sur ce qui compte pour vous. » (traduites en anglais) et trois points animés, puis il s'efface en fondu (3,2 s en tout).
  - Un seul écran de lancement visible : l'écran natif reste jusqu'à ce que le logo soit prêt (`FlutterNativeSplash.preserve`/`remove`), le fondu de sortie d'Android 12+ est retiré (`MainActivity`), et la fenêtre Android a le même fond que l'écran de lancement.
  - Couleurs et styles dans le thème (`AppPalette.splash*`, `AppTextStyles.splash*`), contraste vérifié par `contrast_test`. Test : `test/welcome_splash_test.dart`.
- [x] Dans l'app : l'écran de connexion affiche le logo (`AppLogoBadge`, `assets/brand/app_logo.png`). Captures de référence mises à jour.
- [x] Règle de version (README, « Version ») : `version: x.y.z+build` dans `pubspec.yaml`, seule source pour Android et iOS ; première version `1.0.0+1`.
  - `x.y.z` est la version visible : majeure pour un grand changement (refonte, données illisibles par les anciennes versions), mineure pour de nouvelles fonctions, correctif sinon.
  - `build` est un compteur unique pour Android et iOS, augmenté de 1 à chaque envoi à un store (tests internes et TestFlight compris), jamais réutilisé.
  - `dart run tool/bump_version.dart build|patch|minor|major` fait l'incrément, puis on pose une étiquette git `vx.y.z+build` sur le commit compilé.
  - L'affichage de la version dans l'app reste en 5.3.

### 2.5 Permissions et descriptions

- [x] `NSFaceIDUsageDescription` présent.
- [x] Réécrire `NSCameraUsageDescription` : elle parle de « photos for your profile », alors que l'appareil photo sert aussi aux reçus.
- [x] Réécrire `NSPhotoLibraryUsageDescription` pour la même raison.
- [x] Traduire les descriptions iOS en français (`fr.lproj/InfoPlist.strings`). Fait le 12 décembre 2026, voir 2.4.
- [x] `ACCESS_NOTIFICATION_POLICY` retirée le 14 décembre 2026 : rien dans le code ne lit ni ne modifie le mode Ne pas déranger (aucun canal ne le contourne). Vérifié dans le manifeste final de l'APK.
- [x] `SCHEDULE_EXACT_ALARM` retirée le 14 décembre 2026 : toutes les notifications Android sont en mode approximatif (`inexactAllowWhileIdle`, `NotificationService._scheduleMode`), elles peuvent arriver quelques minutes en retard. Plus de déclaration à faire dans la Play Console. Vérifié dans le manifeste final de l'APK.
- [x] Sauvegarde Android (14 décembre 2026) : `allowBackup="true"` avec `res/xml/data_extraction_rules.xml` (Android 12+, sauvegarde Google et transfert de téléphone à téléphone) et `res/xml/backup_rules.xml` (Android 11 et moins), à garder alignés.
  - Exclus : les trois fichiers de `flutter_secure_storage` (`FlutterSecureStorage.xml`, `FlutterSecureKeyStorage.xml`, `FlutterSecureStorageConfiguration:FlutterSecureStorage.xml`), qui contiennent le PIN et les réglages du verrouillage. Ils sont chiffrés par une clé qui ne quitte pas le téléphone : copiés ailleurs, ils seraient illisibles. Sur un nouveau téléphone, le verrouillage est simplement désactivé.
  - Tout le reste est sauvegardé (boîtes Hive, photos de reçus, préférences).
  - Vérifié sur l'émulateur (API 35) par une vraie sauvegarde puis restauration (`bmgr`) : les données reviennent, le stockage sécurisé non. Règles d'Android 11 et moins non testées sur un appareil.
  - Limite : Google ne sauvegarde pas une app au-delà de 25 Mo, et l'ignore alors entièrement (sans erreur). Beaucoup de photos de reçus peuvent dépasser ce quota : la vraie sauvegarde des photos reste la synchronisation de 4.3.

---

## Phase 3 — Authentification (P0)

### 3.1 Connexion Google et Apple — ✅ Google fait le 15 décembre 2026 ; Apple après l'inscription Apple

Décision du 15 décembre 2026 : Google maintenant ; Apple quand l'Apple Developer Program sera pris, **obligatoirement avant l'envoi sur l'App Store** (règle 4.8 d'Apple : dès que Google est proposé sur iPhone, « Se connecter avec Apple » doit l'être aussi).

**Google**

- [x] `google_sign_in` 7.2.0 ajouté.
- [x] `AuthRepository.signInWithGoogle()` : choix du compte Google, puis connexion Firebase ; fermer la fenêtre Google n'est pas une erreur. Déconnexion de Google en même temps que de Firebase, pour pouvoir choisir un autre compte ensuite.
- [x] `AuthController.signInWithGoogle()` et bouton « Continuer avec Google » branché.
- [x] Erreurs traduites : adresse qui a déjà un compte avec mot de passe, mauvais compte Google, réseau.
- [x] Suppression du compte pour un compte Google (pas de mot de passe) : confirmation par Google (`reauthenticateWithGoogle`), dans la boîte de dialogue et dans `AccountDeletion` (point de 3.3).
- [x] `AuthException`, `AuthErrorCode` et `AccountStatus` déplacés dans `authentication/data/auth_exception.dart` (le dépôt dépassait 300 lignes) ; réexportés par `auth_repository.dart`.
- [x] Tests : écran de connexion (bouton Google, fenêtre fermée, adresse déjà utilisée) et suppression (compte Google, fenêtre fermée). Capture de référence de l'écran de connexion mise à jour.
- [x] Fournisseur Google activé dans Firebase (fait par vous).
- [x] Empreintes SHA-1 et SHA-256 ajoutées dans Firebase (fait par vous).
- [ ] Empreintes de Play App Signing quand la Play Console existera, puis retélécharger `google-services.json`.
- [x] `google-services.json` et `GoogleService-Info.plist` retéléchargés (identifiants OAuth) ; `GIDClientID` et le schéma d'URL inversé ajoutés dans `ios/Runner/Info.plist`.
- [x] Essai réel réussi sur le simulateur iOS et l'émulateur Android (15 décembre 2026).
- [x] Page web de suppression : connexion Google pour les comptes Google (ils n'ont pas de mot de passe), faite le 25 décembre 2026 (branche `delete-page-google`). Bouton « Continuer avec Google » (fenêtre de Google, `signInWithPopup`) sous la case de confirmation, puis le même effacement que pour un compte avec mot de passe. Un compte Google qui n'avait pas de compte Matumizi : le compte vide que Firebase vient de créer est aussitôt supprimé, et la page le dit. Fenêtre fermée : rien ; fenêtre bloquée par le navigateur : message. CSP : `https://apis.google.com` (scripts) et `https://expense-tracker-96bbb.firebaseapp.com` (cadre de connexion). Textes dans `texts.js`. Vérifié en local dans Chrome : aucune erreur ni violation de la CSP, la fenêtre mène à la connexion Google. **À essayer par vous** avant le déploiement (voir le compte rendu).

**Apple** (après l'inscription à l'Apple Developer Program)

- [ ] Ajouter `sign_in_with_apple`, `signInWithApple()` et `reauthenticateWithApple()`, et passer `onApple` au bouton (caché tant qu'il est nul).
- [ ] Capacité « Sign in with Apple » dans Xcode, service ID et clé dans Firebase.

### 3.2 Vérification de l'e-mail — ✅ faite le 15 décembre 2026

- [x] Après l'inscription, `AuthRepository.signUp` envoie le lien de confirmation (`sendEmailVerification`) dans la langue de l'app. Si l'envoi échoue, l'inscription n'échoue pas : l'écran suivant permet de renvoyer le lien.
- [x] Écran « Vérifiez votre e-mail » (`authentication/presentation/verify_email_screen.dart`, contrôleur `verify_email_controller.dart`) : l'adresse utilisée, un rappel de regarder dans les spams, et une vérification automatique quand l'utilisateur revient dans l'app après avoir ouvert le lien.
- [x] Bouton « Renvoyer l'e-mail », bloqué 60 s avec un compte à rebours (dès l'ouverture, puisque le premier e-mail vient de partir).
- [x] Bouton « J'ai vérifié », qui recharge l'utilisateur (`reloadUser`) ; sinon le message « Votre adresse n'est pas encore vérifiée ».
- [x] Bouton « Utiliser une autre adresse », qui déconnecte et ramène à la connexion.
- [x] L'écran demande à Firebase toutes les 4 s si le lien a été ouvert (seulement quand l'app est à l'écran) : dès que l'utilisateur clique « Confirmer » dans l'e-mail, l'app passe seule à l'écran suivant, même si l'e-mail est lu sur un ordinateur (15 décembre 2026).
- [x] Option A choisie (15 décembre 2026) : page de confirmation aux couleurs de Matumizi, `hosting/auth/action/` (Firebase Hosting, gratuit), qui remplace la page blanche de Firebase pour les trois liens des e-mails : confirmer l'adresse, choisir un nouveau mot de passe (formulaire), annuler un changement d'adresse. Français et anglais (selon la langue de l'e-mail), clair et sombre, en-têtes de sécurité dans `firebase.json` (le code du lien n'est jamais transmis à un autre site). Vérifiée en local : vrai appel à Firebase avec un code invalide (message « lien plus valable »), et chaque écran avec un Firebase simulé.
- [x] Page déployée par vous (15 décembre 2026) : `https://expense-tracker-96bbb.web.app/auth/action`.
- [x] Nom de l'expéditeur « Matumizi » sur les trois modèles (vérification, mot de passe, changement d'adresse), réglé par l'API d'Identity Toolkit avec votre accord (15 décembre 2026).
- [ ] **Bloqué par Firebase** : l'URL d'action ne peut pas être changée sur ce projet. La console affiche une erreur générique, et l'API répond `400 EMAIL_TEMPLATE_UPDATE_NOT_ALLOWED` (refus côté serveur, non documenté, signalé par d'autres projets). Les liens mènent donc encore à la page de Firebase ; l'app avance quand même seule après le clic. Pour lever le blocage : ticket au support Firebase (projet `expense-tracker-96bbb`, champ `notification.sendEmail.callbackUri`), ou l'option B, qui n'utilise plus les modèles de Firebase. Une fois débloqué, régler par l'API : `PATCH …/admin/v2/projects/expense-tracker-96bbb/config?updateMask=notification.sendEmail.callbackUri`.
- [x] Nom public du projet « Matumizi », changé par vous dans la console (15 décembre 2026) : signature de l'e-mail et `%APP_NAME%` dans l'objet.
- [ ] Option B, plus tard (après l'achat de `matumizi.app`) : e-mail entièrement à nos couleurs, envoyé par une Cloud Function (forfait Blaze) et un service d'envoi comme Resend.
- [x] Redirection go_router (`appRedirect`, route `/verify-email`) : un compte e-mail non vérifié ne voit que cet écran. `AppUser.emailVerified` est toujours vrai pour les comptes Google et Apple.
- [x] Clés l10n en français et en anglais (`verifyEmail*`).
- [x] Tests : redirection dans `app_redirect_test`, écran dans `verify_email_screen_test` (renvoi et délai, « pas encore vérifié », entrée dans l'app une fois vérifié, retour dans l'app, déconnexion, français), langue de l'e-mail dans `auth_screen_test`. Captures de référence `verify_email` (clair et sombre) ajoutées au harnais.
- [ ] **À tester par vous** sur un téléphone, avec une vraie adresse : inscription, e-mail reçu (en français si l'app est en français), lien ouvert, retour dans l'app. Les comptes de test créés avant ce changement ne sont pas vérifiés : ils verront aussi cet écran à la prochaine connexion.
- Possible plus tard (4.1) : exiger aussi `request.auth.token.email_verified` dans les règles Firestore. Pas fait ici : la session ouvre et synchronise les données dès la connexion, avant la vérification.

### 3.3 Suppression du compte (obligatoire pour les deux stores)

- [x] Écran et service de suppression (`authentication/application/account_deletion.dart`).
- [x] Ré-authentification par mot de passe avant la suppression (`requires-recent-login`).
- [x] Arrêt de la synchronisation avant l'effacement.
- [x] Effacement des données Firestore, y compris les marqueurs de suppression (`deleteCloudData`).
- [x] Effacement des boîtes Hive de l'utilisateur sur le téléphone.
- [x] Effacement des photos de reçus et de la photo de profil.
- [x] Données conservées si on est hors ligne ou si Firebase refuse (`account_deletion_test.dart`).
- [x] Ré-authentification par Google (15 décembre 2026). Apple : avec 3.1.
- [x] Effacement des photos de reçus dans Firebase Storage (fait avec 4.3, le 23 décembre 2026 : dans l'app et sur la page web).
- [x] Page web de suppression de compte (exigence de Google Play), 15 décembre 2026 : `hosting/delete-account/`, future adresse `https://expense-tracker-96bbb.web.app/delete-account/`.
  - Elle explique comment supprimer le compte dans l'app, ce qui est supprimé et que rien n'est conservé, et permet de le supprimer sans l'app : connexion par e-mail et mot de passe, case à cocher, puis effacement de toutes les collections `users/<uid>/…` et du compte Firebase, dans le même ordre que l'app. Si l'effacement échoue, le compte reste et on peut réessayer. « Mot de passe oublié ? » envoie le lien habituel.
  - Français et anglais, clair et sombre ; la session n'est pas gardée dans le navigateur.
  - La liste des collections (`collections.js`) doit rester celle de `UserSync.allCollections` : vérifié par `test/delete_account_page_test.dart`.
  - Vérifiée en local : vrai appel à Firebase avec une adresse inconnue (« incorrect »), parcours complet et échec avec un Firebase simulé (12 collections lues, 622 documents effacés en deux lots, puis le compte ; rien n'est supprimé du compte si l'effacement échoue).
- [x] Déployée le 15 décembre 2026 et vérifiée en ligne (avec et sans `/` final) : en-têtes de sécurité actifs, vrai appel à Firebase avec une adresse inconnue (« incorrect »). La page de confirmation des e-mails a été redéployée en même temps.
- [x] Compte supprimé sur la page alors que l'app est connectée (15 décembre 2026) : `AccountWatcher` (`authentication/application/account_watcher.dart`) demande à Firebase si le compte existe encore, au démarrage, au retour dans l'app et chaque minute à l'écran. Supprimé : arrêt de la synchronisation (rien n'est renvoyé dans Firestore), déconnexion, effacement des données du téléphone (la même fonction que la suppression dans l'app), et message « Ce compte a été supprimé ». Désactivé ou session révoquée : déconnexion seulement. Hors ligne : rien. Tests : `account_watcher_test.dart`.
- [x] Essai réel fait par vous (15 décembre 2026) : compte supprimé sur la page pendant que l'app était ouverte sur le simulateur ; l'app s'est déconnectée.
- [ ] Mettre l'adresse dans la Play Console (Contenu de l'application > Sécurité des données > Suppression des données) : attend l'inscription à la Play Console (25 $) et la création de la fiche (phase 9).
- [ ] À reprendre plus tard sur cette page : connexion Apple (3.1 ; Google fait le 25 décembre 2026)  ; App Check pour le web fait le 26 décembre 2026 (4.2) ; e-mail de support quand `support@matumizi.app` existera.

---

## Phase 4 — Données, sécurité et synchronisation (P0)

### 4.1 Règles Firestore — ✅ faite et déployée le 16 décembre 2026

- [x] Chaque utilisateur ne lit et n'écrit que `users/<uid>/…`.
- [x] Règles de Moteki retirées de `firestore.rules` (14 décembre 2026) : le projet ne sert plus qu'à Matumizi. Déploiement : voir 2.1.
- [x] Liste blanche des collections (celles de `UserSync.allCollections`) ; `test/firestore_rules_test.dart` vérifie que les deux listes restent identiques.
- [x] Forme des documents vérifiée : seulement `data`, `deleted` et `updatedAt` ; `updatedAt` = heure du serveur ; `deleted` booléen ; une suppression douce ne contient pas de données ; 30 champs au plus par modèle (le plus gros en a 15) ; identifiant de 128 caractères au plus.
- [x] `data.id == docId` exigé pour les modèles ; réglages limités à `settings/profile` et à ses deux champs (`defaultCurrency`, `didAddFirstAccount`).
- [x] Tests des règles dans `firestore-tests/` (`cd firestore-tests && npm install && npm test`, émulateur Firestore, 12 tests).
- [ ] Vérification champ par champ des types de chaque modèle : pas maintenant (règles fragiles à chaque évolution des modèles, et chaque utilisateur n'écrit que ses propres données).
- [x] Règles déployées (16 décembre 2026).

### 4.2 Firebase App Check — code en place le 16 décembre 2026, console et imposition à faire

- [x] `firebase_app_check` 0.4.9 ajouté. `firebase_core`, `firebase_auth` et `cloud_firestore` mis au même niveau (SDK iOS 12.19.3 pour tous : sinon Xcode refuse de résoudre les paquets).
- [x] `lib/src/app_check.dart` : `activateAppCheck()` appelé juste après `Firebase.initializeApp`. Play Integrity (Android) et App Attest avec repli DeviceCheck (iOS) en release ; fournisseur debug en debug. Un échec est journalisé, pas bloquant. Tests : `test/app_check_test.dart`.
- [x] Jeton debug fixe dans `dart_defines.local.json` (ignoré par git), lancé avec `--dart-define-from-file=dart_defines.local.json` (README).
- [x] Vérifié sur le simulateur iOS : l'app démarre ; tant que le jeton n'est pas enregistré, Firebase répond 403 et Auth utilise un jeton de remplacement (sans effet tant que rien n'est imposé).
- [ ] **Console Firebase > App Check** : enregistrer l'app Android avec Play Integrity, puis ajouter le jeton debug (Gérer les jetons de débogage) sur l'app Android et l'app iOS.
- [ ] iOS : enregistrer App Attest (il faut le Team ID, donc l'Apple Developer Program) et ajouter la capacité App Attest (`com.apple.developer.devicecheck.appattest-environment` = `production`) dans Xcode.
- [ ] Android : lier le projet à la Play Console (Play Integrity) quand elle existera.
- [x] Page web (`hosting/`) : App Check avec reCAPTCHA Enterprise, fait le 26 décembre 2026 (branche `web-app-check`). Fiche web Firebase « matumizi (web) » créée pour la seule page de suppression (ce n'est pas une version web de l'app), API reCAPTCHA Enterprise activée, clé invisible à score limitée à `expense-tracker-96bbb.web.app` et `expense-tracker-96bbb.firebaseapp.com`, enregistrée dans App Check (score minimum 0,5, jeton d'une heure). La page envoie son jeton avec chaque requête ; en local (`localhost`), pas de jeton, sans gêne tant qu'App Check n'est pas imposé. CSP élargie aux adresses de reCAPTCHA et d'App Check ; badge reCAPTCHA remplacé par la mention exigée par Google (FR et EN) ; politique de confidentialité mise à jour. Gratuit jusqu'à 10 000 vérifications par mois.
- [ ] Surveiller les métriques (App Check > API) quelques jours après la sortie : imposer sur Firestore et Authentication seulement quand presque toutes les requêtes sont vérifiées (les anciennes versions de l'app n'ont pas App Check).
- [ ] Imposer sur Storage, une fois 4.3 faite et les métriques propres.

### 4.3 Synchronisation des photos de reçus — ✅ code fait le 23 décembre 2026 (branche `receipt-photos-storage`), console Firebase à faire par vous

- [x] Ajouter `firebase_storage` (13.6.1, même SDK iOS 12.19.3 que les autres modules Firebase).
- [x] Interface `AttachmentRemoteRepository` et `FirebaseStorageAttachmentRepository` dans `features/transaction/data/` (envoi, téléchargement, suppression, tout effacer), sous `users/<uid>/attachments/<nom du fichier>`. Faux Storage en mémoire pour les tests : `test/helpers/fake_attachment_remote.dart`.
- [x] `AttachmentSync` (`features/sync/application/`), démarré et arrêté avec la session par `UserSync` : envoie les photos ajoutées sur ce téléphone, supprime en ligne et sur le téléphone celles qu'on retire (ici ou ailleurs), télécharge à l'affichage celles d'un autre téléphone (widget `AttachmentImage`). Storage n'a pas de file d'attente hors ligne comme Firestore : ce qui reste à faire est gardé dans une boîte Hive (`attachmentSync`) et réessayé toutes les minutes et à chaque démarrage.
- [x] Compresser l'image avant l'envoi : `image_picker` avec largeur et hauteur maximales de 1600 px, JPEG 80 (`pickReceiptPhoto`).
- [x] Les chemins des photos voyagent avec la transaction (codec). À l'arrivée, seuls les chemins de la forme `attachments/<id>.<ext>` sont gardés : un chemin fabriqué (`../…`) ne peut toucher aucun autre fichier. Les chemins absolus des anciennes versions restent sur leur téléphone. Une transaction enregistrée par une ancienne version (sans `images`) garde ses photos locales.
- [x] Règles Storage (`storage.rules`) : propriétaire uniquement, images uniquement, moins de 5 Mo, pas de sous-dossier. Vérifiées dans l'émulateur par `tool/check_storage_rules.sh` (13 cas). La première version des règles bloquait tous les envois (joker récursif) : corrigé grâce à ce script.
- [x] Supprimer le fichier distant quand on supprime la photo ou la transaction.
- [x] Supprimer tous les fichiers distants quand on supprime le compte : dans l'app (après Firestore, qui échoue tout de suite hors ligne ; si Storage échoue, la suppression est annulée et les photos seront renvoyées) et sur la page web de suppression (CSP mise à jour).
- [x] Tests : `test/attachment_sync_test.dart` (13), `sync_test.dart` (3 nouveaux, remplacent « attachments stay on their phone »), `transaction_details_test.dart` (2 : photo téléchargée puis affichée, photo indisponible).
- [x] Politique de confidentialité (FR et EN : section « Les photos de reçus », Cloud Storage dans le tableau des services), `docs/fiches_stores.md` (Photos cochées sur Play et App Store), README.
- [x] **À faire par vous** : passer le projet Firebase sur le forfait **Blaze** et créer une alerte de budget ; puis Storage > Commencer, emplacement **us-central1** (pour le volume gratuit), mode production. Fait par vous (confirmé le 2 janvier 2027).
- [x] Ensuite (avec votre accord) : `firebase deploy --only storage` pour les règles, et `firebase deploy --only hosting` pour la politique de confidentialité et la page de suppression. Règles Storage déployées le 2 janvier 2027, après les 13 cas de `tool/check_storage_rules.sh` dans l'émulateur ; le vrai stockage (`expense-tracker-96bbb.firebasestorage.app`) refuse bien l'accès sans connexion (403). Site déployé le 31 décembre 2026.
- [ ] Essai réel sur deux appareils (simulateur et téléphone) : photo prise sur l'un, visible sur l'autre ; retirée sur l'un, effacée sur l'autre et dans la console Storage.

### 4.4 Données locales — ✅ code fait le 18 décembre 2026, essai sur téléphone à faire

- [x] Clé AES-256 générée au premier lancement et gardée dans `flutter_secure_storage` (Keychain, Keystore), sous `hive_encryption_key` (`utils/local_storage/hive_encryption.dart`).
- [x] Les 13 boîtes de chaque utilisateur sont ouvertes avec `HiveAesCipher`. Les préférences de l'appareil (thème, langue, photo de profil) et le cache des taux de change restent en clair : rien de personnel, et la migration y note son avancement.
- [x] Migration des boîtes existantes, une par une, au premier lancement : copie dans une boîte chiffrée temporaire (`<boîte>_encrypting`), qui remplace ensuite l'originale. Une coupure à n'importe quel moment ne perd rien : le lancement suivant reprend (copie incomplète refaite, copie complète mise en place). L'ordre et les clés sont gardés.
- [x] Boîte illisible à l'ouverture : journalisée, supprimée, recréée vide ; la synchronisation la remplit de nouveau depuis Firestore (elle écoute les collections entières, sans curseur local). Clé absente alors que des boîtes étaient chiffrées (sauvegarde Android restaurée sur un autre téléphone, voir 2.5) : ces boîtes sont supprimées, les données reviennent du cloud.
- [x] Suppression du compte : l'état de chiffrement de ses boîtes est oublié.
- [x] Tests : `test/hive_encryption_test.dart` (7 tests : nouvelle installation, migration, deux reprises après coupure, clé perdue, boîte illisible, suppression du compte), vérifiés en cassant volontairement la copie et la reprise.
- [x] `hive_data_store.dart` repassé sous 300 lignes : les anciennes migrations sont dans `hive_migrations.dart`.
- [ ] Essai sur un téléphone avec des données existantes (migration réelle, Keychain et Keystore).
- Limite : les modifications faites hors ligne et pas encore envoyées sont perdues si une boîte devient illisible. Une version de l'app antérieure à ce changement ne sait plus lire les données chiffrées.

### 4.5 Taux de change — ✅ faite le 19 décembre 2026

- [x] Cache local des taux (boîte `exchangeRateBoxName`).
- [x] Délais d'expiration de Dio (5 s pour la connexion et pour la réception).
- [x] Taux périmés affichés tout de suite, mis à jour en arrière-plan (17 décembre 2026) : hors ligne, l'écran n'attend plus le délai réseau.
- [x] Nouvel essai automatique en cas d'échec réseau (19 décembre 2026) : après 5 s, 30 s puis 2 min, une seule série d'essais à la fois, et les écrans qui attendent sont mis à jour dès que les taux arrivent. Sans aucun taux en cache, l'erreur est rendue tout de suite (comme avant) et les essais continuent en arrière-plan. Tests : `exchange_rate_service_test.dart`.
- [x] Date des taux affichée sous le montant converti quand ils sont périmés (hors ligne) : « Taux du 12 déc. 2026 (hors ligne) », dans les transactions et les virements (`staleRatesDateProvider`, `StaleRatesNote`). La date de publication (`time_last_update_unix`) est maintenant gardée dans le cache (champ Hive 3) ; pour un cache d'une ancienne version, la veille de la prochaine mise à jour. Test : `amount_section_test.dart`.
- [x] Source mentionnée dans « À propos » : « Taux de change : Rates By Exchange Rate API », avec un lien (19 décembre 2026).

---

## Phase 5 — Mentions légales et conformité (P0)

### 5.1 Documents

Site public fait le 19 décembre 2026 dans `website/` (Jekyll, à partir du modèle « Automatic App Landing Page », licence MIT) : page d'accueil en français (`/`) et en anglais (`/en/`), politique de confidentialité (`/confidentialite/`, `/en/privacy/`) et conditions d'utilisation (`/conditions/`, `/en/terms/`). Servi par Firebase Hosting avec les pages de `hosting/` : `firebase.json` construit le site avant chaque déploiement (`website/build.sh`). Tout est servi depuis le site (polices, icônes FontAwesome 5, aucun script), ce que demandent les en-têtes de sécurité. Les textes sont dans `website/_data/fr.yml` et `en.yml`.

- [x] Rédiger la politique de confidentialité (19 décembre 2026) : d'après ce que fait l'app (compte, données synchronisées dans Firestore aux États-Unis, région `nam5` ; reçus, photo de profil et PIN restent sur le téléphone ; App Check, taux de change, suppression dans l'app et sur le web). À faire relire.
- [x] La traduire en anglais.
- [x] Rédiger les conditions d'utilisation, en français et en anglais. À faire relire.
- [x] Éditeur « Rafiki Software (Providence Musaghi) », basé en République démocratique du Congo (droit applicable aux CGU), et e-mail de contact `softrafiki@gmail.com` (votre choix du 19 décembre 2026), aussi en bas de la page d'accueil. À remplacer par `support@matumizi.app` quand le domaine sera acheté.
- [x] Remplacer la capture de l'accueil (`website/assets/screenshot/home.png`, faite par les tests) par une vraie capture du téléphone, prise avec les captures Maestro du mode démo (phase 9). Fait le 30 décembre 2026 : `home-<fr|en>-<light|dark>.png` (iPhone 6,9 pouces, réduites à 698 px de large, deux fois le cadre), dans la langue de la page et en clair ou en sombre comme le système du visiteur (`<picture>` dans `_includes/screencontent.html`), dans un iPhone 15 Pro Max dessiné en CSS (bord fin, Dynamic Island, boutons ; `.phoneFrame` dans `_sass/layout.scss`), à la place de l'ancien iPhone à encoche (`black.png`, supprimé). Vérifié dans Chrome dans les quatre cas. À refaire avec les captures finales avant l'envoi.
- [x] Déployé le 19 décembre 2026 sur https://expense-tracker-96bbb.web.app : toutes les pages répondent, avec les en-têtes de sécurité.
- [ ] Passer `canonical_url` à `https://matumizi.app` quand le domaine sera acheté et relié.
- [ ] Ajouter les liens App Store et Google Play (`appstore_link`, `playstore_link`) après la publication.

### 5.2 Dans l'app — ✅ faite le 19 décembre 2026

- [x] Ajouter `url_launcher` (19 décembre 2026), derrière `LinkLauncher` (`features/about/data/`) pour les tests ; `<queries>` Android pour https, mailto et Chrome Custom Tabs.
- [x] Rubrique « À propos » dans le profil (Profil > App > À propos, `features/about/`).
- [x] Lien vers la politique de confidentialité (version française ou anglaise selon la langue de l'app ; adresses dans `AppLinks`).
- [x] Lien vers les CGU.
- [x] Licences (`showLicensePage`).
- [x] Mention « En continuant, vous acceptez… » avec les liens, sur l'écran de connexion (`LegalNotice`, sous le bouton Google). Le widget `LinkedText` garde les liens à leur place dans chaque traduction.
- [x] Clés l10n en français et en anglais. Tests : `about_test.dart` (11), capture « about » ajoutée aux goldens.

### 5.3 À propos

- [x] Version et build (`package_info_plus`), ex. « Version 1.0.0 (1) », aussi dans l'objet de l'e-mail au support.
- [x] E-mail de contact et de support (« Contacter le support » ouvre l'app d'e-mail ; sans app d'e-mail, un message donne l'adresse).
- [x] (P2) « Noter l'app » (`in_app_review`), fait le 23 décembre 2026, comme prévu ci-dessous (`features/review/`, 16 tests dans `review_test.dart` et `transaction_edit_test.dart`). Les moments positifs sont une **nouvelle** transaction enregistrée (pas une modification, pas un échec) et un objectif qui **vient d'être** atteint. L'historique (première ouverture, dernière demande et sa version) est gardé dans les préférences du téléphone. La fenêtre s'ouvre 1 s après, une fois l'écran fermé. Coupé en mode démo et dans les tests (`reviewServiceProvider` vaut `null` sauf dans l'app réelle). Reste : renseigner `AppLinks.appStoreId` (phase 9) et l'essai réel. Détail du plan :
  - Fonctionnalité `features/review/` : `ReviewPolicy` (domain, une fonction pure testée), `ReviewRepository` qui enveloppe `InAppReview` et petit stockage Hive (data), `ReviewService.onPositiveMoment()` (application), ligne « Noter l'app » dans À propos (presentation).
  - `requestReview()` seulement automatiquement, après un moment positif (transaction enregistrée, objectif atteint) : au moins 7 jours depuis la première ouverture, au moins 10 transactions, au plus une fois par version et 120 jours entre deux demandes ; jamais au premier lancement, après une erreur ou pendant l'inscription.
  - Le bouton d'À propos utilise `openStoreListing(appStoreId: …)`, caché tant que l'identifiant App Store n'existe pas (création de la fiche, phase 9).
  - Interdit par les stores : demander d'abord « Vous aimez l'app ? » pour n'envoyer que les contents, ou offrir quelque chose contre une note.
  - Coupé en mode démo (captures Maestro, phase 9).
  - Essai réel : Android seulement installé depuis Google Play (piste interne) ; iOS ne permet pas d'envoyer une note en développement et n'affiche rien sur TestFlight.

### 5.4 Fiches des stores — réponses préparées le 19 décembre 2026 (`docs/fiches_stores.md`), à saisir dans les consoles

- [x] Google Play : réponses « Sécurité des données » préparées.
- [x] Google Play : déclaration des alarmes exactes : sans objet, la permission est retirée (2.5).
- [x] Google Play : réponses de la classification du contenu préparées (Tout public).
- [x] Google Play : public cible choisi (18 ans et plus).
- [x] App Store : étiquettes de confidentialité (« App Privacy ») préparées.
- [x] App Store : `ITSAppUsesNonExemptEncryption = NO` ajouté dans `Info.plist`.
- [ ] **À faire par vous** : saisir ces réponses dans la Play Console et dans App Store Connect quand les fiches existeront (phase 9), en vérifiant d'abord la page de Firebase sur ses propres déclarations.
- [x] Mettre `docs/fiches_stores.md` à jour après Crashlytics (phase 6) et les photos dans Storage (4.3) : fait les 22 et 23 décembre 2026.

---

## Phase 6 — Suivi en production (P1) — Crashlytics fait le 22 décembre 2026, essai réel à faire

- [x] Ajouter `firebase_crashlytics` (5.4.1).
- [x] Brancher `FlutterError.onError` et `PlatformDispatcher.instance.onError` : `installCrashHandlers` (`exceptions/crash_handlers.dart`), appelé dans `app_bootstrap_firebase.dart` juste après l'initialisation de Firebase.
- [x] Désactiver la collecte en debug (`FirebaseCrashReporter.enable()`).
- [x] Envoyer les symboles iOS : étape de build « Upload Crashlytics Symbols » dans Runner (Release seulement ; trouve le script de Firebase installé par Swift Package Manager). `uploadDebugSymbols` de `firebase.json` ne sert qu'à `flutterfire configure`, pas utilisé ici.
- [x] Envoyer le fichier de mapping Android : plugin Gradle Crashlytics 3.0.8 (et plugin Google Services passé de 4.3.15 à 4.6.0, exigé par Crashlytics).
- [x] `ErrorLogger` envoie les erreurs graves à Crashlytics (`recordError`, non fatales), les erreurs attendues seulement comme trace (`log`), jamais les erreurs déjà montrées à l'utilisateur (`AppException`). Les erreurs non rattrapées sont fatales (`logFatal`). Interface `CrashReporter`, fausse version dans `test/crash_reporting_test.dart`.
- [x] Sans données personnelles : les e-mails sont effacés des textes d'erreur (`redact`), les détails des erreurs Flutter (arbre des widgets) ne sont pas envoyés.
- [x] Identifiant utilisateur Crashlytics = l'uid Firebase, jamais l'e-mail ; effacé à la déconnexion.
- [x] Écran ouvert dans chaque rapport (clé `screen`) et écrans précédents dans les logs, fait le 22 décembre 2026 : `ScreenTracker` (`routing/screen_tracker.dart`) suit go_router, y compris les écrans ouverts avec `push`, et n'envoie que le modèle de l'adresse (`/home/transaction/:id`), jamais les identifiants. Remplace les traces de navigation d'Analytics.
- [x] Politique de confidentialité (FR et EN, mise à jour le 22 décembre 2026) et `docs/fiches_stores.md` mises à jour : rapports de plantage, 90 jours de conservation.
- [x] Politique mise à jour publiée sur le site (déployé le 22 décembre 2026).
- [x] Vérifié le 22 décembre 2026 (le rapport est arrivé dans la console) : vérifier qu'un plantage de test arrive dans la console (voir README, « Crash reports ») : `flutter run --dart-define=CRASH_TEST=true …` (la collecte est alors active même en debug, donc le simulateur iOS marche), appui long sur la version dans À propos, arrêter et relancer l'app, puis Firebase > Crashlytics. Le premier envoi active aussi le tableau de bord Crashlytics.
- [x] Avec `--obfuscate` (7.4) : les symboles Dart de chaque build publiée sont envoyés par `tool/build_release.sh` (23 décembre 2026).
- [x] (P2) Firebase Analytics, fait le 24 décembre 2026 (`features/analytics`) : inscription (e-mail ou Google), premier compte, transaction (type, photo, récurrente) et première transaction, budget (période) et premier budget, virement, objectif, dette, rappel, export (CSV ou sauvegarde), restauration, verrou activé, ouverture depuis le widget, écrans (via `ScreenTracker`) et propriétés utilisateur (langue, thème, devise par défaut, verrou). Aucun montant ni donnée personnelle, pas d'identifiant publicitaire, rien d'envoyé en debug ni en mode démo (`--dart-define=ANALYTICS_DEBUG=true` pour DebugView). Politique de confidentialité et fiches des stores mises à jour.
- [x] (P2) Interrupteur pour désactiver Analytics dans les réglages, fait le 24 décembre 2026 : Paramètres > Confidentialité > « Partager des statistiques anonymes », activé par défaut, choix gardé sur le téléphone.
- [x] (P2) Firebase Performance pour le démarrage et la synchronisation, fait le 24 décembre 2026 : trace `startup` (jusqu'à la première image, avec la durée de chaque étape de `timeStartupStep` en métrique `<étape>_ms`), trace `initial_sync` (jusqu'à la réponse du cloud, attributs `local_data` et `existing_user`), temps de réponse de l'API des taux (`PerformanceInterceptor` sur Dio : Firebase ne voit pas seul les requêtes de Dart). Même interrupteur que les statistiques, rien en debug ni en mode démo. Politique de confidentialité et fiches des stores mises à jour.

---

## Phase 7 — Qualité et automatisation (P1)

### 7.1 Tests

- [x] 410 tests unitaires et de widgets passent (65 fichiers dans `test/`, au 22 décembre 2026).
- [x] Tests de la connexion sociale (`auth_screen_test.dart` : connexion Google, fenêtre Google fermée sans erreur, e-mail qui a déjà un mot de passe ; `account_deletion_test.dart` : nouvelle authentification Google). Apple quand il existera (3.1).
- [x] Tests de la vérification de l'e-mail (`verify_email_screen_test.dart`, 8 tests).
- [x] Tests des photos de reçus distantes (faits avec 4.3, le 23 décembre 2026).
- [x] Tests du chiffrement de Hive (`hive_encryption_test.dart`, 7 tests : nouvelle installation, migration, copie à moitié faite, clé perdue, boîte illisible, suppression du compte).

**Captures de référence officielles** (aujourd'hui seulement en brouillon, dans le scratchpad)

- [x] Helper commun `test/helpers/app_fonts.dart` (`loadAppFonts()`) pour Poppins, Iconsax et MaterialIcons, qui trouve les paquets où pub les a mis (Mac ou machine de GitHub). Utilisé aussi par `test_regression/`.
- [x] Données communes : celles du mode démo (`DemoSeed`), dans la langue de l'app, à une date fixe.
- [x] Captures des écrans principaux en clair et en sombre, dans `test/goldens/` — faites le 24 décembre 2026 (branche `official-goldens`). 12 écrans (accueil, aperçu, transactions, nouvelle transaction, budgets, comptes, virements, paramètres, profil, connexion, bienvenue, premier compte), taille iPhone 15. Lancées par `flutter test`, donc par la CI à chaque push et PR.
  - Comparées **sous Linux seulement** (la CI) : le texte n'est pas dessiné exactement pareil sur un Mac ; elles y sont sautées. Les captures de référence viennent de la CI : workflow **CI** lancé à la main sur une branche avec la case **Update goldens** cochée (jamais sur main), qui les commite sur la branche ; ensuite, relancer la CI case décochée. (Un workflow séparé ne marchait pas : GitHub ne propose « Run workflow » que pour les workflows déjà présents sur main.) En cas d'écart, la CI joint les images attendue, obtenue et la différence (artefact `golden-failures`).
  - Date fixe (lundi 15 juin 2026) : l'app lit l'heure par `clock.now()` (paquet `clock`) au lieu de `DateTime.now()` (52 appels remplacés), et le test la fige avec `withClock`. La CI refuse un `DateTime.now()` dans `lib/`.
  - Défaut corrigé au passage : les libellés des boutons principaux (`ElevatedButton`) et du bouton de devise à côté des montants n'avaient pas de police, et s'affichaient sur téléphone dans celle du système (San Francisco, Roboto) au lieu de Poppins. C'étaient les « barres blanches » des captures.
- [x] Les mêmes captures en français et en anglais (48 captures en tout).
- [x] Une implémentation factice pour chaque dépôt qui touche l'extérieur, vérifié le 31 décembre 2026 :
  - dans `lib/` (mode démo et tests) : connexion (`FakeAuthRepository`), taux de change (`FakeExchangeRateRemoteRepository`), stockage sécurisé (`InMemorySecureStore`), notifications (`SilentNotificationService`) ;
  - dans `test/helpers/` : synchronisation Firestore (`FakeServer`), photos distantes (`FakeAttachmentRemote`), statistiques et performances (`FakeAnalyticsClient`, `FakePerformanceClient`), avis (`FakeInAppReview`) ; dans leurs tests : rapports de plantage (`FakeCrashReporter`), réseau des taux (`FakeRemote`).
  - Les dépôts Hive restent réels, dans un dossier à part (temporaire pour les tests, `documents/demo` pour le mode démo), comme décidé le 23 décembre 2026 : ils ne touchent rien hors de l'appareil, et les tester sur un vrai Hive trouve plus de défauts qu'un faux en mémoire.
- [x] Créer `lib/src/app_bootstrap_fakes.dart` (extension `createFakesProviderContainer()`), reporté depuis 1.1 : fait le 22 décembre 2026.
- [x] Mode démo (`--dart-define=DEMO=true`), fait le 22 décembre 2026 et vérifié sur un simulateur iPhone 17 Pro Max :
  - choisi dans `main.dart` par une constante : dans une build normale, le code du mode démo n'est pas inclus ;
  - aucun accès à Firebase : `FakeAuthRepository` (compte « Amani » déjà connecté, e-mail vérifié), pas de synchronisation ;
  - son propre dossier Hive (`documents/demo`), vidé à chaque lancement : les vraies données ne sont jamais touchées, et chaque lancement montre les mêmes données ;
  - données réalistes (`features/demo/data/`) : 4 comptes (banque, épargne et espèces en dollars, mobile money en francs congolais ; depuis le 31 décembre 2026, l'accueil ne montre que des dollars, les transactions en francs sont plus anciennes que les 5 dernières, et le multi-devises se voit dans Comptes, le virement et une dette), environ 25 transactions sur deux mois, un virement, un budget, un objectif, deux dettes, deux rappels, un loyer et un abonnement récurrents ; dates calculées depuis le jour du lancement ;
  - dans la langue de l'app, et reconstruites si on change de langue dans les réglages (pour les captures en français et en anglais) ;
  - taux de change fixes sans réseau (`FakeExchangeRateRemoteRepository`), code PIN en mémoire (`InMemorySecureStore`), notifications jamais demandées ni programmées (`SilentNotificationService`) ;
  - restent actifs : l'écran de bienvenue (il s'efface seul en une seconde) et les toasts (n'apparaissent qu'après une action).
  - Tests : `test/demo_mode_test.dart` (7 tests).
- [x] Rassembler les fausses authentifications des tests sur `FakeAuthRepository` — fait le 23 décembre 2026 (branche `test-fakes-cleanup`). Il y en avait 8 (dans 7 fichiers de tests et l'assistant de l'écran d'accueil). Elles sont remplacées par `RecordingAuth` (`test/helpers/recording_auth.dart`), une sous-classe de `FakeAuthRepository` qui note chaque appel (« signIn », « reauth », « signOut »…) et échoue à la demande (erreur de connexion, fenêtre Google fermée, mauvais mot de passe, suppression hors ligne, état du compte, e-mail vérifié ou non). Le faux du mode démo ne change pas.
- [x] Enregistrement d'« ajouter un compte », « nouveau virement » et « premier compte » par les dépôts — fait le 23 décembre 2026. Les deux premiers passaient déjà par `AccountRepository` et `TransferRepository`. Le premier compte écrivait directement dans `HiveDataStore` depuis l'écran : il passe maintenant par `FirstAccountService` (`account/application/first_account_service.dart`, testé dans `test/first_account_service_test.dart`). Les dépôts Hive restent réels dans les tests (dossier temporaire), comme décidé plus haut.
- [x] Captures de ces trois écrans : « ajouter un compte » et « nouveau virement » y étaient déjà ; « premier compte » ajouté (`account_first`) le 23 décembre 2026. À reprendre avec les captures officielles : dans les tests, le texte en demi-gras (poids 600 : boutons, codes de devise) s'affiche en barres blanches, car le chargeur de polices des tests ne trouve pas ce poids. Sur téléphone, le texte s'affiche bien.

**Tests d'intégration** (dans `integration_test/`)

Faits le 23 décembre 2026 (`integration_test/app_flows_test.dart`), sur l'app réelle (routeur, écrans, Hive sur disque), avec la connexion et le cloud simulés (`integration_test/support/test_phone.dart` : `FakeAuthRepository`, `FakeServer` partagé entre « téléphones »). Les 6 passent sur un simulateur iPhone 17 Pro Max en 3 min 16 : `flutter test integration_test -d <appareil>`. Pas dans la CI : il faudrait un simulateur sur un Mac de GitHub (lent, et souvent indisponible) ; à lancer avant chaque version.

- [x] Inscription : pages de bienvenue, création du compte, devise, premier compte.
- [x] Ajout d'une dépense : date, compte, montant, catégorie ; solde et liste à jour.
- [x] Création d'un budget mensuel sur toutes les dépenses.
- [x] Virement entre deux comptes : les deux soldes suivent.
- [x] Verrouillage par PIN : choix du code, délai « Immédiatement », verrouillage en quittant l'app, mauvais code refusé, bon code accepté.
- [x] Déconnexion, puis connexion sur un **nouveau téléphone** : les données reviennent du cloud, sans repasser par la configuration.
- [x] Décidé le 23 décembre 2026 : le formulaire de virement garde la date du jour préremplie (`transfer_form_data.dart`), contrairement aux transactions.

### 7.2 Accessibilité

- [x] `Semantics` sur le sélecteur de type de transaction : bouton et état « sélectionné » existaient ; ajouté « choix exclusif » (23 décembre 2026).
- [x] `Semantics` sur le bouton d'échange de comptes : le libellé venait déjà de l'info-bulle ; l'échange est maintenant annoncé (« Comptes inversés ») (23 décembre 2026).
- [x] `Semantics` sur les touches du PIN : les points disent « 2 chiffres sur 4 saisis » (traduit) au lieu de « 2 / 4 », et le message d'erreur est annoncé dès qu'il apparaît (23 décembre 2026).
- [x] `Semantics` sur les pastilles de filtre : bouton, « sélectionné » quand le filtre est actif (23 décembre 2026). Les 4 points sont vérifiés par `test/accessibility_semantics_test.dart`.
- [x] Taille de texte à 200 % sans débordement : fait le 23 décembre 2026. Plafond monté de 130 % à 200 % (`app.dart`). Les 32 écrans capturés à 200 % (`GOLDENS_TEXT_SCALE=2`) : 2 débordaient (carte de compte, à hauteur fixe : son texte est limité à 130 % dans la carte seulement) et 6 coupaient des mots en plein milieu (« Sombr/e », « Dépense/s totales », « d'a/bonnements »…). Nouveau widget `WordSafeText` (un mot trop long pour sa place est réduit juste assez au lieu d'être coupé), utilisé dans `ItemCard`, `MenuTile`, les raccourcis de l'accueil et des comptes, la carte du solde, l'échéance d'un objectif ; les cartes de thème (Apparence) et les totaux (Aperçu) passent l'une sous l'autre à partir de 150 %. Tests dans `long_text_test.dart`. Reste possible ensuite : déclarer « Texte plus grand » dans les étiquettes d'accessibilité de l'App Store.
- [x] Contrastes vérifiés en clair et en sombre (`test/theme/contrast_test.dart`, au moins 4,5:1).

### 7.3 Intégration continue (GitHub Actions, `.github/workflows/ci.yml`) — écrite le 22 décembre 2026, active au premier push

- [x] `flutter pub get`, puis `flutter gen-l10n` et `build_runner` : échec si le code généré commité n'est pas à jour (il a déjà trouvé deux fichiers Riverpod en retard, régénérés).
- [x] `dart format --set-exit-if-changed`.
- [x] `flutter analyze`.
- [x] `flutter test` (sans `test_regression`, dont les captures dépendent de la date).
- [x] Échec si `print(` ou `debugPrint(` apparaît dans `lib/`.
- [x] Build Android : `apk --debug` (compile tout le code natif ; une build release demande la clé d'envoi, qui ne va pas sur GitHub). L'`appbundle` signé viendra avec Fastlane (P2 ci-dessous), la clé dans les secrets de GitHub.
- [x] Build `ipa --release --no-codesign`, sur macOS, seulement sur `main` ou lancé à la main (minutes macOS dix fois plus chères sur un dépôt privé). L'envoi des symboles à Crashlytics est sauté sur la CI, sauf avec `UPLOAD_CRASHLYTICS_SYMBOLS=true`. Essayé en local : l'archive se construit.
- [ ] Quand les builds publiées passeront par la CI avec `--split-debug-info` (7.4) : y envoyer les symboles Dart à Crashlytics (`firebase crashlytics:symbols:upload`), avec un compte de service Firebase gardé dans les secrets de GitHub (plutôt que `firebase login:ci`, dont le jeton est déprécié).
- [ ] (P2) Envoi automatique vers les pistes internes de Play et TestFlight (Fastlane).
- [x] Commité et poussé le 22 décembre 2026 (branche `production-readiness`, PR #1), CI verte, fusionné dans `main`.
- [x] (P2) Tests des règles Firestore (`firestore-tests/`, Java et émulateur) dans la CI, faits le 24 décembre 2026 (branche `rules-ci`) : job `rules` à chaque push et pull request, avec les 12 tests Firestore et les 13 vérifications des règles Storage (`tool/check_storage_rules.sh`), dans les émulateurs d'un projet fictif (`demo-matumizi`) : aucun vrai projet, aucun compte ni secret. Version de la CLI Firebase fixée (`FIREBASE_TOOLS_VERSION`), émulateurs gardés en cache.

### 7.4 Performances

- [ ] **À faire par vous, sur un vrai téléphone Android** : mesurer le démarrage à froid en profil (cible : moins de 2 s sur un appareil Android moyen) avec `flutter run --profile --trace-startup -d <téléphone>`, puis lire `timeToFirstFrameMicros` dans `build/start_up_info.json` (README, « Start-up time »). Préparé le 23 décembre 2026 : chaque étape avant la première image (Firebase, Crashlytics, App Check, Hive, notifications, verrouillage, images, formats de date) écrit sa durée dans le journal `Startup` et dans la timeline de DevTools (`lib/src/utils/startup_timer.dart`, rien en release). Un émulateur ou le mode debug ne disent rien de fiable.
- [x] Reporter après le premier écran ce qui n'est pas indispensable : vérifié le 23 décembre 2026, c'est déjà le cas. Le widget d'accueil, les rappels, les transactions récurrentes, les planificateurs et l'ouverture depuis une notification partent tous après `runApp` (`AppBootstrap.startServices`). Avant la première image ne reste que l'indispensable (Firebase, App Check avant tout accès, données chiffrées, verrouillage, qui doit cacher l'app dès la première image). À revoir seulement si la mesure ci-dessus dépasse la cible.
- [x] Longues listes : vérifié le 23 décembre 2026. Celles qui grandissent avec l'usage sont construites au fur et à mesure (`ListView.builder` ou slivers) : toutes les transactions (par jour), transferts, objectifs, récurrentes, devises, comptes à choisir. L'accueil n'affiche que les dernières transactions. Les autres écrans (budgets, dettes, abonnements, catégories) restent en `ListView`/colonne : quelques dizaines d'éléments au plus.
- [x] « Toutes les transactions » avec beaucoup de données : pas de pagination nécessaire (23 décembre 2026). La liste n'est construite que pour les jours visibles, et toutes les données sont déjà sur le téléphone (Hive). Le seul coût est le filtre, recalculé à chaque lettre tapée : mesuré à 20-45 ms pour 20 000 transactions (sur Mac). Le nom de catégorie n'est plus recalculé pour chaque transaction, mais une fois par catégorie (deux fois plus rapide avec une recherche).
- [x] Builds avec `--obfuscate --split-debug-info` (23 décembre 2026) : `tool/build_release.sh android|ios` compile, garde les symboles dans `symbols/<version>/<plateforme>/` (hors git, à sauvegarder) et les envoie à Crashlytics (`firebase crashlytics:symbols:upload`), plus les dSYM sur iOS. Il refuse une version déjà compilée. `--no-upload` pour compiler seulement. README, « Release builds ».

---

## Phase 8 — Finitions produit (P1 / P2)

- [x] Aucun texte en dur détecté dans les `Text(...)` (tout passe par l10n).
- [x] Export CSV des transactions (`transaction_csv_test.dart`).
- [x] (P1) Vérifier que les clés françaises et anglaises sont les mêmes : vérifié le 23 décembre 2026, 562 clés des deux côtés, mêmes variables ; l'écart de lignes vient des `@descriptions`, seulement dans l'anglais (fichier modèle). Les 14 textes identiques sont aussi corrects en français (« Date », « Note », « Photos »…).
- [x] (P1) Relire les traductions françaises et anglaises — faite le 23 décembre 2026 (branche `translations-review`). Les 582 textes relus dans les deux langues : rien ne manquait d'une langue à l'autre, aucune faute d'orthographe. Corrigé :
  - anglais : majuscules seulement au premier mot partout (55 textes : « Save changes », « Total balance », catégories par défaut…) ; « Log out » au lieu de « Logout » ; « Income » au lieu de « Incomes » ; plus de « successfully » dans les confirmations ; « New account » ; « Delete {name}? » pour une catégorie ;
  - français : « Se connecter » ; « Si le problème persiste » ; « Vos modifications sont enregistrées » (hors ligne) ; « Veuillez donner un nom au rappel » ; « et » au lieu de « & » dans les catégories par défaut ;
  - 5 textes qui ne servaient plus supprimés (`builtIn`, `otherCategories`, `debtsToReceive`, `debtsToPay`, `glanceTitle`).
  - Gardés exprès : « Photo » pour l'appareil photo (tient sur une ligne), « Récap hebdo ». Les catégories déjà créées chez les utilisateurs gardent leur nom.
- [x] (P1) Tablettes (iPad, tablettes Android, pliables ouverts), fait le 21 décembre 2026 : les écrans dans une colonne centrée de 560 points au plus, agrandie jusqu'à 25 % sur les grands iPad (×1,24 sur l'iPad Pro 13 pouces). Remplacé le 25 décembre 2026 par la mise en page ci-dessous ; l'agrandissement reste (`TabletScale`, `common_widgets/tablet_scale.dart`). Captures au format iPad : `GOLDENS_DEVICE=ipad`.
- [x] (P2) Vraie mise en page tablette, faite le 25 décembre 2026 (branche `tablet-layout`). Rien ne change sur téléphone.
  - Les onglets passent dans un rail à gauche, avec le « + » en haut (`RailScaffold`, `routing/rail_scaffold.dart`).
  - Deux colonnes dès 800 points de large (iPad 11 pouces debout ou couché, iPad 13 pouces) : l'écran principal de l'onglet à gauche (Accueil, Portefeuille, Profil, 360 points), l'écran ouvert depuis celui-ci à droite (720 points au plus), comme Réglages sur iPad. Avant d'ouvrir quoi que ce soit, la colonne de droite dit « Choisissez un élément à gauche pour l'afficher ici ». Aperçu, sans liste, prend les deux colonnes.
  - Un nouvel écran ouvert depuis la gauche remplace celui de droite au lieu de s'empiler (`openDetail`, `routing/app_layout.dart`) ; le retour referme la colonne. Les cartes de l'accueil (dettes, abonnements, objectif, budget, rappels, virement) s'ouvrent aussi à droite de l'accueil, sans changer d'onglet. Chaque onglet garde ses écrans ouverts.
  - Moins large (iPad mini debout, écran partagé) : le rail et une seule colonne ; les écrans s'ouvrent dans la colonne, le rail reste visible. Fenêtre de téléphone (écran partagé étroit) : la barre d'onglets du téléphone.
  - Sur tablette, les écrans des onglets restent dans leur onglet (`tabletDevice`, décidé une fois au démarrage d'après la taille de l'écran). Sur téléphone, ils couvrent toujours les onglets.
  - Les écrans hors des onglets (bienvenue, connexion, nouvelle transaction, détail d'une transaction, devises) restent dans une colonne centrée (`TabletColumn`).
  - Tests : `tablet_layout_test.dart` (12 tests : téléphone, deux colonnes, remplacement, onglets, Aperçu, une colonne, rotation, écran d'un autre onglet) et `tablet_scale_test.dart`.
  - Détail d'une transaction dans la colonne de droite, fait le 26 décembre 2026 (branche `tablet-transaction-details`) : touché dans l'accueil, il remplace ce qui est ouvert à droite ; touché dans « Toutes les transactions » (déjà à droite), il s'ouvre par-dessus la liste et le retour y ramène. Seuls les liens de la colonne de gauche remplacent la colonne de droite (`ListPaneScope`). Sur tablette, l'écran est rattaché à l'onglet Accueil (`/home/transaction-details`) ; sur téléphone, il couvre toujours tout (`/transaction-details`).
- [x] (P1) Bannière « hors ligne » : faite le 23 décembre 2026. Pastille « Hors ligne » au-dessus du bouton « + » (`OfflineBadge`), d'après Firestore lui-même (cache ou serveur, `isOnlineProvider`) plutôt qu'un paquet de connectivité (le Wi-Fi peut être allumé sans Internet). Elle n'apparaît qu'après 3 s hors ligne (pas de clignotement au démarrage, quand Firestore lit d'abord son cache) ; un toucher affiche l'explication, et les lecteurs d'écran l'annoncent. 5 tests.
- [x] (P1) Message clair quand la synchronisation échoue : fait le 23 décembre 2026. Toutes les erreurs de synchronisation (données, réglages, photos) passent par `SyncFailures`, qui les trie (`isTransientSyncError`) : hors ligne ou serveur lent, simple journal (la pastille « Hors ligne » suffit) ; refus du serveur (règles, App Check, quota…), envoi à Crashlytics et message à l'utilisateur (« Problème de synchronisation… écrivez-nous depuis Profil > À propos »), au plus une fois toutes les 5 minutes. 6 tests.
- [x] (P2) Export complet en JSON : fait le 23 décembre 2026. Réglages > Compte > « Exporter mes données » écrit toutes les données dans un fichier `matumizi_<date>.json` et ouvre le partage (Fichiers, Drive, e-mail…). Le fichier reprend exactement le format de la synchronisation (mêmes codecs, `features/backup/`), avec `app`, `format` (version 1), `appVersion`, `exportedAt` et le réglage de devise : la restauration pourra le relire avec le même code. La liste des données est maintenant partagée par la synchronisation et l'export (`userCollections`) : une nouvelle donnée ne peut pas être oubliée dans l'un des deux. Les soldes des comptes ne sont pas écrits (recalculés), ni les photos (seulement leurs noms). 4 tests (`backup_export_test.dart`). Le PDF n'est pas fait : le CSV couvre déjà la lecture dans un tableur.
- [x] (P2) Restauration depuis cet export : faite le 23 décembre 2026. Réglages > Compte > « Restaurer depuis un export » ouvre le sélecteur de fichiers (`file_selector`, paquet officiel de Flutter), lit le fichier (`BackupFormat.read` : refuse un fichier qui n'est pas un export Matumizi, ou d'une version plus récente de l'app), puis demande confirmation (« N éléments manquants seront rajoutés… rien n'est remplacé ni supprimé »). Comme choisi : **seulement ce qui manque** (même identifiant = déjà là, version actuelle gardée) ; la devise par défaut seulement si aucune n'est réglée. Les éléments illisibles sont ignorés et comptés. Ensuite : soldes recalculés, rappels replanifiés, récurrentes rattrapées, et la synchronisation envoie les éléments rajoutés au cloud. 9 tests (`backup_restore_test.dart`). **À faire par vous** : un essai sur téléphone (exporter, supprimer une transaction, restaurer).
- [x] (P2) Notifications après un redémarrage du téléphone : vérifié dans le code le 23 décembre 2026. Sur Android, le récepteur de démarrage du plugin (`ScheduledNotificationBootReceiver`, avec `RECEIVE_BOOT_COMPLETED`, aussi après une mise à jour de l'app) replanifie les notifications. Sur iOS, le système les garde. L'app replanifie aussi tout à chaque ouverture (rappels, récap, rappels de paiement). **À faire par vous** : essai sur un vrai téléphone (créer un rappel dans 10 min, redémarrer).
- [x] (P2) Ne pas déranger (Android 14+) : fait le 23 décembre 2026. L'app ne passe jamais outre (la permission `ACCESS_NOTIFICATION_POLICY` est retirée, voir 2.5) : pendant Ne pas déranger, ses notifications arrivent sans bruit dans le volet. Les rappels et les rappels de paiement portent maintenant la catégorie Android « rappel » : si l'utilisateur autorise les rappels dans Ne pas déranger, ils passent. Le rappel quotidien de saisie, les alertes de budget et le récap n'en ont pas (ce ne sont pas des échéances).
- [x] (P2) Notifications refusées : fait le 23 décembre 2026. Avant, tout était sauté sans rien dire. Maintenant, une bannière « Les notifications de Matumizi sont désactivées… » avec « Activer » (ouvre les réglages de notifications de l'app, paquet `app_settings`) s'affiche en haut de Rappels et au-dessus des réglages de notifications. La permission est relue à chaque retour dans l'app (`NotificationPermissionMonitor`) : quand elle vient d'être donnée, le récap, le rappel quotidien et les rappels de paiement sautés sont planifiés aussitôt, et les rappels replanifiés. Coupé en mode démo. 8 tests (`notification_permission_test.dart`).
- [x] (P2) Widget d'accueil iOS, fait le 29 décembre 2026 (branche `ios-home-widget`) : il n'existait que sur Android. Extension WidgetKit `BalanceWidgetExtension` (`ios/BalanceWidget/`, SwiftUI), tailles petite et moyenne, même dégradé et mêmes textes que le widget Android (envoyés par l'app, déjà traduits) ; « + » sur la taille moyenne (une petite n'a qu'une zone à toucher). Données partagées par l'App Group `group.app.matumizi` (`Runner.entitlements`, `BalanceWidget.entitlements`), même lien qu'Android (`matumizi://add?homeWidget`, schéma `expensetracker://` renommé le 30 décembre 2026), deep linking de Flutter coupé dans `Info.plist` comme sur Android. Version du widget reprise de `pubspec.yaml` (`BalanceWidget.xcconfig`). Vérifié sur simulateur : builds debug et release, données reçues par le conteneur partagé.
  - [ ] **À vérifier par vous** sur le simulateur : ajouter le widget (appui long sur l'écran d'accueil > « + » > Matumizi), voir le solde, toucher « + » (s'ouvre sur « Nouvelle transaction »).
  - [ ] Sur un vrai iPhone : il faut l'Apple Developer Program (2.3), un compte gratuit ne permet pas les App Groups. À la première signature, Xcode enregistre l'App Group et l'identifiant `app.matumizi.BalanceWidget`.
  - [ ] Ensuite seulement : ajouter le widget à la fiche App Store (`docs/textes_stores.md`).
- [x] (P2) Widget d'accueil : mise à jour après une synchronisation, faite le 24 décembre 2026 (branche `widget-sync-update`). Les comptes et les transactions reçus du cloud mettaient déjà le widget à jour (fournisseurs branchés sur Hive). Seule la devise par défaut changée sur un autre téléphone (ou par une restauration) n'était jamais relue : le widget, et toute l'app, gardaient l'ancienne devise jusqu'au relancement. `DefaultCurrencyController` suit maintenant la boîte Hive (`HiveDataStore.watchDefaultCurrency`). Test de bout en bout (`home_widget_sync_test.dart`) : un autre téléphone change la devise et ajoute un compte, le widget affiche le nouveau total dans la nouvelle devise. Le widget ne bouge pas tant que l'app est fermée : Firestore ne synchronise que quand l'app tourne.
- [ ] (P2, après la première sortie) D'autres langues, puisque l'app vise le monde entier (votre décision du 29 décembre 2026) : d'abord les fiches des stores (traduire `docs/textes_stores.md`), puis l'app (fichiers `app_<langue>.arb`, formats de date et de montants, sens de lecture de droite à gauche pour l'arabe). Langues à choisir par vous, par exemple espagnol, portugais, arabe, swahili. Vérifier aussi les textes à 200 % et les captures de référence dans chaque langue.

---

## Phase 9 — Publication (P0)

**Fiches des stores**

- [ ] Captures téléphone et tablette, clair et sombre, français et anglais, avec Maestro, **juste avant l'envoi** (quand l'interface ne bouge plus) :
  - [x] Outils prêts le 29 décembre 2026 (branche `maestro-screenshots`) ; il ne reste qu'à lancer les scripts juste avant l'envoi :
    - Maestro 2.14.0 installé dans `~/.maestro` (sans toucher à `.zshrc`) ; les scripts le trouvent seuls et coupent ses statistiques (`MAESTRO_CLI_NO_ANALYTICS=1`).
    - Identifiants pour les scénarios, indépendants de la langue (`lib/src/constants/ui_ids.dart`, posés par `UiId`) : les 4 onglets (barre et rail), le « + », l'onglet Objectifs, les lignes Comptes et Dettes du profil, et l'écran de bienvenue (le scénario attend qu'il disparaisse).
    - Scénario `.maestro/store_screenshots.yaml` : accueil, aperçu, nouvelle transaction, budgets, objectifs, comptes, dettes, numérotés dans cet ordre. L'app est relancée entre les écrans ouverts par-dessus les onglets (pas de commande « retour » sur iOS) ; le mode démo recrée les mêmes données à chaque lancement, donc pas besoin de `clearState`.
    - La langue et le thème sont ceux de l'appareil, réglés par les scripts (l'app les suit tant qu'on ne les a pas choisis, et le mode démo oublie ses réglages à chaque lancement) : `AppleLanguages` et `simctl ui appearance` sur iOS ; `cmd locale set-app-locales` et `cmd uimode night` sur Android.
    - `tool/take_screenshots_ios.sh [light|dark] [langues…]` : iPhone 17 Pro Max et iPad Pro 13 pouces créés puis supprimés, barre d'état à 9:41, batterie pleine. `tool/take_screenshots_android.sh` : téléphone (Pixel 9) et tablette 10 pouces (Pixel Tablet) créés puis supprimés, sur le port 5580, barre d'état en mode démo. Captures dans `screenshots/<système>/<clair ou sombre>/<langue>/<appareil>/` (ignoré par git).
    - Essais le 29 décembre 2026, en clair, français et anglais : 28 captures iOS, aux formats exacts (1320 × 2868 et 2064 × 2752), et 28 captures Android (téléphone 1080 × 2424, tablette 2560 × 1600, à l'horizontale). À lancer avec `IOS_RUNTIME=com.apple.CoreSimulator.SimRuntime.iOS-26-4` : sous iOS 27, l'app démarre (UIScene, voir « Vérifications avant envoi ») mais Maestro 2.14 n'arrive pas à lire l'écran (« viewHierarchy… timed out », essayé le 30 décembre 2026).
    - Défaut trouvé au passage et corrigé : sur tablette en deux colonnes, les lecteurs d'écran (VoiceOver, TalkBack) ne voyaient ni le rail ni la colonne de gauche. La barrière des écrans de droite (`ModalBarrier`, qui contient un `BlockSemantics`) masquait ce qui était dessiné avant elle. Le panneau de droite a maintenant son propre conteneur sémantique (`rail_scaffold.dart`) ; test dans `tablet_layout_test.dart`.
  - Formats : iPhone 6,9 pouces 1320 × 2868 (obligatoire) ; iPad 13 pouces 2064 × 2752 (obligatoire tant que l'app est compatible iPad, il montrera le rail et les deux colonnes) ; téléphone Android (au moins 2) ; tablettes Android 7 et 10 pouces (conseillé).
  - Montage marketing (titres, fond) : Figma (connecteur à autoriser) ou script et page HTML ; textes à choisir par vous.
- [ ] Texte de présentation, court et long, en français et en anglais : brouillon du 29 décembre 2026 dans `docs/textes_stores.md` (Google Play et App Store), à relire par vous.
- [ ] Mots-clés et catégorie (Finance) : proposés dans le même document (Finance, et Productivité en secondaire sur l'App Store), à valider.
- [ ] E-mail de support et URL de la politique de confidentialité.

**Bêta**

- [ ] Piste de test interne sur Google Play.
- [ ] TestFlight.
- [ ] 5 à 10 testeurs pendant une semaine, en suivant Crashlytics.

**Vérifications avant envoi**

- [x] Projet Firebase de Matumizi : `expense-tracker-96bbb`, réservé à Matumizi depuis le 14 décembre 2026 (voir 2.1). Plus de migration à prévoir.
- [x] (P0) Passer au cycle de vie UIScene sur iOS. Trouvé le 29 décembre 2026 : compilée avec Xcode 27 (SDK iOS 27), l'app plantait au démarrage sous iOS 27 (`UIApplicationEvaluateRuntimeIssueForNoSceneLifecycleAdoption`), car Apple exige maintenant UIScene. Fait le 30 décembre 2026 (branche `ios-uiscene`), selon le modèle de Flutter : `UIApplicationSceneManifest` avec `FlutterSceneDelegate` dans `Info.plist`, et plugins enregistrés dans `didInitializeImplicitFlutterEngine` (`AppDelegate.swift`) ; le rappel des notifications en arrière-plan et le délégué des notifications restent au lancement. Plugins vérifiés : connexion Google, `home_widget`, Firebase Auth, `local_auth`, `share_plus` suivent déjà les scènes ; les notifications et le stockage sécurisé n'utilisent que des événements de l'app.
  - Vérifié : l'app démarre sous iOS 27 ; tests d'intégration 6/6 sous iOS 27 et sous iOS 26.1 ; parcours Maestro des captures sous iOS 26.4 ; build release (`CI=true flutter build ios --release --no-codesign`) avec la scène et le widget.
  - Test du verrou PIN instable trouvé au passage (4 réussites sur 6 sous iOS 27) : il touchait « Immédiatement » pendant que la feuille montait. `_tap` (`integration_test/support/test_phone.dart`) attend maintenant que l'élément soit touchable : 4 sur 4, puis la suite complète.
  - [ ] À essayer par vous sur un vrai iPhone (programme Apple payant) : toucher une notification de rappel app fermée (elle doit ouvrir l'app au bon endroit), le widget et la connexion Google.
- [ ] Build release signée.
  - [x] Android, vérifiée le 29 décembre 2026 : `app-release.aab` signé avec la clé d'envoi (empreinte SHA-256 identique à `matumizi-upload.jks`, pas la clé de debug), obfusqué, réduit par R8. APK release en mode démo essayé sur un émulateur Android 15 : démarrage, onglets, ajout d'une dépense (compte, catégorie, calendrier, solde à jour), export JSON et feuille de partage, sans erreur de l'app. Construit par Gradle sans `uploadCrashlyticsMappingFileRelease` pour ne rien envoyer : la vraie build passe par `tool/build_release.sh`. Non essayés en release : connexion, synchronisation et App Check (mode normal).
  - [x] Outils Android mis à jour le 29 décembre 2026 (branches `android-release-kotlin` et `gradle9-agp9`), parce qu'ils étaient au minimum accepté par Flutter : Kotlin 2.3.20 (syntaxe `compilerOptions`), Gradle 9.3.1, AGP 9.1.0, et l'app n'applique plus elle-même le plugin Kotlin (`kotlin-android`). Build release et essai en mode démo refaits sur émulateur : sans erreur.
  - [ ] Passer à « Built-in Kotlin » (`android.builtInKotlin=true`) : attend que les plugins le suivent. Firebase fait le 29 décembre 2026 (branche `firebase-major` : `firebase_core` 5, `firebase_auth` 7, `cloud_firestore` 7, `firebase_storage` 14, `firebase_crashlytics` 6, `firebase_analytics` 13, `firebase_performance` 0.12, `firebase_app_check` 0.5 ; SDK natifs iOS 13 et Android BoM 35, aucun changement de code). Autres plugins mis à jour le 29 décembre 2026 (branche `plugins-builtin-kotlin`) : `share_plus` 13, `package_info_plus` 10, `home_widget` 0.11, `flutter_timezone` 5.1.1, sans changement de code. `home_widget` suit déjà Built-in Kotlin (il n'applique l'ancien plugin que tant que `android.builtInKotlin=false`). Seul blocage : `in_app_review` 2.0.12, sa dernière version, applique toujours `kotlin-android` ; essayé le 29 décembre 2026, `android.builtInKotlin=true` fait échouer la build (« The 'org.jetbrains.kotlin.android' plugin is no longer required… »). À reprendre quand `in_app_review` sera mis à jour (ou le remplacer). Flutter refusera un jour de construire avec ces plugins.
  - [x] Mode démo sans Firebase, corrigé le 29 décembre 2026 (branche `demo-no-firebase`). Firebase démarrait seul avant Dart et contactait le projet : sur Android, Crashlytics et Sessions (`FirebaseSessions: Fetched settings`) ; sur iOS, `firebase-settings.crashlytics.com` et `firebaselogging-pa.googleapis.com`. Maintenant, une build avec `--dart-define=DEMO=true` :
    - Android : `build.gradle.kts` lit les `dart-defines` que Flutter passe à Gradle et désactive `FirebaseInitProvider` (manifeste, `firebaseAutoStart`) ;
    - iOS : l'étape Xcode « Demo mode: no Firebase » retire `GoogleService-Info.plist` de l'app (`firebase_core` appelle `FirebaseApp.configure()` dès qu'il le trouve) ; l'envoi des symboles Crashlytics est sauté sans ce fichier.
    - Vérifié : en démo, plus aucune connexion vers Firebase (iOS : aucune connexion du tout) ; reste sur Android le module de mesure de Google, chargé par le plugin `firebase_analytics` mais désactivé par le manifeste (« App measurement disabled »). Les builds normales gardent le démarrage de Firebase (manifeste `enabled="true"`, fichier présent).
  - [ ] iOS : attend l'Apple Developer Program (2.3).
- [ ] Règles Firestore et Storage déployées (par vous).
- [ ] App Check imposé.
- [ ] Crashlytics reçoit bien un plantage de test.
- [ ] Suppression de compte testée de bout en bout.
- [x] Aucun identifiant `com.example` restant, vérifié le 30 décembre 2026 : Android (`applicationId`, `namespace`, dossier Kotlin), iOS (les 9 réglages de bundle : app, widget, tests), fichiers Firebase et paquet Dart utilisent tous `app.matumizi` ou `matumizi`. Le schéma des liens du widget, `expensetracker://` (ancien nom), est devenu `matumizi://`. Les anciennes apps de la console Firebase n'y sont plus non plus (vérifié le 31 décembre 2026, voir 2.1).

**Envoi**

- [ ] Envoi en revue sur Google Play.
- [ ] Envoi en revue sur l'App Store.
- [ ] Déploiement progressif sur Google Play (20 %, puis 50 %, puis 100 %).

---

## Ordre conseillé

1. Les décisions du début du plan.
2. Phase 1 : architecture d'Andrea (1.1), contrôleurs Riverpod (1.2), logs (1.3), thème (1.4), découpage (1.5), nettoyage (1.6).
3. Phase 2 : identité et signature.
4. Phase 3 : authentification.
5. Phase 4 : données et sécurité.
6. Phase 5 : mentions légales.
7. Phase 6 : suivi en production.
8. Phase 7 : qualité et automatisation.
9. Phase 8 : finitions.
10. Phase 9 : publication.

Les phases 2, 3 et 5 peuvent avancer en parallèle de la phase 1 une fois les décisions prises.
