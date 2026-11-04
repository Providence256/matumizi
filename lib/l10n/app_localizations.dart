import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Expense Tracker'**
  String get appTitle;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get seeAll;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @comment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get comment;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @incomes.
  ///
  /// In en, this message translates to:
  /// **'Incomes'**
  String get incomes;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @allExpenses.
  ///
  /// In en, this message translates to:
  /// **'All expenses'**
  String get allExpenses;

  /// No description provided for @deletedAccount.
  ///
  /// In en, this message translates to:
  /// **'Deleted account'**
  String get deletedAccount;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @selectAccount.
  ///
  /// In en, this message translates to:
  /// **'Select Account'**
  String get selectAccount;

  /// No description provided for @selectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Category'**
  String get selectCategory;

  /// No description provided for @addNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add a note…'**
  String get addNoteHint;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @overviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overviewTitle;

  /// No description provided for @budgetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get budgetsTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @accountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accountsTitle;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersTitle;

  /// No description provided for @transactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactionsTitle;

  /// No description provided for @transfersTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfers'**
  String get transfersTitle;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorAmountMin.
  ///
  /// In en, this message translates to:
  /// **'Amount must be at least 0.01'**
  String get errorAmountMin;

  /// No description provided for @errorAmountMax.
  ///
  /// In en, this message translates to:
  /// **'Amount cannot exceed 100,000,000'**
  String get errorAmountMax;

  /// No description provided for @errorBalanceNegative.
  ///
  /// In en, this message translates to:
  /// **'The balance cannot be negative'**
  String get errorBalanceNegative;

  /// No description provided for @errorAccountRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select an account'**
  String get errorAccountRequired;

  /// No description provided for @errorCategoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a category'**
  String get errorCategoryRequired;

  /// No description provided for @errorDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a date'**
  String get errorDateRequired;

  /// No description provided for @errorTimeRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a time'**
  String get errorTimeRequired;

  /// No description provided for @errorReferenceAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the amount in the account\'s currency'**
  String get errorReferenceAmountRequired;

  /// No description provided for @errorNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name'**
  String get errorNameRequired;

  /// No description provided for @errorBudgetNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please give the budget a name'**
  String get errorBudgetNameRequired;

  /// No description provided for @errorIconRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select an icon'**
  String get errorIconRequired;

  /// No description provided for @errorColorRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a color'**
  String get errorColorRequired;

  /// No description provided for @errorCurrencyRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a currency'**
  String get errorCurrencyRequired;

  /// No description provided for @errorSameAccounts.
  ///
  /// In en, this message translates to:
  /// **'Please select two different accounts'**
  String get errorSameAccounts;

  /// No description provided for @errorConvertedAmountMin.
  ///
  /// In en, this message translates to:
  /// **'Converted amount must be at least 0.01'**
  String get errorConvertedAmountMin;

  /// No description provided for @errorCommentRequired.
  ///
  /// In en, this message translates to:
  /// **'Please add a comment'**
  String get errorCommentRequired;

  /// No description provided for @errorInsufficientBalance.
  ///
  /// In en, this message translates to:
  /// **'Insufficient balance'**
  String get errorInsufficientBalance;

  /// No description provided for @errorAccountNotFound.
  ///
  /// In en, this message translates to:
  /// **'Account not found'**
  String get errorAccountNotFound;

  /// No description provided for @errorTransactionNotFound.
  ///
  /// In en, this message translates to:
  /// **'This transaction no longer exists'**
  String get errorTransactionNotFound;

  /// No description provided for @errorCategoryInUse.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This category is used by 1 transaction and cannot be deleted.} other{This category is used by {count} transactions and cannot be deleted.}}'**
  String errorCategoryInUse(int count);

  /// No description provided for @errorCouldNotCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Could not create the account: {error}'**
  String errorCouldNotCreateAccount(String error);

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account already exists with this email. Sign in instead.'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'This email address is not valid.'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak: use at least 6 characters.'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get authErrorUserDisabled;

  /// No description provided for @authErrorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please try again later.'**
  String get authErrorTooManyRequests;

  /// No description provided for @authErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get authErrorNetwork;

  /// No description provided for @authErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed. Please try again.'**
  String get authErrorGeneric;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get enterEmail;

  /// No description provided for @enterEmailError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get enterEmailError;

  /// No description provided for @invalidEmailError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get invalidEmailError;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterPassword;

  /// No description provided for @enterPasswordError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get enterPasswordError;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordTooShort;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get haveAccount;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Create one'**
  String get noAccount;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get or;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Track Your Expenses'**
  String get onboardingTitle1;

  /// No description provided for @onboardingText1.
  ///
  /// In en, this message translates to:
  /// **'Keep track of your spending and stay on budget with ease'**
  String get onboardingText1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Set Your Budget'**
  String get onboardingTitle2;

  /// No description provided for @onboardingText2.
  ///
  /// In en, this message translates to:
  /// **'Create budgets for different categories and monitor your progress'**
  String get onboardingText2;

  /// No description provided for @letsStart.
  ///
  /// In en, this message translates to:
  /// **'Let\'s start'**
  String get letsStart;

  /// No description provided for @chooseDefaultCurrency.
  ///
  /// In en, this message translates to:
  /// **'Choose your default currency'**
  String get chooseDefaultCurrency;

  /// No description provided for @mainAccount.
  ///
  /// In en, this message translates to:
  /// **'Main Account'**
  String get mainAccount;

  /// No description provided for @enterMainBalance.
  ///
  /// In en, this message translates to:
  /// **'Enter main account balance'**
  String get enterMainBalance;

  /// No description provided for @addMoreAccountsLater.
  ///
  /// In en, this message translates to:
  /// **'You can add more accounts in the Accounts section'**
  String get addMoreAccountsLater;

  /// No description provided for @totalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total Balance'**
  String get totalBalance;

  /// No description provided for @noTransactionYet.
  ///
  /// In en, this message translates to:
  /// **'No transaction yet. Tap \'+\' to add one'**
  String get noTransactionYet;

  /// No description provided for @deleteTransaction.
  ///
  /// In en, this message translates to:
  /// **'Delete Transaction'**
  String get deleteTransaction;

  /// No description provided for @deleteTransactionMessage.
  ///
  /// In en, this message translates to:
  /// **'The amount will be given back to the account balance. This cannot be undone.'**
  String get deleteTransactionMessage;

  /// No description provided for @transactionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted'**
  String get transactionDeleted;

  /// No description provided for @transactionUpdated.
  ///
  /// In en, this message translates to:
  /// **'Transaction updated'**
  String get transactionUpdated;

  /// No description provided for @transactionSaved.
  ///
  /// In en, this message translates to:
  /// **'Transaction saved'**
  String get transactionSaved;

  /// No description provided for @editTransaction.
  ///
  /// In en, this message translates to:
  /// **'Edit Transaction'**
  String get editTransaction;

  /// No description provided for @addTransaction.
  ///
  /// In en, this message translates to:
  /// **'Add Transaction'**
  String get addTransaction;

  /// No description provided for @saveTransaction.
  ///
  /// In en, this message translates to:
  /// **'Save Transaction'**
  String get saveTransaction;

  /// No description provided for @transactionType.
  ///
  /// In en, this message translates to:
  /// **'Transaction type'**
  String get transactionType;

  /// No description provided for @typeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get typeExpense;

  /// No description provided for @typeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get typeIncome;

  /// No description provided for @commentOptional.
  ///
  /// In en, this message translates to:
  /// **'Comment (Optional)'**
  String get commentOptional;

  /// No description provided for @attachmentsOptional.
  ///
  /// In en, this message translates to:
  /// **'Attachments (Optional)'**
  String get attachmentsOptional;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @searchTransactionsHint.
  ///
  /// In en, this message translates to:
  /// **'Search a note, category or amount'**
  String get searchTransactionsHint;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @filterAllTypes.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get filterAllTypes;

  /// No description provided for @filterType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get filterType;

  /// No description provided for @filterPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get filterPeriod;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @periodAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get periodAllTime;

  /// No description provided for @periodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get periodThisMonth;

  /// No description provided for @periodLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get periodLastMonth;

  /// No description provided for @periodLast3Months.
  ///
  /// In en, this message translates to:
  /// **'Last 3 months'**
  String get periodLast3Months;

  /// No description provided for @periodThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get periodThisYear;

  /// No description provided for @periodCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom range'**
  String get periodCustom;

  /// No description provided for @periodCustomOption.
  ///
  /// In en, this message translates to:
  /// **'Custom range…'**
  String get periodCustomOption;

  /// No description provided for @transactionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction} other{{count} transactions}}'**
  String transactionCount(int count);

  /// No description provided for @notConvertedCount.
  ///
  /// In en, this message translates to:
  /// **'({count} not converted)'**
  String notConvertedCount(int count);

  /// No description provided for @noTransactionsMatch.
  ///
  /// In en, this message translates to:
  /// **'No transactions match your search'**
  String get noTransactionsMatch;

  /// No description provided for @noTransactionsYet.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get noTransactionsYet;

  /// No description provided for @overviewTotalIncome.
  ///
  /// In en, this message translates to:
  /// **'Total Income'**
  String get overviewTotalIncome;

  /// No description provided for @overviewTotalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total Expenses'**
  String get overviewTotalExpenses;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @transactionsNotCounted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction in another currency is not counted: exchange rates are unavailable offline.} other{{count} transactions in another currency are not counted: exchange rates are unavailable offline.}}'**
  String transactionsNotCounted(int count);

  /// No description provided for @noIncomeThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No income this month'**
  String get noIncomeThisMonth;

  /// No description provided for @noExpensesThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No expenses this month'**
  String get noExpensesThisMonth;

  /// No description provided for @periodDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get periodDaily;

  /// No description provided for @periodWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get periodWeekly;

  /// No description provided for @periodMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get periodMonthly;

  /// No description provided for @periodYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get periodYearly;

  /// No description provided for @periodCurrentDay.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get periodCurrentDay;

  /// No description provided for @periodCurrentWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get periodCurrentWeek;

  /// No description provided for @periodCurrentMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get periodCurrentMonth;

  /// No description provided for @periodCurrentYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get periodCurrentYear;

  /// No description provided for @periodInDay.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get periodInDay;

  /// No description provided for @periodInWeek.
  ///
  /// In en, this message translates to:
  /// **'this week'**
  String get periodInWeek;

  /// No description provided for @periodInMonth.
  ///
  /// In en, this message translates to:
  /// **'this month'**
  String get periodInMonth;

  /// No description provided for @periodInYear.
  ///
  /// In en, this message translates to:
  /// **'this year'**
  String get periodInYear;

  /// No description provided for @newBudget.
  ///
  /// In en, this message translates to:
  /// **'New Budget'**
  String get newBudget;

  /// No description provided for @editBudget.
  ///
  /// In en, this message translates to:
  /// **'Edit Budget'**
  String get editBudget;

  /// No description provided for @createBudget.
  ///
  /// In en, this message translates to:
  /// **'Create Budget'**
  String get createBudget;

  /// No description provided for @createABudget.
  ///
  /// In en, this message translates to:
  /// **'Create a budget'**
  String get createABudget;

  /// No description provided for @deleteBudget.
  ///
  /// In en, this message translates to:
  /// **'Delete Budget'**
  String get deleteBudget;

  /// No description provided for @deleteBudgetMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? Your transactions are not affected.'**
  String deleteBudgetMessage(String name);

  /// No description provided for @budgetCreated.
  ///
  /// In en, this message translates to:
  /// **'Budget created'**
  String get budgetCreated;

  /// No description provided for @budgetUpdated.
  ///
  /// In en, this message translates to:
  /// **'Budget updated'**
  String get budgetUpdated;

  /// No description provided for @budgetNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Groceries, Going out, Monthly spending'**
  String get budgetNameHint;

  /// No description provided for @budgetLimit.
  ///
  /// In en, this message translates to:
  /// **'Limit'**
  String get budgetLimit;

  /// No description provided for @budgetRenews.
  ///
  /// In en, this message translates to:
  /// **'Renews'**
  String get budgetRenews;

  /// No description provided for @budgetCounts.
  ///
  /// In en, this message translates to:
  /// **'Counts'**
  String get budgetCounts;

  /// No description provided for @noBudgetsYet.
  ///
  /// In en, this message translates to:
  /// **'No budgets yet'**
  String get noBudgetsYet;

  /// No description provided for @noBudgetsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set a daily, weekly, monthly or yearly limit and see how much you have left to spend.'**
  String get noBudgetsSubtitle;

  /// No description provided for @countOnTrack.
  ///
  /// In en, this message translates to:
  /// **'{count} on track'**
  String countOnTrack(int count);

  /// No description provided for @countNearLimit.
  ///
  /// In en, this message translates to:
  /// **'{count} near limit'**
  String countNearLimit(int count);

  /// No description provided for @countOverBudget.
  ///
  /// In en, this message translates to:
  /// **'{count} over budget'**
  String countOverBudget(int count);

  /// No description provided for @budgetOfAmount.
  ///
  /// In en, this message translates to:
  /// **'of {amount}'**
  String budgetOfAmount(String amount);

  /// No description provided for @budgetOverBy.
  ///
  /// In en, this message translates to:
  /// **'Over budget by {amount}'**
  String budgetOverBy(String amount);

  /// No description provided for @budgetLeftToday.
  ///
  /// In en, this message translates to:
  /// **'{amount} left today'**
  String budgetLeftToday(String amount);

  /// No description provided for @budgetLeftPerDay.
  ///
  /// In en, this message translates to:
  /// **'{left} left · {perDay}/day for {days} days'**
  String budgetLeftPerDay(String left, String perDay, int days);

  /// No description provided for @budgetExpensesNotCounted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 expense not counted: exchange rates unavailable} other{{count} expenses not counted: exchange rates unavailable}}'**
  String budgetExpensesNotCounted(int count);

  /// No description provided for @budgetExceededTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget exceeded: {name}'**
  String budgetExceededTitle(String name);

  /// No description provided for @budgetAlmostUsedTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget almost used: {name}'**
  String budgetAlmostUsedTitle(String name);

  /// No description provided for @budgetExceededBody.
  ///
  /// In en, this message translates to:
  /// **'You are {over} over your {limit} limit {period}.'**
  String budgetExceededBody(String over, String limit, String period);

  /// No description provided for @budgetAlmostUsedBody.
  ///
  /// In en, this message translates to:
  /// **'You have used {percent}% {period}. {left} left.'**
  String budgetAlmostUsedBody(int percent, String period, String left);

  /// No description provided for @weeklyRecapOver.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Weekly recap: 1 budget over the limit} other{Weekly recap: {count} budgets over the limit}}'**
  String weeklyRecapOver(int count);

  /// No description provided for @weeklyRecapNear.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Weekly recap: 1 budget almost used} other{Weekly recap: {count} budgets almost used}}'**
  String weeklyRecapNear(int count);

  /// No description provided for @weeklyRecapAllOnTrack.
  ///
  /// In en, this message translates to:
  /// **'Weekly recap: all budgets on track'**
  String get weeklyRecapAllOnTrack;

  /// No description provided for @weeklyRecapLine.
  ///
  /// In en, this message translates to:
  /// **'{name}: {spent} of {limit} ({percent}%)'**
  String weeklyRecapLine(String name, String spent, String limit, int percent);

  /// No description provided for @moreCount.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String moreCount(int count);

  /// No description provided for @dailyReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Don\'t forget your expenses'**
  String get dailyReminderTitle;

  /// No description provided for @dailyReminderBody.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t recorded anything today. Take a few seconds to add today\'s expenses.'**
  String get dailyReminderBody;

  /// No description provided for @dailyReminderCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily tracking reminder'**
  String get dailyReminderCardTitle;

  /// No description provided for @dailyReminderCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every day at {time}, only if you haven\'t recorded anything that day'**
  String dailyReminderCardSubtitle(String time);

  /// No description provided for @builtIn.
  ///
  /// In en, this message translates to:
  /// **'Built-in'**
  String get builtIn;

  /// No description provided for @changeTime.
  ///
  /// In en, this message translates to:
  /// **'Change time'**
  String get changeTime;

  /// No description provided for @channelReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get channelReminders;

  /// No description provided for @channelRemindersDescription.
  ///
  /// In en, this message translates to:
  /// **'Your expense reminders'**
  String get channelRemindersDescription;

  /// No description provided for @channelBudgetAlerts.
  ///
  /// In en, this message translates to:
  /// **'Budget alerts'**
  String get channelBudgetAlerts;

  /// No description provided for @channelBudgetAlertsDescription.
  ///
  /// In en, this message translates to:
  /// **'When a budget is almost used or exceeded'**
  String get channelBudgetAlertsDescription;

  /// No description provided for @channelWeeklyRecap.
  ///
  /// In en, this message translates to:
  /// **'Weekly budget recap'**
  String get channelWeeklyRecap;

  /// No description provided for @channelWeeklyRecapDescription.
  ///
  /// In en, this message translates to:
  /// **'Sunday recap of your budgets'**
  String get channelWeeklyRecapDescription;

  /// No description provided for @channelDailyReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily tracking reminder'**
  String get channelDailyReminder;

  /// No description provided for @channelDailyReminderDescription.
  ///
  /// In en, this message translates to:
  /// **'Reminds you to record your expenses when you forget'**
  String get channelDailyReminderDescription;

  /// No description provided for @accountUpdated.
  ///
  /// In en, this message translates to:
  /// **'Account updated successfully'**
  String get accountUpdated;

  /// No description provided for @accountAdded.
  ///
  /// In en, this message translates to:
  /// **'Account added successfully'**
  String get accountAdded;

  /// No description provided for @editAccount.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get editAccount;

  /// No description provided for @addNewAccount.
  ///
  /// In en, this message translates to:
  /// **'Add new account'**
  String get addNewAccount;

  /// No description provided for @addAccount.
  ///
  /// In en, this message translates to:
  /// **'Add Account'**
  String get addAccount;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete {name} and all its transactions? This cannot be undone.'**
  String deleteAccountMessage(String name);

  /// No description provided for @accountName.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get accountName;

  /// No description provided for @accountColor.
  ///
  /// In en, this message translates to:
  /// **'Account Color'**
  String get accountColor;

  /// No description provided for @accountIcon.
  ///
  /// In en, this message translates to:
  /// **'Account Icon'**
  String get accountIcon;

  /// No description provided for @myAccounts.
  ///
  /// In en, this message translates to:
  /// **'My Accounts'**
  String get myAccounts;

  /// No description provided for @noAccountsYet.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet'**
  String get noAccountsYet;

  /// No description provided for @noAccountsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create your first account to start tracking'**
  String get noAccountsSubtitle;

  /// No description provided for @transferHistory.
  ///
  /// In en, this message translates to:
  /// **'Transfer History'**
  String get transferHistory;

  /// No description provided for @newTransfer.
  ///
  /// In en, this message translates to:
  /// **'New Transfer'**
  String get newTransfer;

  /// No description provided for @editTransfer.
  ///
  /// In en, this message translates to:
  /// **'Edit Transfer'**
  String get editTransfer;

  /// No description provided for @addTransfer.
  ///
  /// In en, this message translates to:
  /// **'Add Transfer'**
  String get addTransfer;

  /// No description provided for @transferAdded.
  ///
  /// In en, this message translates to:
  /// **'Transfer added successfully'**
  String get transferAdded;

  /// No description provided for @transferUpdated.
  ///
  /// In en, this message translates to:
  /// **'Transfer updated successfully'**
  String get transferUpdated;

  /// No description provided for @transferFrom.
  ///
  /// In en, this message translates to:
  /// **'Transfer from'**
  String get transferFrom;

  /// No description provided for @transferTo.
  ///
  /// In en, this message translates to:
  /// **'Transfer to'**
  String get transferTo;

  /// No description provided for @noTransfersYet.
  ///
  /// In en, this message translates to:
  /// **'No Transfers Yet'**
  String get noTransfersYet;

  /// No description provided for @noTransfersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You have not made any transfers yet.'**
  String get noTransfersSubtitle;

  /// No description provided for @deleteTransfer.
  ///
  /// In en, this message translates to:
  /// **'Delete Transfer'**
  String get deleteTransfer;

  /// No description provided for @deleteTransferMessage.
  ///
  /// In en, this message translates to:
  /// **'The money will be moved back between the two accounts. This cannot be undone.'**
  String get deleteTransferMessage;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @received.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// No description provided for @categoryAdded.
  ///
  /// In en, this message translates to:
  /// **'Category added successfully'**
  String get categoryAdded;

  /// No description provided for @categoryUpdated.
  ///
  /// In en, this message translates to:
  /// **'Category updated successfully'**
  String get categoryUpdated;

  /// No description provided for @editCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit Category'**
  String get editCategory;

  /// No description provided for @createCategory.
  ///
  /// In en, this message translates to:
  /// **'Create Category'**
  String get createCategory;

  /// No description provided for @deleteCategory.
  ///
  /// In en, this message translates to:
  /// **'Delete Category'**
  String get deleteCategory;

  /// No description provided for @deleteCategoryMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {name}?'**
  String deleteCategoryMessage(String name);

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categoryName;

  /// No description provided for @categoryIcon.
  ///
  /// In en, this message translates to:
  /// **'Category Icon'**
  String get categoryIcon;

  /// No description provided for @categoryColor.
  ///
  /// In en, this message translates to:
  /// **'Category Color'**
  String get categoryColor;

  /// No description provided for @searchCategories.
  ///
  /// In en, this message translates to:
  /// **'Search for categories'**
  String get searchCategories;

  /// No description provided for @selectCategoryColor.
  ///
  /// In en, this message translates to:
  /// **'Select Category Color'**
  String get selectCategoryColor;

  /// No description provided for @selectIcon.
  ///
  /// In en, this message translates to:
  /// **'Select Icon'**
  String get selectIcon;

  /// No description provided for @currencyDefault.
  ///
  /// In en, this message translates to:
  /// **'Default Currency'**
  String get currencyDefault;

  /// No description provided for @currencyTransaction.
  ///
  /// In en, this message translates to:
  /// **'Transaction Currency'**
  String get currencyTransaction;

  /// No description provided for @currencyAccount.
  ///
  /// In en, this message translates to:
  /// **'Account Currency'**
  String get currencyAccount;

  /// No description provided for @currencyBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget Currency'**
  String get currencyBudget;

  /// No description provided for @selectDefaultCurrency.
  ///
  /// In en, this message translates to:
  /// **'Select default currency'**
  String get selectDefaultCurrency;

  /// No description provided for @searchCurrency.
  ///
  /// In en, this message translates to:
  /// **'Search currency'**
  String get searchCurrency;

  /// No description provided for @noCurrenciesFound.
  ///
  /// In en, this message translates to:
  /// **'No currencies found'**
  String get noCurrenciesFound;

  /// No description provided for @reminderAdded.
  ///
  /// In en, this message translates to:
  /// **'Reminder added successfully'**
  String get reminderAdded;

  /// No description provided for @reminderUpdated.
  ///
  /// In en, this message translates to:
  /// **'Reminder updated successfully'**
  String get reminderUpdated;

  /// No description provided for @newReminder.
  ///
  /// In en, this message translates to:
  /// **'New Reminder'**
  String get newReminder;

  /// No description provided for @editReminder.
  ///
  /// In en, this message translates to:
  /// **'Edit Reminder'**
  String get editReminder;

  /// No description provided for @reminderName.
  ///
  /// In en, this message translates to:
  /// **'Reminder name'**
  String get reminderName;

  /// No description provided for @reminderNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Log daily expenses'**
  String get reminderNameHint;

  /// No description provided for @reminderFrequency.
  ///
  /// In en, this message translates to:
  /// **'Reminder frequency'**
  String get reminderFrequency;

  /// No description provided for @dateAndTime.
  ///
  /// In en, this message translates to:
  /// **'Date & Time'**
  String get dateAndTime;

  /// No description provided for @noRemindersYet.
  ///
  /// In en, this message translates to:
  /// **'No reminders yet'**
  String get noRemindersYet;

  /// No description provided for @noRemindersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap \"New Reminder\" to create your first expense reminder'**
  String get noRemindersSubtitle;

  /// No description provided for @reminderExpired.
  ///
  /// In en, this message translates to:
  /// **'Reminder expired'**
  String get reminderExpired;

  /// No description provided for @reminderExpiredMessage.
  ///
  /// In en, this message translates to:
  /// **'This reminder is in the past.\nDo you want to edit it?'**
  String get reminderExpiredMessage;

  /// No description provided for @selectADate.
  ///
  /// In en, this message translates to:
  /// **'Select a date'**
  String get selectADate;

  /// No description provided for @selectATime.
  ///
  /// In en, this message translates to:
  /// **'Select a time'**
  String get selectATime;

  /// No description provided for @frequencyOnce.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get frequencyOnce;

  /// No description provided for @frequencyDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get frequencyDaily;

  /// No description provided for @frequencyWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get frequencyWeekly;

  /// No description provided for @frequencyMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get frequencyMonthly;

  /// No description provided for @errorReminderNameRequired.
  ///
  /// In en, this message translates to:
  /// **'The reminder name is required'**
  String get errorReminderNameRequired;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @enterFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get enterFullName;

  /// No description provided for @enterNameError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get enterNameError;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @editName.
  ///
  /// In en, this message translates to:
  /// **'Edit name'**
  String get editName;

  /// No description provided for @nameUpdated.
  ///
  /// In en, this message translates to:
  /// **'Name updated'**
  String get nameUpdated;

  /// No description provided for @photoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile photo updated'**
  String get photoUpdated;

  /// No description provided for @photoRemoved.
  ///
  /// In en, this message translates to:
  /// **'Profile photo removed'**
  String get photoRemoved;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordText.
  ///
  /// In en, this message translates to:
  /// **'Enter your email: we\'ll send you a link to choose a new password.'**
  String get resetPasswordText;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send the link'**
  String get sendResetLink;

  /// No description provided for @resetLinkSent.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for {email}, a reset link is on its way. Check your inbox and your spam folder.'**
  String resetLinkSent(String email);

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @accountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSection;

  /// No description provided for @deleteMyAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteMyAccount;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account and all your data — accounts, transactions, budgets, reminders, photos — on this phone and in the cloud. This cannot be undone.'**
  String get deleteAccountWarning;

  /// No description provided for @confirmWithPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get confirmWithPassword;

  /// No description provided for @deleteForever.
  ///
  /// In en, this message translates to:
  /// **'Delete forever'**
  String get deleteForever;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted'**
  String get accountDeleted;

  /// No description provided for @repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeat;

  /// No description provided for @repeatNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get repeatNever;

  /// No description provided for @frequencyYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get frequencyYearly;

  /// No description provided for @repeatHint.
  ///
  /// In en, this message translates to:
  /// **'The next ones are added automatically on their date.'**
  String get repeatHint;

  /// No description provided for @recurringTitle.
  ///
  /// In en, this message translates to:
  /// **'Recurring transactions'**
  String get recurringTitle;

  /// No description provided for @noRecurringYet.
  ///
  /// In en, this message translates to:
  /// **'No recurring transactions'**
  String get noRecurringYet;

  /// No description provided for @noRecurringSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When adding a transaction, choose \"Repeat\": rent, salary, subscriptions…'**
  String get noRecurringSubtitle;

  /// No description provided for @everyDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every day} other{Every {count} days}}'**
  String everyDays(int count);

  /// No description provided for @everyWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every week} other{Every {count} weeks}}'**
  String everyWeeks(int count);

  /// No description provided for @everyMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every month} other{Every {count} months}}'**
  String everyMonths(int count);

  /// No description provided for @everyYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every year} other{Every {count} years}}'**
  String everyYears(int count);

  /// No description provided for @nextOn.
  ///
  /// In en, this message translates to:
  /// **'Next: {date}'**
  String nextOn(String date);

  /// No description provided for @untilDate.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String untilDate(String date);

  /// No description provided for @seriesEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get seriesEnded;

  /// No description provided for @seriesPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get seriesPaused;

  /// No description provided for @editRecurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring transaction'**
  String get editRecurring;

  /// No description provided for @frequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get frequency;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get endDate;

  /// No description provided for @noEndDate.
  ///
  /// In en, this message translates to:
  /// **'No end'**
  String get noEndDate;

  /// No description provided for @activeSeries.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeSeries;

  /// No description provided for @stopSeries.
  ///
  /// In en, this message translates to:
  /// **'Stop this series'**
  String get stopSeries;

  /// No description provided for @stopSeriesMessage.
  ///
  /// In en, this message translates to:
  /// **'Future occurrences won\'t be created. Transactions already recorded are kept.'**
  String get stopSeriesMessage;

  /// No description provided for @recurringSaved.
  ///
  /// In en, this message translates to:
  /// **'Recurring transaction updated'**
  String get recurringSaved;

  /// No description provided for @recurringFutureOnly.
  ///
  /// In en, this message translates to:
  /// **'Changes apply to the next occurrences only.'**
  String get recurringFutureOnly;

  /// No description provided for @recurringBadge.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get recurringBadge;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @exportEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to export'**
  String get exportEmpty;

  /// No description provided for @exportSubject.
  ///
  /// In en, this message translates to:
  /// **'Expense Tracker transactions'**
  String get exportSubject;

  /// No description provided for @originalAmount.
  ///
  /// In en, this message translates to:
  /// **'Original amount'**
  String get originalAmount;

  /// No description provided for @originalCurrency.
  ///
  /// In en, this message translates to:
  /// **'Original currency'**
  String get originalCurrency;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'The export failed. Please try again.'**
  String get exportFailed;

  /// No description provided for @vsMonth.
  ///
  /// In en, this message translates to:
  /// **'{change} vs {month}'**
  String vsMonth(String change, String month);

  /// No description provided for @lastSixMonths.
  ///
  /// In en, this message translates to:
  /// **'Last 6 months'**
  String get lastSixMonths;

  /// No description provided for @averageSpending.
  ///
  /// In en, this message translates to:
  /// **'Average spending: {amount}/month'**
  String averageSpending(String amount);

  /// No description provided for @otherCategories.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get otherCategories;

  /// No description provided for @keptShare.
  ///
  /// In en, this message translates to:
  /// **'You kept {percent} of your income'**
  String keptShare(String percent);

  /// No description provided for @overspent.
  ///
  /// In en, this message translates to:
  /// **'You spent {amount} more than you earned'**
  String overspent(String amount);

  /// No description provided for @goalsTab.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get goalsTab;

  /// No description provided for @walletTitle.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get walletTitle;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @noGoalsYet.
  ///
  /// In en, this message translates to:
  /// **'No savings goals yet'**
  String get noGoalsYet;

  /// No description provided for @noGoalsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Holidays, a new phone, an emergency fund: set a target and follow your progress.'**
  String get noGoalsSubtitle;

  /// No description provided for @createAGoal.
  ///
  /// In en, this message translates to:
  /// **'Create a goal'**
  String get createAGoal;

  /// No description provided for @newGoal.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get newGoal;

  /// No description provided for @editGoal.
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get editGoal;

  /// No description provided for @goalNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Holidays, New laptop'**
  String get goalNameHint;

  /// No description provided for @goalTarget.
  ///
  /// In en, this message translates to:
  /// **'Target amount'**
  String get goalTarget;

  /// No description provided for @deadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get deadline;

  /// No description provided for @noDeadline.
  ///
  /// In en, this message translates to:
  /// **'No deadline'**
  String get noDeadline;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @goalReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached'**
  String get goalReached;

  /// No description provided for @goalOverdue.
  ///
  /// In en, this message translates to:
  /// **'Deadline passed'**
  String get goalOverdue;

  /// No description provided for @goalMonthly.
  ///
  /// In en, this message translates to:
  /// **'Save {amount}/month until {date}'**
  String goalMonthly(String amount, String date);

  /// No description provided for @goalLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} to go'**
  String goalLeft(String amount);

  /// No description provided for @addMoney.
  ///
  /// In en, this message translates to:
  /// **'Add money'**
  String get addMoney;

  /// No description provided for @withdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdraw;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @noContributions.
  ///
  /// In en, this message translates to:
  /// **'No money added yet'**
  String get noContributions;

  /// No description provided for @goalVirtualHint.
  ///
  /// In en, this message translates to:
  /// **'Money set aside here doesn\'t change your account balances.'**
  String get goalVirtualHint;

  /// No description provided for @deleteGoal.
  ///
  /// In en, this message translates to:
  /// **'Delete goal'**
  String get deleteGoal;

  /// No description provided for @deleteGoalMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\" and its history?'**
  String deleteGoalMessage(String name);

  /// No description provided for @goalSaved.
  ///
  /// In en, this message translates to:
  /// **'Goal saved'**
  String get goalSaved;

  /// No description provided for @currencyGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal Currency'**
  String get currencyGoal;

  /// No description provided for @errorWithdrawTooMuch.
  ///
  /// In en, this message translates to:
  /// **'You can\'t withdraw more than what is saved'**
  String get errorWithdrawTooMuch;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// No description provided for @changePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changePin;

  /// No description provided for @unlockWithBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Unlock with fingerprint or face'**
  String get unlockWithBiometrics;

  /// No description provided for @lockAfter.
  ///
  /// In en, this message translates to:
  /// **'Lock after'**
  String get lockAfter;

  /// No description provided for @lockImmediately.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get lockImmediately;

  /// No description provided for @lockAfterOneMinute.
  ///
  /// In en, this message translates to:
  /// **'1 minute'**
  String get lockAfterOneMinute;

  /// No description provided for @lockAfterFiveMinutes.
  ///
  /// In en, this message translates to:
  /// **'5 minutes'**
  String get lockAfterFiveMinutes;

  /// No description provided for @enterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get enterPin;

  /// No description provided for @enterCurrentPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your current PIN'**
  String get enterCurrentPin;

  /// No description provided for @chooseNewPin.
  ///
  /// In en, this message translates to:
  /// **'Choose a 4-digit PIN'**
  String get chooseNewPin;

  /// No description provided for @confirmNewPin.
  ///
  /// In en, this message translates to:
  /// **'Enter it again'**
  String get confirmNewPin;

  /// No description provided for @pinsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'The PINs don\'t match. Try again.'**
  String get pinsDontMatch;

  /// No description provided for @wrongPin.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN'**
  String get wrongPin;

  /// No description provided for @tryAgainIn.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {seconds} s'**
  String tryAgainIn(int seconds);

  /// No description provided for @forgotPin.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN?'**
  String get forgotPin;

  /// No description provided for @forgotPinMessage.
  ///
  /// In en, this message translates to:
  /// **'For your security, you will be signed out. Sign in again with your password: your data is kept and the lock is turned off.'**
  String get forgotPinMessage;

  /// No description provided for @unlockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Expense Tracker'**
  String get unlockReason;

  /// No description provided for @useBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint or face'**
  String get useBiometrics;

  /// No description provided for @appLockOn.
  ///
  /// In en, this message translates to:
  /// **'App lock turned on'**
  String get appLockOn;

  /// No description provided for @appLockOff.
  ///
  /// In en, this message translates to:
  /// **'App lock turned off'**
  String get appLockOff;

  /// No description provided for @pinChanged.
  ///
  /// In en, this message translates to:
  /// **'PIN changed'**
  String get pinChanged;

  /// No description provided for @pinBackspace.
  ///
  /// In en, this message translates to:
  /// **'Erase'**
  String get pinBackspace;

  /// No description provided for @debtsTitle.
  ///
  /// In en, this message translates to:
  /// **'Debts & loans'**
  String get debtsTitle;

  /// No description provided for @debtsLent.
  ///
  /// In en, this message translates to:
  /// **'Owed to me'**
  String get debtsLent;

  /// No description provided for @debtsBorrowed.
  ///
  /// In en, this message translates to:
  /// **'I owe'**
  String get debtsBorrowed;

  /// No description provided for @newDebt.
  ///
  /// In en, this message translates to:
  /// **'New debt'**
  String get newDebt;

  /// No description provided for @editDebt.
  ///
  /// In en, this message translates to:
  /// **'Edit debt'**
  String get editDebt;

  /// No description provided for @debtDirectionLent.
  ///
  /// In en, this message translates to:
  /// **'I lent'**
  String get debtDirectionLent;

  /// No description provided for @debtDirectionBorrowed.
  ///
  /// In en, this message translates to:
  /// **'I borrowed'**
  String get debtDirectionBorrowed;

  /// No description provided for @debtPerson.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get debtPerson;

  /// No description provided for @debtPersonHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Marie, my brother'**
  String get debtPersonHint;

  /// No description provided for @debtDueDate.
  ///
  /// In en, this message translates to:
  /// **'Pay back by'**
  String get debtDueDate;

  /// No description provided for @debtVirtualHint.
  ///
  /// In en, this message translates to:
  /// **'A record of who owes what: your account balances don\'t change.'**
  String get debtVirtualHint;

  /// No description provided for @noDebtsLent.
  ///
  /// In en, this message translates to:
  /// **'Nobody owes you money'**
  String get noDebtsLent;

  /// No description provided for @noDebtsBorrowed.
  ///
  /// In en, this message translates to:
  /// **'You don\'t owe anyone'**
  String get noDebtsBorrowed;

  /// No description provided for @noDebtsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Note money lent or borrowed, then record repayments as they come.'**
  String get noDebtsSubtitle;

  /// No description provided for @debtsToReceive.
  ///
  /// In en, this message translates to:
  /// **'Still to receive: {amounts}'**
  String debtsToReceive(String amounts);

  /// No description provided for @debtsToPay.
  ///
  /// In en, this message translates to:
  /// **'Still to pay back: {amounts}'**
  String debtsToPay(String amounts);

  /// No description provided for @debtOwesYou.
  ///
  /// In en, this message translates to:
  /// **'{person} owes you'**
  String debtOwesYou(String person);

  /// No description provided for @debtYouOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe {person}'**
  String debtYouOwe(String person);

  /// No description provided for @debtRemainingOf.
  ///
  /// In en, this message translates to:
  /// **'{remaining} left of {total}'**
  String debtRemainingOf(String remaining, String total);

  /// No description provided for @debtSettled.
  ///
  /// In en, this message translates to:
  /// **'Paid back'**
  String get debtSettled;

  /// No description provided for @debtDueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String debtDueOn(String date);

  /// No description provided for @debtOverdueSince.
  ///
  /// In en, this message translates to:
  /// **'Overdue since {date}'**
  String debtOverdueSince(String date);

  /// No description provided for @debtLentOn.
  ///
  /// In en, this message translates to:
  /// **'Lent on {date}'**
  String debtLentOn(String date);

  /// No description provided for @debtBorrowedOn.
  ///
  /// In en, this message translates to:
  /// **'Borrowed on {date}'**
  String debtBorrowedOn(String date);

  /// No description provided for @recordRepayment.
  ///
  /// In en, this message translates to:
  /// **'Record a repayment'**
  String get recordRepayment;

  /// No description provided for @settleDebt.
  ///
  /// In en, this message translates to:
  /// **'Mark as paid back'**
  String get settleDebt;

  /// No description provided for @repayments.
  ///
  /// In en, this message translates to:
  /// **'Repayments'**
  String get repayments;

  /// No description provided for @noRepayments.
  ///
  /// In en, this message translates to:
  /// **'No repayment yet'**
  String get noRepayments;

  /// No description provided for @deleteDebt.
  ///
  /// In en, this message translates to:
  /// **'Delete this debt'**
  String get deleteDebt;

  /// No description provided for @deleteDebtMessage.
  ///
  /// In en, this message translates to:
  /// **'This debt with {person} and its repayments will be deleted.'**
  String deleteDebtMessage(String person);

  /// No description provided for @debtSaved.
  ///
  /// In en, this message translates to:
  /// **'Debt saved'**
  String get debtSaved;

  /// No description provided for @errorRepayTooMuch.
  ///
  /// In en, this message translates to:
  /// **'That\'s more than what is left to pay back'**
  String get errorRepayTooMuch;

  /// No description provided for @currencyDebt.
  ///
  /// In en, this message translates to:
  /// **'Debt currency'**
  String get currencyDebt;

  /// No description provided for @subscriptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions & bills'**
  String get subscriptionsTitle;

  /// No description provided for @subscriptionsPerMonth.
  ///
  /// In en, this message translates to:
  /// **'Per month'**
  String get subscriptionsPerMonth;

  /// No description provided for @subscriptionsPerYear.
  ///
  /// In en, this message translates to:
  /// **'{amount} per year'**
  String subscriptionsPerYear(String amount);

  /// No description provided for @subscriptionsActive.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active subscription} other{{count} active subscriptions}}'**
  String subscriptionsActive(int count);

  /// No description provided for @subscriptionsNotCounted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 subscription in another currency is not counted (no exchange rate)} other{{count} subscriptions in other currencies are not counted (no exchange rate)}}'**
  String subscriptionsNotCounted(int count);

  /// No description provided for @noSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'No subscriptions'**
  String get noSubscriptions;

  /// No description provided for @noSubscriptionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add Netflix, your phone plan or your rent as a monthly expense: you will see here what they cost you and when the next charge comes.'**
  String get noSubscriptionsSubtitle;

  /// No description provided for @addSubscription.
  ///
  /// In en, this message translates to:
  /// **'Add a subscription'**
  String get addSubscription;

  /// No description provided for @chargeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get chargeToday;

  /// No description provided for @chargeTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get chargeTomorrow;

  /// No description provided for @chargeInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{In 1 day} other{In {days} days}}'**
  String chargeInDays(int days);

  /// No description provided for @perMonthApprox.
  ///
  /// In en, this message translates to:
  /// **'≈ {amount}/month'**
  String perMonthApprox(String amount);

  /// No description provided for @subscriptionsPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get subscriptionsPaused;

  /// No description provided for @paymentReminders.
  ///
  /// In en, this message translates to:
  /// **'Subscription and debt reminders'**
  String get paymentReminders;

  /// No description provided for @subscriptionReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} tomorrow'**
  String subscriptionReminderTitle(String name);

  /// No description provided for @subscriptionReminderBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} will be charged tomorrow.'**
  String subscriptionReminderBody(String amount);

  /// No description provided for @debtDueReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Debt due today'**
  String get debtDueReminderTitle;

  /// No description provided for @debtDueLentBody.
  ///
  /// In en, this message translates to:
  /// **'{person} should pay you back {amount} today.'**
  String debtDueLentBody(String person, String amount);

  /// No description provided for @debtDueBorrowedBody.
  ///
  /// In en, this message translates to:
  /// **'You should pay back {amount} to {person} today.'**
  String debtDueBorrowedBody(String person, String amount);

  /// No description provided for @channelPaymentReminders.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions and debts'**
  String get channelPaymentReminders;

  /// No description provided for @channelPaymentRemindersDescription.
  ///
  /// In en, this message translates to:
  /// **'The day before a charge and on a debt\'s due date'**
  String get channelPaymentRemindersDescription;

  /// No description provided for @widgetMonthExpenses.
  ///
  /// In en, this message translates to:
  /// **'Spent this month: {amount}'**
  String widgetMonthExpenses(String amount);

  /// No description provided for @widgetSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Open the app to sign in'**
  String get widgetSignedOut;

  /// No description provided for @widgetHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden while the app lock is on'**
  String get widgetHidden;

  /// No description provided for @widgetAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a transaction'**
  String get widgetAdd;

  /// No description provided for @transactionDetails.
  ///
  /// In en, this message translates to:
  /// **'Transaction details'**
  String get transactionDetails;

  /// No description provided for @expenseLabel.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expenseLabel;

  /// No description provided for @incomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get incomeLabel;

  /// No description provided for @fromRecurring.
  ///
  /// In en, this message translates to:
  /// **'Added by a recurring transaction'**
  String get fromRecurring;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @photoMissing.
  ///
  /// In en, this message translates to:
  /// **'Photo not on this phone'**
  String get photoMissing;

  /// No description provided for @photoCounter.
  ///
  /// In en, this message translates to:
  /// **'{index} of {total}'**
  String photoCounter(int index, int total);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @helloName.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String helloName(String name);

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get hello;

  /// No description provided for @hideBalance.
  ///
  /// In en, this message translates to:
  /// **'Hide amounts'**
  String get hideBalance;

  /// No description provided for @showBalance.
  ///
  /// In en, this message translates to:
  /// **'Show amounts'**
  String get showBalance;

  /// No description provided for @quickTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get quickTransfer;

  /// No description provided for @glanceTitle.
  ///
  /// In en, this message translates to:
  /// **'At a glance'**
  String get glanceTitle;

  /// No description provided for @glanceNextCharge.
  ///
  /// In en, this message translates to:
  /// **'Next charge'**
  String get glanceNextCharge;

  /// No description provided for @glanceGoal.
  ///
  /// In en, this message translates to:
  /// **'Savings goal'**
  String get glanceGoal;

  /// No description provided for @glanceToReceive.
  ///
  /// In en, this message translates to:
  /// **'To receive'**
  String get glanceToReceive;

  /// No description provided for @glanceToPay.
  ///
  /// In en, this message translates to:
  /// **'To pay back'**
  String get glanceToPay;

  /// No description provided for @glanceBudgetsOk.
  ///
  /// In en, this message translates to:
  /// **'{ok} of {total} on track'**
  String glanceBudgetsOk(int ok, int total);

  /// No description provided for @glanceStartBudget.
  ///
  /// In en, this message translates to:
  /// **'Create a budget to keep your spending in check'**
  String get glanceStartBudget;

  /// No description provided for @accountsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 account} other{{count} accounts}}'**
  String accountsCount(int count);

  /// No description provided for @defaultBadge.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultBadge;

  /// No description provided for @logoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logoutTitle;

  /// No description provided for @logoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get logoutConfirm;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @budgetAlerts.
  ///
  /// In en, this message translates to:
  /// **'Budget alerts'**
  String get budgetAlerts;

  /// No description provided for @weeklyRecap.
  ///
  /// In en, this message translates to:
  /// **'Weekly recap (Sun 7 PM)'**
  String get weeklyRecap;

  /// No description provided for @exchangeRatesAttribution.
  ///
  /// In en, this message translates to:
  /// **'Exchange rates by ExchangeRate-API\nwww.exchangerate-api.com'**
  String get exchangeRatesAttribution;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @categoryFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get categoryFood;

  /// No description provided for @categoryGroceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get categoryGroceries;

  /// No description provided for @categoryCoffee.
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get categoryCoffee;

  /// No description provided for @categorySoftDrink.
  ///
  /// In en, this message translates to:
  /// **'Soft Drink'**
  String get categorySoftDrink;

  /// No description provided for @categoryTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get categoryTransport;

  /// No description provided for @categoryBike.
  ///
  /// In en, this message translates to:
  /// **'Bike'**
  String get categoryBike;

  /// No description provided for @categoryBeautyNails.
  ///
  /// In en, this message translates to:
  /// **'Beauty & Nails'**
  String get categoryBeautyNails;

  /// No description provided for @categoryBeautySalon.
  ///
  /// In en, this message translates to:
  /// **'Beauty Salon'**
  String get categoryBeautySalon;

  /// No description provided for @categoryHealthcare.
  ///
  /// In en, this message translates to:
  /// **'Healthcare'**
  String get categoryHealthcare;

  /// No description provided for @categoryMedical.
  ///
  /// In en, this message translates to:
  /// **'Medical'**
  String get categoryMedical;

  /// No description provided for @categoryFitness.
  ///
  /// In en, this message translates to:
  /// **'Fitness'**
  String get categoryFitness;

  /// No description provided for @categoryEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get categoryEntertainment;

  /// No description provided for @categoryStreaming.
  ///
  /// In en, this message translates to:
  /// **'Streaming'**
  String get categoryStreaming;

  /// No description provided for @categoryEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get categoryEducation;

  /// No description provided for @categoryBooks.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get categoryBooks;

  /// No description provided for @categoryKitchen.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get categoryKitchen;

  /// No description provided for @categoryCakeSweets.
  ///
  /// In en, this message translates to:
  /// **'Cake & Sweets'**
  String get categoryCakeSweets;

  /// No description provided for @categoryWaterBill.
  ///
  /// In en, this message translates to:
  /// **'Water Bill'**
  String get categoryWaterBill;

  /// No description provided for @categoryPhoneBill.
  ///
  /// In en, this message translates to:
  /// **'Phone Bill'**
  String get categoryPhoneBill;

  /// No description provided for @categoryHouseRent.
  ///
  /// In en, this message translates to:
  /// **'House Rent'**
  String get categoryHouseRent;

  /// No description provided for @categoryFreelancing.
  ///
  /// In en, this message translates to:
  /// **'Freelancing'**
  String get categoryFreelancing;

  /// No description provided for @categoryBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get categoryBusiness;

  /// No description provided for @categoryInvestment.
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get categoryInvestment;

  /// No description provided for @categorySalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get categorySalary;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
