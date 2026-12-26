// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Matumizi';

  @override
  String get splashTagline => 'Suivi des dépenses et du budget';

  @override
  String get splashMessage =>
      'Voyez où va votre argent, et gardez le cap sur ce qui compte pour vous.';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get edit => 'Modifier';

  @override
  String get save => 'Enregistrer';

  @override
  String get saveChanges => 'Enregistrer';

  @override
  String get next => 'Suivant';

  @override
  String get yes => 'Oui';

  @override
  String get create => 'Créer';

  @override
  String get add => 'Ajouter';

  @override
  String get all => 'Tout';

  @override
  String get apply => 'Appliquer';

  @override
  String get seeAll => 'Tout voir';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get yesterday => 'Hier';

  @override
  String get amount => 'Montant';

  @override
  String get date => 'Date';

  @override
  String get time => 'Heure';

  @override
  String get comment => 'Commentaire';

  @override
  String get note => 'Note';

  @override
  String get name => 'Nom';

  @override
  String get account => 'Compte';

  @override
  String get category => 'Catégorie';

  @override
  String get income => 'Revenus';

  @override
  String get incomes => 'Revenus';

  @override
  String get expenses => 'Dépenses';

  @override
  String get thisMonth => 'Ce mois-ci';

  @override
  String get allExpenses => 'Toutes les dépenses';

  @override
  String get deletedAccount => 'Compte supprimé';

  @override
  String get selectDate => 'Choisir une date';

  @override
  String get selectAccount => 'Choisir un compte';

  @override
  String get selectCategory => 'Choisir une catégorie';

  @override
  String get addNoteHint => 'Ajouter une note…';

  @override
  String get homeTitle => 'Accueil';

  @override
  String get overviewTitle => 'Aperçu';

  @override
  String get budgetsTitle => 'Budgets';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get accountsTitle => 'Comptes';

  @override
  String get categoriesTitle => 'Catégories';

  @override
  String get remindersTitle => 'Rappels';

  @override
  String get transactionsTitle => 'Transactions';

  @override
  String get transfersTitle => 'Virements';

  @override
  String get logout => 'Déconnexion';

  @override
  String get errorGeneric => 'Une erreur est survenue. Veuillez réessayer.';

  @override
  String get errorAmountMin => 'Le montant doit être d\'au moins 0,01';

  @override
  String get errorAmountMax => 'Le montant ne peut pas dépasser 100 000 000';

  @override
  String get errorBalanceNegative => 'Le solde ne peut pas être négatif';

  @override
  String get errorAccountRequired => 'Veuillez choisir un compte';

  @override
  String get errorCategoryRequired => 'Veuillez choisir une catégorie';

  @override
  String get errorDateRequired => 'Veuillez choisir une date';

  @override
  String get errorTimeRequired => 'Veuillez choisir une heure';

  @override
  String get errorReferenceAmountRequired =>
      'Veuillez saisir le montant dans la devise du compte';

  @override
  String get errorNameRequired => 'Veuillez saisir un nom';

  @override
  String get errorBudgetNameRequired => 'Veuillez donner un nom au budget';

  @override
  String get errorIconRequired => 'Veuillez choisir une icône';

  @override
  String get errorColorRequired => 'Veuillez choisir une couleur';

  @override
  String get errorCurrencyRequired => 'Veuillez choisir une devise';

  @override
  String get errorSameAccounts => 'Veuillez choisir deux comptes différents';

  @override
  String get errorConvertedAmountMin =>
      'Le montant converti doit être d\'au moins 0,01';

  @override
  String get errorInsufficientBalance => 'Solde insuffisant';

  @override
  String get errorAccountNotFound => 'Compte introuvable';

  @override
  String get errorTransactionNotFound => 'Cette transaction n\'existe plus';

  @override
  String errorCategoryInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Cette catégorie est utilisée par $count transactions et ne peut pas être supprimée.',
      one:
          'Cette catégorie est utilisée par 1 transaction et ne peut pas être supprimée.',
    );
    return '$_temp0';
  }

  @override
  String errorCouldNotCreateAccount(String error) {
    return 'Impossible de créer le compte : $error';
  }

  @override
  String get authErrorInvalidCredentials => 'E-mail ou mot de passe incorrect.';

  @override
  String get authErrorEmailInUse =>
      'Un compte existe déjà avec cet e-mail. Connectez-vous plutôt.';

  @override
  String get authErrorInvalidEmail => 'Cette adresse e-mail n\'est pas valide.';

  @override
  String get authErrorWeakPassword =>
      'Mot de passe trop faible : utilisez au moins 6 caractères.';

  @override
  String get authErrorUserDisabled => 'Ce compte a été désactivé.';

  @override
  String get authErrorDifferentSignInMethod =>
      'Cette adresse a déjà un compte avec mot de passe. Connectez-vous avec votre e-mail et votre mot de passe.';

  @override
  String get authErrorWrongGoogleAccount =>
      'Choisissez le compte Google avec lequel vous êtes connecté.';

  @override
  String get confirmWithGoogle => 'Confirmer avec Google';

  @override
  String get deleteAccountGoogleHint =>
      'Pour confirmer, reconnectez-vous avec votre compte Google.';

  @override
  String get signedOutAccountDeleted =>
      'Ce compte a été supprimé. Vous avez été déconnecté.';

  @override
  String get signedOutSessionEnded =>
      'Votre session a pris fin. Reconnectez-vous.';

  @override
  String get authErrorTooManyRequests =>
      'Trop de tentatives. Réessayez plus tard.';

  @override
  String get authErrorNetwork => 'Pas de connexion Internet.';

  @override
  String get authErrorGeneric =>
      'L\'authentification a échoué. Veuillez réessayer.';

  @override
  String get signIn => 'Se connecter';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get enterEmail => 'Saisissez votre e-mail';

  @override
  String get enterEmailError => 'Veuillez saisir votre e-mail';

  @override
  String get invalidEmailError => 'Veuillez saisir un e-mail valide';

  @override
  String get enterPassword => 'Saisissez votre mot de passe';

  @override
  String get enterPasswordError => 'Veuillez saisir votre mot de passe';

  @override
  String get passwordTooShort =>
      'Le mot de passe doit contenir au moins 6 caractères';

  @override
  String get haveAccount => 'Déjà un compte ? Connectez-vous';

  @override
  String get noAccount => 'Pas encore de compte ? Créez-en un';

  @override
  String get or => 'OU';

  @override
  String get continueWithGoogle => 'Continuer avec Google';

  @override
  String get continueWithApple => 'Continuer avec Apple';

  @override
  String get onboardingTitle1 => 'Suivez vos dépenses';

  @override
  String get onboardingText1 =>
      'Gardez un œil sur vos dépenses et respectez votre budget facilement';

  @override
  String get onboardingTitle2 => 'Fixez votre budget';

  @override
  String get onboardingText2 =>
      'Créez des budgets par catégorie et suivez votre progression';

  @override
  String get letsStart => 'C\'est parti';

  @override
  String get chooseDefaultCurrency => 'Choisissez votre devise par défaut';

  @override
  String get mainAccount => 'Compte principal';

  @override
  String get enterMainBalance => 'Saisissez le solde de votre compte principal';

  @override
  String get addMoreAccountsLater =>
      'Vous pourrez ajouter d\'autres comptes dans la section Comptes';

  @override
  String get totalBalance => 'Solde total';

  @override
  String get noTransactionYet =>
      'Aucune transaction. Touchez « + » pour en ajouter une';

  @override
  String get deleteTransaction => 'Supprimer la transaction';

  @override
  String get deleteTransactionMessage =>
      'Le montant sera rendu au solde du compte. Cette action est irréversible.';

  @override
  String get transactionDeleted => 'Transaction supprimée';

  @override
  String get transactionUpdated => 'Transaction modifiée';

  @override
  String get transactionSaved => 'Transaction enregistrée';

  @override
  String get editTransaction => 'Modifier la transaction';

  @override
  String get addTransaction => 'Nouvelle transaction';

  @override
  String get saveTransaction => 'Enregistrer la transaction';

  @override
  String get transactionType => 'Type de transaction';

  @override
  String get typeExpense => 'Dépense';

  @override
  String get typeIncome => 'Revenu';

  @override
  String get commentOptional => 'Commentaire (facultatif)';

  @override
  String get attachmentsOptional => 'Pièces jointes (facultatif)';

  @override
  String get camera => 'Photo';

  @override
  String get gallery => 'Galerie';

  @override
  String get searchTransactionsHint =>
      'Rechercher une note, une catégorie ou un montant';

  @override
  String get clearSearch => 'Effacer la recherche';

  @override
  String get filterAllTypes => 'Tous les types';

  @override
  String get filterType => 'Type';

  @override
  String get filterPeriod => 'Période';

  @override
  String get clearAll => 'Tout effacer';

  @override
  String get clearFilters => 'Effacer les filtres';

  @override
  String get periodAllTime => 'Depuis toujours';

  @override
  String get periodThisMonth => 'Ce mois-ci';

  @override
  String get periodLastMonth => 'Le mois dernier';

  @override
  String get periodLast3Months => 'Les 3 derniers mois';

  @override
  String get periodThisYear => 'Cette année';

  @override
  String get periodCustom => 'Période personnalisée';

  @override
  String get periodCustomOption => 'Période personnalisée…';

  @override
  String get noTransactionsMatch =>
      'Aucune transaction ne correspond à votre recherche';

  @override
  String get noTransactionsYet => 'Aucune transaction pour l\'instant';

  @override
  String get overviewTotalIncome => 'Revenus totaux';

  @override
  String get overviewTotalExpenses => 'Dépenses totales';

  @override
  String get statistics => 'Statistiques';

  @override
  String transactionsNotCounted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count transactions dans une autre devise ne sont pas comptées : les taux de change sont indisponibles hors ligne.',
      one:
          '1 transaction dans une autre devise n\'est pas comptée : les taux de change sont indisponibles hors ligne.',
    );
    return '$_temp0';
  }

  @override
  String get noIncomeThisMonth => 'Aucun revenu ce mois-ci';

  @override
  String get noExpensesThisMonth => 'Aucune dépense ce mois-ci';

  @override
  String get periodDaily => 'Jour';

  @override
  String get periodWeekly => 'Semaine';

  @override
  String get periodMonthly => 'Mois';

  @override
  String get periodYearly => 'Année';

  @override
  String get periodCurrentDay => 'Aujourd\'hui';

  @override
  String get periodCurrentWeek => 'Cette semaine';

  @override
  String get periodCurrentMonth => 'Ce mois-ci';

  @override
  String get periodCurrentYear => 'Cette année';

  @override
  String get periodInDay => 'aujourd\'hui';

  @override
  String get periodInWeek => 'cette semaine';

  @override
  String get periodInMonth => 'ce mois-ci';

  @override
  String get periodInYear => 'cette année';

  @override
  String get newBudget => 'Nouveau budget';

  @override
  String get editBudget => 'Modifier le budget';

  @override
  String get createBudget => 'Créer le budget';

  @override
  String get createABudget => 'Créer un budget';

  @override
  String get deleteBudget => 'Supprimer le budget';

  @override
  String deleteBudgetMessage(String name) {
    return 'Supprimer « $name » ? Vos transactions ne sont pas touchées.';
  }

  @override
  String get budgetCreated => 'Budget créé';

  @override
  String get budgetUpdated => 'Budget modifié';

  @override
  String get budgetNameHint => 'ex. Courses, Sorties, Dépenses du mois';

  @override
  String get budgetLimit => 'Plafond';

  @override
  String get budgetRenews => 'Se renouvelle chaque';

  @override
  String get budgetCounts => 'Prend en compte';

  @override
  String get noBudgetsYet => 'Aucun budget';

  @override
  String get noBudgetsSubtitle =>
      'Fixez une limite par jour, semaine, mois ou année et voyez combien il vous reste à dépenser.';

  @override
  String countOnTrack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budgets respectés',
      one: '1 budget respecté',
    );
    return '$_temp0';
  }

  @override
  String countNearLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count proches de la limite',
      one: '1 proche de la limite',
    );
    return '$_temp0';
  }

  @override
  String countOverBudget(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dépassés',
      one: '1 dépassé',
    );
    return '$_temp0';
  }

  @override
  String budgetOfAmount(String amount) {
    return 'sur $amount';
  }

  @override
  String budgetOverBy(String amount) {
    return 'Dépassé de $amount';
  }

  @override
  String budgetLeftToday(String amount) {
    return 'Reste $amount aujourd\'hui';
  }

  @override
  String budgetLeftPerDay(String left, String perDay, int days) {
    return 'Reste $left · $perDay/jour pendant $days jours';
  }

  @override
  String budgetExpensesNotCounted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dépenses non comptées : taux de change indisponibles',
      one: '1 dépense non comptée : taux de change indisponibles',
    );
    return '$_temp0';
  }

  @override
  String budgetExceededTitle(String name) {
    return 'Budget dépassé : $name';
  }

  @override
  String budgetAlmostUsedTitle(String name) {
    return 'Budget presque atteint : $name';
  }

  @override
  String budgetExceededBody(String over, String limit, String period) {
    return 'Vous dépassez de $over votre limite de $limit $period.';
  }

  @override
  String budgetAlmostUsedBody(int percent, String period, String left) {
    return 'Vous avez utilisé $percent % $period. Il reste $left.';
  }

  @override
  String weeklyRecapOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Récap de la semaine : $count budgets dépassés',
      one: 'Récap de la semaine : 1 budget dépassé',
    );
    return '$_temp0';
  }

  @override
  String weeklyRecapNear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Récap de la semaine : $count budgets presque atteints',
      one: 'Récap de la semaine : 1 budget presque atteint',
    );
    return '$_temp0';
  }

  @override
  String get weeklyRecapAllOnTrack =>
      'Récap de la semaine : tous vos budgets sont respectés';

  @override
  String weeklyRecapLine(String name, String spent, String limit, int percent) {
    return '$name : $spent sur $limit ($percent %)';
  }

  @override
  String moreCount(int count) {
    return '+$count autres';
  }

  @override
  String get dailyReminderTitle => 'N\'oubliez pas vos dépenses';

  @override
  String get dailyReminderBody =>
      'Vous n\'avez rien enregistré aujourd\'hui. Prenez quelques secondes pour ajouter vos dépenses du jour.';

  @override
  String get dailyReminderCardTitle => 'Rappel quotidien de suivi';

  @override
  String dailyReminderCardSubtitle(String time) {
    return 'Chaque jour à $time, si rien n\'est enregistré';
  }

  @override
  String get yourReminders => 'Vos rappels';

  @override
  String reminderMonthDay(int day) {
    return 'le $day';
  }

  @override
  String get changeTime => 'Changer l\'heure';

  @override
  String get channelReminders => 'Rappels';

  @override
  String get channelRemindersDescription => 'Vos rappels de dépenses';

  @override
  String get channelBudgetAlerts => 'Alertes de budget';

  @override
  String get channelBudgetAlertsDescription =>
      'Quand un budget est presque atteint ou dépassé';

  @override
  String get channelWeeklyRecap => 'Récap hebdomadaire des budgets';

  @override
  String get channelWeeklyRecapDescription =>
      'Récapitulatif de vos budgets chaque dimanche';

  @override
  String get channelDailyReminder => 'Rappel quotidien de suivi';

  @override
  String get channelDailyReminderDescription =>
      'Vous rappelle d\'enregistrer vos dépenses quand vous oubliez';

  @override
  String get accountUpdated => 'Compte modifié';

  @override
  String get accountAdded => 'Compte ajouté';

  @override
  String get editAccount => 'Modifier le compte';

  @override
  String get addNewAccount => 'Nouveau compte';

  @override
  String get addAccount => 'Ajouter un compte';

  @override
  String get deleteAccount => 'Supprimer le compte';

  @override
  String deleteAccountMessage(String name) {
    return 'Supprimer $name et toutes ses transactions ? Cette action est irréversible.';
  }

  @override
  String get accountName => 'Nom du compte';

  @override
  String get accountColor => 'Couleur du compte';

  @override
  String get accountIcon => 'Icône du compte';

  @override
  String get myAccounts => 'Mes comptes';

  @override
  String get noAccountsYet => 'Aucun compte';

  @override
  String get noAccountsSubtitle =>
      'Créez votre premier compte pour commencer le suivi';

  @override
  String get transferHistory => 'Historique des virements';

  @override
  String get newTransfer => 'Nouveau virement';

  @override
  String get editTransfer => 'Modifier le virement';

  @override
  String get addTransfer => 'Ajouter le virement';

  @override
  String get transferAdded => 'Virement ajouté';

  @override
  String get transferUpdated => 'Virement modifié';

  @override
  String get transferFrom => 'Depuis le compte';

  @override
  String get transferTo => 'Vers le compte';

  @override
  String get noTransfersYet => 'Aucun virement';

  @override
  String get noTransfersSubtitle => 'Vous n\'avez encore fait aucun virement.';

  @override
  String get deleteTransfer => 'Supprimer le virement';

  @override
  String get deleteTransferMessage =>
      'L\'argent sera remis sur les deux comptes. Cette action est irréversible.';

  @override
  String get from => 'De';

  @override
  String get to => 'Vers';

  @override
  String get received => 'Reçu';

  @override
  String get categoryAdded => 'Catégorie ajoutée';

  @override
  String get categoryUpdated => 'Catégorie modifiée';

  @override
  String get editCategory => 'Modifier la catégorie';

  @override
  String get createCategory => 'Nouvelle catégorie';

  @override
  String get deleteCategory => 'Supprimer la catégorie';

  @override
  String deleteCategoryMessage(String name) {
    return 'Supprimer $name ?';
  }

  @override
  String get categoryName => 'Nom de la catégorie';

  @override
  String get categoryIcon => 'Icône de la catégorie';

  @override
  String get categoryColor => 'Couleur de la catégorie';

  @override
  String get searchCategories => 'Rechercher une catégorie';

  @override
  String get noCategoriesMatch =>
      'Aucune catégorie ne correspond à votre recherche';

  @override
  String get selectCategoryColor => 'Choisir la couleur';

  @override
  String get selectIcon => 'Choisir une icône';

  @override
  String get currencyDefault => 'Devise par défaut';

  @override
  String get currencyTransaction => 'Devise de la transaction';

  @override
  String get currencyAccount => 'Devise du compte';

  @override
  String get currencyBudget => 'Devise du budget';

  @override
  String get selectDefaultCurrency => 'Choisir la devise par défaut';

  @override
  String get searchCurrency => 'Rechercher une devise';

  @override
  String get noCurrenciesFound => 'Aucune devise trouvée';

  @override
  String get reminderAdded => 'Rappel ajouté';

  @override
  String get reminderUpdated => 'Rappel modifié';

  @override
  String get newReminder => 'Nouveau rappel';

  @override
  String get editReminder => 'Modifier le rappel';

  @override
  String get reminderName => 'Nom du rappel';

  @override
  String get reminderNameHint => 'ex. Noter mes dépenses du jour';

  @override
  String get reminderFrequency => 'Fréquence';

  @override
  String get dateAndTime => 'Date et heure';

  @override
  String get noRemindersYet => 'Aucun rappel';

  @override
  String get noRemindersSubtitle =>
      'Touchez « Nouveau rappel » pour créer votre premier rappel';

  @override
  String get reminderExpired => 'Rappel expiré';

  @override
  String get reminderExpiredMessage =>
      'Ce rappel est dans le passé.\nVoulez-vous le modifier ?';

  @override
  String get selectADate => 'Choisir une date';

  @override
  String get selectATime => 'Choisir une heure';

  @override
  String get frequencyOnce => 'Une fois';

  @override
  String get frequencyDaily => 'Chaque jour';

  @override
  String get frequencyWeekly => 'Chaque semaine';

  @override
  String get frequencyMonthly => 'Chaque mois';

  @override
  String get errorReminderNameRequired => 'Veuillez donner un nom au rappel';

  @override
  String get fullName => 'Nom complet';

  @override
  String get enterFullName => 'Saisissez votre nom complet';

  @override
  String get enterNameError => 'Veuillez saisir votre nom';

  @override
  String get changePhoto => 'Changer la photo';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get chooseFromGallery => 'Choisir dans la galerie';

  @override
  String get removePhoto => 'Supprimer la photo';

  @override
  String get editName => 'Modifier le nom';

  @override
  String get nameUpdated => 'Nom modifié';

  @override
  String get photoUpdated => 'Photo de profil mise à jour';

  @override
  String get photoRemoved => 'Photo de profil supprimée';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get resetPasswordTitle => 'Réinitialiser le mot de passe';

  @override
  String get resetPasswordText =>
      'Saisissez votre e-mail : nous vous enverrons un lien pour choisir un nouveau mot de passe.';

  @override
  String get sendResetLink => 'Envoyer le lien';

  @override
  String resetLinkSent(String email) {
    return 'Si un compte existe pour $email, un lien de réinitialisation vient d\'être envoyé. Vérifiez votre boîte de réception et vos spams.';
  }

  @override
  String get ok => 'OK';

  @override
  String get accountSection => 'Compte';

  @override
  String get deleteMyAccount => 'Supprimer mon compte';

  @override
  String get deleteAccountWarning =>
      'Cette action supprime définitivement votre compte et toutes vos données — comptes, transactions, budgets, rappels, photos — sur ce téléphone et dans le cloud. Elle est irréversible.';

  @override
  String get confirmWithPassword => 'Mot de passe';

  @override
  String get deleteForever => 'Supprimer définitivement';

  @override
  String get accountDeleted => 'Votre compte a été supprimé';

  @override
  String get verifyEmailTitle => 'Vérifiez votre e-mail';

  @override
  String verifyEmailMessage(String email) {
    return 'Nous avons envoyé un lien de confirmation à $email. Ouvrez-le, puis revenez ici.';
  }

  @override
  String get verifyEmailSpamHint => 'Rien reçu ? Regardez dans vos spams.';

  @override
  String get verifyEmailDone => 'J\'ai vérifié';

  @override
  String get verifyEmailResend => 'Renvoyer l\'e-mail';

  @override
  String verifyEmailResendIn(int seconds) {
    return 'Renvoyer dans $seconds s';
  }

  @override
  String verifyEmailSent(String email) {
    return 'E-mail envoyé à $email.';
  }

  @override
  String get verifyEmailNotYet =>
      'Votre adresse n\'est pas encore vérifiée. Ouvrez le lien reçu par e-mail.';

  @override
  String get verifyEmailOtherAddress => 'Utiliser une autre adresse';

  @override
  String get repeat => 'Répéter';

  @override
  String get frequencyYearly => 'Chaque année';

  @override
  String get repeatHint =>
      'Les prochaines seront ajoutées automatiquement à leur date.';

  @override
  String get recurringTitle => 'Transactions récurrentes';

  @override
  String get noRecurringYet => 'Aucune transaction récurrente';

  @override
  String get noRecurringSubtitle =>
      'En ajoutant une transaction, choisissez « Répéter » : loyer, salaire, abonnements…';

  @override
  String everyDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tous les $count jours',
      one: 'Tous les jours',
    );
    return '$_temp0';
  }

  @override
  String everyWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Toutes les $count semaines',
      one: 'Toutes les semaines',
    );
    return '$_temp0';
  }

  @override
  String everyMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tous les $count mois',
      one: 'Tous les mois',
    );
    return '$_temp0';
  }

  @override
  String everyYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tous les $count ans',
      one: 'Tous les ans',
    );
    return '$_temp0';
  }

  @override
  String nextOn(String date) {
    return 'Prochaine : $date';
  }

  @override
  String untilDate(String date) {
    return 'Jusqu\'au $date';
  }

  @override
  String get seriesEnded => 'Terminée';

  @override
  String get seriesPaused => 'En pause';

  @override
  String get editRecurring => 'Transaction récurrente';

  @override
  String get frequency => 'Fréquence';

  @override
  String get endDate => 'Date de fin';

  @override
  String get noEndDate => 'Sans fin';

  @override
  String get activeSeries => 'Active';

  @override
  String get stopSeries => 'Arrêter la série';

  @override
  String get stopSeriesMessage =>
      'Les prochaines échéances ne seront pas créées. Les transactions déjà enregistrées sont conservées.';

  @override
  String get recurringSaved => 'Série modifiée';

  @override
  String get recurringFutureOnly =>
      'Les modifications s\'appliquent aux prochaines échéances uniquement.';

  @override
  String get recurringBadge => 'Récurrente';

  @override
  String get export => 'Exporter';

  @override
  String get exportEmpty => 'Rien à exporter';

  @override
  String get exportSubject => 'Transactions Matumizi';

  @override
  String get originalAmount => 'Montant d\'origine';

  @override
  String get originalCurrency => 'Devise d\'origine';

  @override
  String get exportFailed => 'L\'export a échoué. Veuillez réessayer.';

  @override
  String averageSpending(String amount) {
    return 'Dépenses moyennes : $amount/mois';
  }

  @override
  String keptShare(String percent) {
    return 'Vous avez gardé $percent de vos revenus';
  }

  @override
  String overspent(String amount) {
    return 'Vous avez dépensé $amount de plus que vos revenus';
  }

  @override
  String get goalsTab => 'Objectifs';

  @override
  String get walletTitle => 'Portefeuille';

  @override
  String get profileTitle => 'Profil';

  @override
  String get noGoalsYet => 'Aucun objectif d\'épargne';

  @override
  String get noGoalsSubtitle =>
      'Vacances, nouveau téléphone, épargne de précaution : fixez un montant et suivez votre progression.';

  @override
  String get createAGoal => 'Créer un objectif';

  @override
  String get newGoal => 'Nouvel objectif';

  @override
  String get editGoal => 'Modifier l\'objectif';

  @override
  String get goalNameHint => 'ex. Vacances, Nouvel ordinateur';

  @override
  String get goalTarget => 'Montant visé';

  @override
  String get deadline => 'Échéance';

  @override
  String get noDeadline => 'Sans échéance';

  @override
  String get color => 'Couleur';

  @override
  String get goalReached => 'Objectif atteint';

  @override
  String get goalOverdue => 'Échéance dépassée';

  @override
  String goalMonthly(String amount, String date) {
    return 'Épargnez $amount/mois jusqu\'au $date';
  }

  @override
  String goalLeft(String amount) {
    return 'Encore $amount';
  }

  @override
  String get addMoney => 'Ajouter';

  @override
  String get withdraw => 'Retirer';

  @override
  String get history => 'Historique';

  @override
  String get noContributions => 'Aucun versement pour l\'instant';

  @override
  String get goalVirtualHint =>
      'L\'argent mis de côté ici ne modifie pas le solde de vos comptes.';

  @override
  String get deleteGoal => 'Supprimer l\'objectif';

  @override
  String deleteGoalMessage(String name) {
    return 'Supprimer « $name » et son historique ?';
  }

  @override
  String get goalSaved => 'Objectif enregistré';

  @override
  String get currencyGoal => 'Devise de l\'objectif';

  @override
  String get errorWithdrawTooMuch =>
      'Vous ne pouvez pas retirer plus que le montant épargné';

  @override
  String get security => 'Sécurité';

  @override
  String get appLock => 'Verrouillage de l\'app';

  @override
  String get changePin => 'Modifier le code PIN';

  @override
  String get unlockWithBiometrics => 'Déverrouiller par empreinte ou visage';

  @override
  String get lockAfter => 'Verrouiller après';

  @override
  String get lockImmediately => 'Immédiatement';

  @override
  String get lockAfterOneMinute => '1 minute';

  @override
  String get lockAfterFiveMinutes => '5 minutes';

  @override
  String get enterPin => 'Saisissez votre code PIN';

  @override
  String get enterCurrentPin => 'Saisissez votre code PIN actuel';

  @override
  String get chooseNewPin => 'Choisissez un code PIN à 4 chiffres';

  @override
  String get confirmNewPin => 'Saisissez-le à nouveau';

  @override
  String get pinsDontMatch => 'Les codes ne correspondent pas. Réessayez.';

  @override
  String get wrongPin => 'Code PIN incorrect';

  @override
  String tryAgainIn(int seconds) {
    return 'Trop de tentatives. Réessayez dans $seconds s';
  }

  @override
  String get forgotPin => 'Code PIN oublié ?';

  @override
  String get forgotPinMessage =>
      'Pour votre sécurité, la session va être fermée. Reconnectez-vous avec votre mot de passe : vos données sont conservées et le verrouillage est désactivé.';

  @override
  String get unlockReason => 'Déverrouiller Matumizi';

  @override
  String get useBiometrics => 'Utiliser l\'empreinte ou le visage';

  @override
  String get appLockOn => 'Verrouillage activé';

  @override
  String get appLockOff => 'Verrouillage désactivé';

  @override
  String get pinChanged => 'Code PIN modifié';

  @override
  String get pinBackspace => 'Effacer';

  @override
  String pinProgress(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chiffres sur $total saisis',
      one: '1 chiffre sur $total saisi',
      zero: 'Aucun chiffre saisi',
    );
    return '$_temp0';
  }

  @override
  String get accountsSwapped => 'Comptes inversés';

  @override
  String get debtsTitle => 'Dettes et prêts';

  @override
  String get debtsLent => 'On me doit';

  @override
  String get debtsBorrowed => 'Je dois';

  @override
  String get newDebt => 'Nouvelle dette';

  @override
  String get editDebt => 'Modifier la dette';

  @override
  String get debtDirectionLent => 'J\'ai prêté';

  @override
  String get debtDirectionBorrowed => 'J\'ai emprunté';

  @override
  String get debtPerson => 'Personne';

  @override
  String get debtPersonHint => 'ex. Marie, mon frère';

  @override
  String get debtDueDate => 'À rembourser avant le';

  @override
  String get debtVirtualHint =>
      'Un aide-mémoire de qui doit quoi : le solde de vos comptes ne change pas.';

  @override
  String get noDebtsLent => 'Personne ne vous doit d\'argent';

  @override
  String get noDebtsBorrowed => 'Vous ne devez rien à personne';

  @override
  String get noDebtsSubtitle =>
      'Notez l\'argent prêté ou emprunté, puis les remboursements au fur et à mesure.';

  @override
  String debtOwesYou(String person) {
    return '$person vous doit';
  }

  @override
  String debtYouOwe(String person) {
    return 'Vous devez à $person';
  }

  @override
  String debtRemainingOf(String remaining, String total) {
    return 'Reste $remaining sur $total';
  }

  @override
  String get debtSettled => 'Remboursé';

  @override
  String debtDueOn(String date) {
    return 'À rembourser avant le $date';
  }

  @override
  String debtOverdueSince(String date) {
    return 'En retard depuis le $date';
  }

  @override
  String debtLentOn(String date) {
    return 'Prêté le $date';
  }

  @override
  String debtBorrowedOn(String date) {
    return 'Emprunté le $date';
  }

  @override
  String get recordRepayment => 'Enregistrer un remboursement';

  @override
  String get settleDebt => 'Marquer comme remboursé';

  @override
  String get repayments => 'Remboursements';

  @override
  String get noRepayments => 'Aucun remboursement pour l\'instant';

  @override
  String get deleteDebt => 'Supprimer cette dette';

  @override
  String deleteDebtMessage(String person) {
    return 'Cette dette avec $person et ses remboursements seront supprimés.';
  }

  @override
  String get debtSaved => 'Dette enregistrée';

  @override
  String get errorRepayTooMuch => 'C\'est plus que ce qui reste à rembourser';

  @override
  String get currencyDebt => 'Devise de la dette';

  @override
  String get subscriptionsTitle => 'Abonnements et factures';

  @override
  String get subscriptionsPerMonth => 'Par mois';

  @override
  String subscriptionsPerYear(String amount) {
    return '$amount par an';
  }

  @override
  String subscriptionsActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abonnements actifs',
      one: '1 abonnement actif',
    );
    return '$_temp0';
  }

  @override
  String subscriptionsNotCounted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count abonnements dans d\'autres devises ne sont pas comptés (pas de taux de change)',
      one:
          '1 abonnement dans une autre devise n\'est pas compté (pas de taux de change)',
    );
    return '$_temp0';
  }

  @override
  String get noSubscriptions => 'Aucun abonnement';

  @override
  String get noSubscriptionsSubtitle =>
      'Ajoutez Netflix, votre forfait ou votre loyer comme dépense mensuelle : vous verrez ici ce qu\'ils vous coûtent et la date du prochain prélèvement.';

  @override
  String get addSubscription => 'Ajouter un abonnement';

  @override
  String get chargeToday => 'Aujourd\'hui';

  @override
  String get chargeTomorrow => 'Demain';

  @override
  String chargeInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Dans $days jours',
      one: 'Dans 1 jour',
    );
    return '$_temp0';
  }

  @override
  String perMonthApprox(String amount) {
    return '≈ $amount/mois';
  }

  @override
  String get subscriptionsPaused => 'En pause';

  @override
  String get paymentReminders => 'Rappels d\'abonnements et de dettes';

  @override
  String subscriptionReminderTitle(String name) {
    return '$name demain';
  }

  @override
  String subscriptionReminderBody(String amount) {
    return '$amount seront prélevés demain.';
  }

  @override
  String get debtDueReminderTitle => 'Remboursement prévu aujourd\'hui';

  @override
  String debtDueLentBody(String person, String amount) {
    return '$person doit vous rembourser $amount aujourd\'hui.';
  }

  @override
  String debtDueBorrowedBody(String person, String amount) {
    return 'Vous devez rembourser $amount à $person aujourd\'hui.';
  }

  @override
  String get channelPaymentReminders => 'Abonnements et dettes';

  @override
  String get channelPaymentRemindersDescription =>
      'La veille d\'un prélèvement et le jour d\'échéance d\'une dette';

  @override
  String widgetMonthExpenses(String amount) {
    return 'Dépensé ce mois-ci : $amount';
  }

  @override
  String get widgetSignedOut => 'Ouvrez l\'app pour vous connecter';

  @override
  String get widgetHidden => 'Masqué tant que le verrouillage est activé';

  @override
  String get widgetAdd => 'Ajouter une transaction';

  @override
  String get transactionDetails => 'Détails de la transaction';

  @override
  String get expenseLabel => 'Dépense';

  @override
  String get incomeLabel => 'Revenu';

  @override
  String get fromRecurring => 'Ajoutée par une transaction récurrente';

  @override
  String get photos => 'Photos';

  @override
  String get photoMissing => 'Photo indisponible';

  @override
  String get photoLoading => 'Chargement de la photo';

  @override
  String get offlineBadge => 'Hors ligne';

  @override
  String get emptyDetailPane =>
      'Choisissez un élément à gauche pour l\'afficher ici.';

  @override
  String get syncProblem =>
      'Problème de synchronisation : certaines modifications n\'ont peut-être pas été enregistrées en ligne. Si le problème persiste, écrivez-nous depuis Profil > À propos.';

  @override
  String get offlineExplained =>
      'Hors ligne. Vos modifications sont enregistrées sur ce téléphone et seront synchronisées au retour du réseau.';

  @override
  String photoCounter(int index, int total) {
    return '$index sur $total';
  }

  @override
  String get close => 'Fermer';

  @override
  String helloName(String name) {
    return 'Bonjour, $name';
  }

  @override
  String get hello => 'Bonjour';

  @override
  String get hideBalance => 'Masquer les montants';

  @override
  String get showBalance => 'Afficher les montants';

  @override
  String get quickTransfer => 'Virement';

  @override
  String get glanceNextCharge => 'Prochain prélèvement';

  @override
  String get glanceGoal => 'Objectif d\'épargne';

  @override
  String get glanceToReceive => 'À recevoir';

  @override
  String get glanceToPay => 'À rembourser';

  @override
  String glanceBudgetsOk(int ok, int total) {
    return '$ok sur $total respectés';
  }

  @override
  String get glanceStartBudget =>
      'Créez un budget pour garder vos dépenses en main';

  @override
  String accountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comptes',
      one: '1 compte',
    );
    return '$_temp0';
  }

  @override
  String get defaultBadge => 'Par défaut';

  @override
  String get logoutTitle => 'Se déconnecter';

  @override
  String get logoutConfirm => 'Voulez-vous vraiment vous déconnecter ?';

  @override
  String get appearance => 'Apparence';

  @override
  String get currency => 'Devise';

  @override
  String get notifications => 'Notifications';

  @override
  String get budgetAlerts => 'Alertes de budget';

  @override
  String get weeklyRecap => 'Récap hebdo (dim. 19 h)';

  @override
  String get exchangeRatesAttribution =>
      'Taux de change fournis par ExchangeRate-API\nwww.exchangerate-api.com';

  @override
  String get theme => 'Thème';

  @override
  String get themeSystem => 'Selon le système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get language => 'Langue';

  @override
  String get languageSystem => 'Langue du système';

  @override
  String get categoryFood => 'Alimentation';

  @override
  String get categoryGroceries => 'Courses';

  @override
  String get categoryCoffee => 'Café';

  @override
  String get categorySoftDrink => 'Boissons';

  @override
  String get categoryTransport => 'Transport';

  @override
  String get categoryBike => 'Vélo';

  @override
  String get categoryBeautyNails => 'Beauté et ongles';

  @override
  String get categoryBeautySalon => 'Salon de beauté';

  @override
  String get categoryHealthcare => 'Santé';

  @override
  String get categoryMedical => 'Médical';

  @override
  String get categoryFitness => 'Sport';

  @override
  String get categoryEntertainment => 'Loisirs';

  @override
  String get categoryStreaming => 'Streaming';

  @override
  String get categoryEducation => 'Éducation';

  @override
  String get categoryBooks => 'Livres';

  @override
  String get categoryKitchen => 'Cuisine';

  @override
  String get categoryCakeSweets => 'Gâteaux et douceurs';

  @override
  String get categoryWaterBill => 'Facture d\'eau';

  @override
  String get categoryPhoneBill => 'Facture de téléphone';

  @override
  String get categoryHouseRent => 'Loyer';

  @override
  String get categoryFreelancing => 'Freelance';

  @override
  String get categoryBusiness => 'Entreprise';

  @override
  String get categoryInvestment => 'Investissements';

  @override
  String get categorySalary => 'Salaire';

  @override
  String get homeMonthlyBudget => 'Budget du mois';

  @override
  String get homeStartGoal => 'Fixez un objectif et suivez votre épargne';

  @override
  String homeBudgetSpentOf(String spent, String total) {
    return '$spent dépensés sur $total';
  }

  @override
  String get overviewDisplay => 'Affichage';

  @override
  String get overviewFilterCharts => 'Filtrer les graphiques';

  @override
  String get overviewPeriod => 'Période';

  @override
  String periodMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mois',
      one: '1 mois',
    );
    return '$_temp0';
  }

  @override
  String get chartType => 'Type de graphique';

  @override
  String get chartBars => 'Barres';

  @override
  String get chartLines => 'Courbes';

  @override
  String get noIncomeInPeriod => 'Aucun revenu sur cette période';

  @override
  String get noExpensesInPeriod => 'Aucune dépense sur cette période';

  @override
  String get chartPie => 'Camembert';

  @override
  String get overviewDisplayHint =>
      'Choisissez la période et la façon de voir votre graphique';

  @override
  String get chartNet => 'Solde';

  @override
  String budgetCurrentPeriod(String range) {
    return 'Période en cours : $range';
  }

  @override
  String get allExpensesHint => 'Chaque dépense compte dans ce budget';

  @override
  String get budgetOrPickCategories => 'Ou seulement certaines catégories';

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sélectionnées',
      one: '1 sélectionnée',
    );
    return '$_temp0';
  }

  @override
  String get noDeadlineHint => 'Épargnez à votre rythme';

  @override
  String yearsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans',
      one: '1 an',
    );
    return '$_temp0';
  }

  @override
  String get deadlineNone => 'Aucune';

  @override
  String deadlineOn(String date) {
    return 'Échéance : $date';
  }

  @override
  String get repeatOff => 'Une seule fois';

  @override
  String get byCategory => 'Par catégorie';

  @override
  String get profileMoneySection => 'Mon argent';

  @override
  String get profileAppSection => 'Application';

  @override
  String get accountsActionTransfer => 'Virement';

  @override
  String get accountsActionHistory => 'Historique';

  @override
  String get accountsActionAdd => 'Ajouter';

  @override
  String get accountsBreakdown => 'Répartition';

  @override
  String transfersThisMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count virements ce mois-ci',
      one: '1 virement ce mois-ci',
      zero: 'Aucun virement ce mois-ci',
    );
    return '$_temp0';
  }

  @override
  String transfersTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count virements au total',
      one: '1 virement au total',
    );
    return '$_temp0';
  }

  @override
  String get transfersFrequentRoute => 'Le plus fréquent';

  @override
  String get goalDeposit => 'Argent ajouté';

  @override
  String get goalWithdrawal => 'Retrait';

  @override
  String get repaymentLabel => 'Remboursement';

  @override
  String get authSignInHint =>
      'Bon retour ! Connectez-vous pour retrouver vos comptes.';

  @override
  String get authSignUpHint =>
      'Quelques secondes pour reprendre le contrôle de votre argent.';

  @override
  String get swapAccounts => 'Inverser les comptes';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String get previousPeriod => 'Période précédente';

  @override
  String get nextPeriod => 'Période suivante';

  @override
  String get repeatMoreOften => 'Plus souvent';

  @override
  String get repeatLessOften => 'Moins souvent';

  @override
  String ratesFrom(String date) {
    return 'Taux du $date (hors ligne)';
  }

  @override
  String get aboutTitle => 'À propos';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get termsOfUse => 'Conditions d\'utilisation';

  @override
  String get contactSupport => 'Contacter le support';

  @override
  String get licenses => 'Licences';

  @override
  String get notificationsOff =>
      'Les notifications de Matumizi sont désactivées : les rappels et les alertes ne s\'afficheront pas.';

  @override
  String get notificationsTurnOn => 'Activer';

  @override
  String get exportMyData => 'Exporter mes données';

  @override
  String get restoreFromExport => 'Restaurer depuis un export';

  @override
  String get restoreConfirmTitle => 'Restaurer ces données ?';

  @override
  String restoreSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments manquants seront rajoutés.',
      one: '1 élément manquant sera rajouté.',
    );
    return '$_temp0';
  }

  @override
  String get restoreKeepsExisting =>
      'Ce qui est déjà dans l\'app reste tel quel : rien n\'est remplacé ni supprimé.';

  @override
  String restoreUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments du fichier sont illisibles et seront ignorés.',
      one: '1 élément du fichier est illisible et sera ignoré.',
    );
    return '$_temp0';
  }

  @override
  String get restoreConfirm => 'Restaurer';

  @override
  String restoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments restaurés.',
      one: '1 élément restauré.',
      zero: 'Vos réglages ont été restaurés.',
    );
    return '$_temp0';
  }

  @override
  String get restoreNothingMissing =>
      'Rien à restaurer : tout ce que contient ce fichier est déjà dans l\'app.';

  @override
  String get restoreNotAnExport => 'Ce fichier n\'est pas un export Matumizi.';

  @override
  String get restoreNewerVersion =>
      'Cet export vient d\'une version plus récente de Matumizi. Mettez l\'app à jour, puis réessayez.';

  @override
  String get restoreFailed => 'La restauration a échoué. Réessayez.';

  @override
  String get rateApp => 'Noter l\'app';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String supportEmailSubject(String version) {
    return 'Matumizi $version';
  }

  @override
  String ratesCredit(String source) {
    return 'Taux de change : $source';
  }

  @override
  String get linkOpenFailed => 'Impossible d\'ouvrir le lien.';

  @override
  String noMailApp(String email) {
    return 'Aucune application d\'e-mail trouvée. Écrivez-nous à $email.';
  }

  @override
  String legalNotice(String terms, String privacy) {
    return 'En continuant, vous acceptez les $terms et la $privacy.';
  }

  @override
  String get legalNoticeTerms => 'conditions d\'utilisation';

  @override
  String get legalNoticePrivacy => 'politique de confidentialité';

  @override
  String get privacySection => 'Confidentialité';

  @override
  String get usageStatistics => 'Partager des statistiques anonymes';

  @override
  String get usageStatisticsHint =>
      'Sans montants ni données personnelles. Nous aide à améliorer Matumizi.';
}
