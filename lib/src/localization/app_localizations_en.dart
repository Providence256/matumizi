// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Matumizi';

  @override
  String get splashTagline => 'Expense and budget tracker';

  @override
  String get splashMessage =>
      'See where your money goes, and stay on course for what matters to you.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get save => 'Save';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get next => 'Next';

  @override
  String get yes => 'Yes';

  @override
  String get create => 'Create';

  @override
  String get add => 'Add';

  @override
  String get all => 'All';

  @override
  String get apply => 'Apply';

  @override
  String get seeAll => 'See All';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get amount => 'Amount';

  @override
  String get date => 'Date';

  @override
  String get time => 'Time';

  @override
  String get comment => 'Comment';

  @override
  String get note => 'Note';

  @override
  String get name => 'Name';

  @override
  String get account => 'Account';

  @override
  String get category => 'Category';

  @override
  String get income => 'Income';

  @override
  String get incomes => 'Incomes';

  @override
  String get expenses => 'Expenses';

  @override
  String get thisMonth => 'This month';

  @override
  String get allExpenses => 'All expenses';

  @override
  String get deletedAccount => 'Deleted account';

  @override
  String get selectDate => 'Select date';

  @override
  String get selectAccount => 'Select Account';

  @override
  String get selectCategory => 'Select Category';

  @override
  String get addNoteHint => 'Add a note…';

  @override
  String get homeTitle => 'Home';

  @override
  String get overviewTitle => 'Overview';

  @override
  String get budgetsTitle => 'Budgets';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get accountsTitle => 'Accounts';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get remindersTitle => 'Reminders';

  @override
  String get transactionsTitle => 'Transactions';

  @override
  String get transfersTitle => 'Transfers';

  @override
  String get logout => 'Logout';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorAmountMin => 'Amount must be at least 0.01';

  @override
  String get errorAmountMax => 'Amount cannot exceed 100,000,000';

  @override
  String get errorBalanceNegative => 'The balance cannot be negative';

  @override
  String get errorAccountRequired => 'Please select an account';

  @override
  String get errorCategoryRequired => 'Please select a category';

  @override
  String get errorDateRequired => 'Please select a date';

  @override
  String get errorTimeRequired => 'Please select a time';

  @override
  String get errorReferenceAmountRequired =>
      'Please enter the amount in the account\'s currency';

  @override
  String get errorNameRequired => 'Please enter a name';

  @override
  String get errorBudgetNameRequired => 'Please give the budget a name';

  @override
  String get errorIconRequired => 'Please select an icon';

  @override
  String get errorColorRequired => 'Please select a color';

  @override
  String get errorCurrencyRequired => 'Please select a currency';

  @override
  String get errorSameAccounts => 'Please select two different accounts';

  @override
  String get errorConvertedAmountMin =>
      'Converted amount must be at least 0.01';

  @override
  String get errorInsufficientBalance => 'Insufficient balance';

  @override
  String get errorAccountNotFound => 'Account not found';

  @override
  String get errorTransactionNotFound => 'This transaction no longer exists';

  @override
  String errorCategoryInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'This category is used by $count transactions and cannot be deleted.',
      one: 'This category is used by 1 transaction and cannot be deleted.',
    );
    return '$_temp0';
  }

  @override
  String errorCouldNotCreateAccount(String error) {
    return 'Could not create the account: $error';
  }

  @override
  String get authErrorInvalidCredentials => 'Incorrect email or password.';

  @override
  String get authErrorEmailInUse =>
      'An account already exists with this email. Sign in instead.';

  @override
  String get authErrorInvalidEmail => 'This email address is not valid.';

  @override
  String get authErrorWeakPassword =>
      'Password is too weak: use at least 6 characters.';

  @override
  String get authErrorUserDisabled => 'This account has been disabled.';

  @override
  String get authErrorDifferentSignInMethod =>
      'This email already has an account with a password. Sign in with your email and password.';

  @override
  String get authErrorWrongGoogleAccount =>
      'Pick the Google account you\'re signed in with.';

  @override
  String get confirmWithGoogle => 'Confirm with Google';

  @override
  String get deleteAccountGoogleHint =>
      'To confirm, sign in again with your Google account.';

  @override
  String get signedOutAccountDeleted =>
      'This account was deleted. You\'ve been signed out.';

  @override
  String get signedOutSessionEnded =>
      'Your session ended. Please sign in again.';

  @override
  String get authErrorTooManyRequests =>
      'Too many attempts. Please try again later.';

  @override
  String get authErrorNetwork => 'No internet connection.';

  @override
  String get authErrorGeneric => 'Authentication failed. Please try again.';

  @override
  String get signIn => 'Sign In';

  @override
  String get createAccount => 'Create account';

  @override
  String get enterEmail => 'Enter your email';

  @override
  String get enterEmailError => 'Please enter your email';

  @override
  String get invalidEmailError => 'Please enter a valid email';

  @override
  String get enterPassword => 'Enter your password';

  @override
  String get enterPasswordError => 'Please enter your password';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters';

  @override
  String get haveAccount => 'Already have an account? Sign in';

  @override
  String get noAccount => 'Don\'t have an account? Create one';

  @override
  String get or => 'OR';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get onboardingTitle1 => 'Track Your Expenses';

  @override
  String get onboardingText1 =>
      'Keep track of your spending and stay on budget with ease';

  @override
  String get onboardingTitle2 => 'Set Your Budget';

  @override
  String get onboardingText2 =>
      'Create budgets for different categories and monitor your progress';

  @override
  String get letsStart => 'Let\'s start';

  @override
  String get chooseDefaultCurrency => 'Choose your default currency';

  @override
  String get mainAccount => 'Main Account';

  @override
  String get enterMainBalance => 'Enter main account balance';

  @override
  String get addMoreAccountsLater =>
      'You can add more accounts in the Accounts section';

  @override
  String get totalBalance => 'Total Balance';

  @override
  String get noTransactionYet => 'No transaction yet. Tap \'+\' to add one';

  @override
  String get deleteTransaction => 'Delete Transaction';

  @override
  String get deleteTransactionMessage =>
      'The amount will be given back to the account balance. This cannot be undone.';

  @override
  String get transactionDeleted => 'Transaction deleted';

  @override
  String get transactionUpdated => 'Transaction updated';

  @override
  String get transactionSaved => 'Transaction saved';

  @override
  String get editTransaction => 'Edit Transaction';

  @override
  String get addTransaction => 'Add Transaction';

  @override
  String get saveTransaction => 'Save Transaction';

  @override
  String get transactionType => 'Transaction type';

  @override
  String get typeExpense => 'Expense';

  @override
  String get typeIncome => 'Income';

  @override
  String get commentOptional => 'Comment (Optional)';

  @override
  String get attachmentsOptional => 'Attachments (Optional)';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get searchTransactionsHint => 'Search a note, category or amount';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get filterAllTypes => 'All types';

  @override
  String get filterType => 'Type';

  @override
  String get filterPeriod => 'Period';

  @override
  String get clearAll => 'Clear all';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get periodAllTime => 'All time';

  @override
  String get periodThisMonth => 'This month';

  @override
  String get periodLastMonth => 'Last month';

  @override
  String get periodLast3Months => 'Last 3 months';

  @override
  String get periodThisYear => 'This year';

  @override
  String get periodCustom => 'Custom range';

  @override
  String get periodCustomOption => 'Custom range…';

  @override
  String get noTransactionsMatch => 'No transactions match your search';

  @override
  String get noTransactionsYet => 'No transactions yet';

  @override
  String get overviewTotalIncome => 'Total Income';

  @override
  String get overviewTotalExpenses => 'Total Expenses';

  @override
  String get statistics => 'Statistics';

  @override
  String transactionsNotCounted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count transactions in another currency are not counted: exchange rates are unavailable offline.',
      one:
          '1 transaction in another currency is not counted: exchange rates are unavailable offline.',
    );
    return '$_temp0';
  }

  @override
  String get noIncomeThisMonth => 'No income this month';

  @override
  String get noExpensesThisMonth => 'No expenses this month';

  @override
  String get periodDaily => 'Daily';

  @override
  String get periodWeekly => 'Weekly';

  @override
  String get periodMonthly => 'Monthly';

  @override
  String get periodYearly => 'Yearly';

  @override
  String get periodCurrentDay => 'Today';

  @override
  String get periodCurrentWeek => 'This week';

  @override
  String get periodCurrentMonth => 'This month';

  @override
  String get periodCurrentYear => 'This year';

  @override
  String get periodInDay => 'today';

  @override
  String get periodInWeek => 'this week';

  @override
  String get periodInMonth => 'this month';

  @override
  String get periodInYear => 'this year';

  @override
  String get newBudget => 'New Budget';

  @override
  String get editBudget => 'Edit Budget';

  @override
  String get createBudget => 'Create Budget';

  @override
  String get createABudget => 'Create a budget';

  @override
  String get deleteBudget => 'Delete Budget';

  @override
  String deleteBudgetMessage(String name) {
    return 'Delete \"$name\"? Your transactions are not affected.';
  }

  @override
  String get budgetCreated => 'Budget created';

  @override
  String get budgetUpdated => 'Budget updated';

  @override
  String get budgetNameHint => 'e.g. Groceries, Going out, Monthly spending';

  @override
  String get budgetLimit => 'Limit';

  @override
  String get budgetRenews => 'Renews';

  @override
  String get budgetCounts => 'Counts';

  @override
  String get noBudgetsYet => 'No budgets yet';

  @override
  String get noBudgetsSubtitle =>
      'Set a daily, weekly, monthly or yearly limit and see how much you have left to spend.';

  @override
  String countOnTrack(int count) {
    return '$count on track';
  }

  @override
  String countNearLimit(int count) {
    return '$count near limit';
  }

  @override
  String countOverBudget(int count) {
    return '$count over budget';
  }

  @override
  String budgetOfAmount(String amount) {
    return 'of $amount';
  }

  @override
  String budgetOverBy(String amount) {
    return 'Over budget by $amount';
  }

  @override
  String budgetLeftToday(String amount) {
    return '$amount left today';
  }

  @override
  String budgetLeftPerDay(String left, String perDay, int days) {
    return '$left left · $perDay/day for $days days';
  }

  @override
  String budgetExpensesNotCounted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses not counted: exchange rates unavailable',
      one: '1 expense not counted: exchange rates unavailable',
    );
    return '$_temp0';
  }

  @override
  String budgetExceededTitle(String name) {
    return 'Budget exceeded: $name';
  }

  @override
  String budgetAlmostUsedTitle(String name) {
    return 'Budget almost used: $name';
  }

  @override
  String budgetExceededBody(String over, String limit, String period) {
    return 'You are $over over your $limit limit $period.';
  }

  @override
  String budgetAlmostUsedBody(int percent, String period, String left) {
    return 'You have used $percent% $period. $left left.';
  }

  @override
  String weeklyRecapOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Weekly recap: $count budgets over the limit',
      one: 'Weekly recap: 1 budget over the limit',
    );
    return '$_temp0';
  }

  @override
  String weeklyRecapNear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Weekly recap: $count budgets almost used',
      one: 'Weekly recap: 1 budget almost used',
    );
    return '$_temp0';
  }

  @override
  String get weeklyRecapAllOnTrack => 'Weekly recap: all budgets on track';

  @override
  String weeklyRecapLine(String name, String spent, String limit, int percent) {
    return '$name: $spent of $limit ($percent%)';
  }

  @override
  String moreCount(int count) {
    return '+$count more';
  }

  @override
  String get dailyReminderTitle => 'Don\'t forget your expenses';

  @override
  String get dailyReminderBody =>
      'You haven\'t recorded anything today. Take a few seconds to add today\'s expenses.';

  @override
  String get dailyReminderCardTitle => 'Daily tracking reminder';

  @override
  String dailyReminderCardSubtitle(String time) {
    return 'Every day at $time, if nothing was recorded';
  }

  @override
  String get builtIn => 'Built-in';

  @override
  String get yourReminders => 'Your reminders';

  @override
  String reminderMonthDay(int day) {
    return 'day $day';
  }

  @override
  String get changeTime => 'Change time';

  @override
  String get channelReminders => 'Reminders';

  @override
  String get channelRemindersDescription => 'Your expense reminders';

  @override
  String get channelBudgetAlerts => 'Budget alerts';

  @override
  String get channelBudgetAlertsDescription =>
      'When a budget is almost used or exceeded';

  @override
  String get channelWeeklyRecap => 'Weekly budget recap';

  @override
  String get channelWeeklyRecapDescription => 'Sunday recap of your budgets';

  @override
  String get channelDailyReminder => 'Daily tracking reminder';

  @override
  String get channelDailyReminderDescription =>
      'Reminds you to record your expenses when you forget';

  @override
  String get accountUpdated => 'Account updated successfully';

  @override
  String get accountAdded => 'Account added successfully';

  @override
  String get editAccount => 'Edit account';

  @override
  String get addNewAccount => 'Add new account';

  @override
  String get addAccount => 'Add Account';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String deleteAccountMessage(String name) {
    return 'Delete $name and all its transactions? This cannot be undone.';
  }

  @override
  String get accountName => 'Account name';

  @override
  String get accountColor => 'Account Color';

  @override
  String get accountIcon => 'Account Icon';

  @override
  String get myAccounts => 'My Accounts';

  @override
  String get noAccountsYet => 'No accounts yet';

  @override
  String get noAccountsSubtitle =>
      'Create your first account to start tracking';

  @override
  String get transferHistory => 'Transfer History';

  @override
  String get newTransfer => 'New Transfer';

  @override
  String get editTransfer => 'Edit Transfer';

  @override
  String get addTransfer => 'Add Transfer';

  @override
  String get transferAdded => 'Transfer added successfully';

  @override
  String get transferUpdated => 'Transfer updated successfully';

  @override
  String get transferFrom => 'Transfer from';

  @override
  String get transferTo => 'Transfer to';

  @override
  String get noTransfersYet => 'No Transfers Yet';

  @override
  String get noTransfersSubtitle => 'You have not made any transfers yet.';

  @override
  String get deleteTransfer => 'Delete Transfer';

  @override
  String get deleteTransferMessage =>
      'The money will be moved back between the two accounts. This cannot be undone.';

  @override
  String get from => 'From';

  @override
  String get to => 'To';

  @override
  String get received => 'Received';

  @override
  String get categoryAdded => 'Category added successfully';

  @override
  String get categoryUpdated => 'Category updated successfully';

  @override
  String get editCategory => 'Edit Category';

  @override
  String get createCategory => 'Create Category';

  @override
  String get deleteCategory => 'Delete Category';

  @override
  String deleteCategoryMessage(String name) {
    return 'Are you sure you want to delete $name?';
  }

  @override
  String get categoryName => 'Category name';

  @override
  String get categoryIcon => 'Category Icon';

  @override
  String get categoryColor => 'Category Color';

  @override
  String get searchCategories => 'Search for categories';

  @override
  String get noCategoriesMatch => 'No category matches your search';

  @override
  String get selectCategoryColor => 'Select Category Color';

  @override
  String get selectIcon => 'Select Icon';

  @override
  String get currencyDefault => 'Default Currency';

  @override
  String get currencyTransaction => 'Transaction Currency';

  @override
  String get currencyAccount => 'Account Currency';

  @override
  String get currencyBudget => 'Budget Currency';

  @override
  String get selectDefaultCurrency => 'Select default currency';

  @override
  String get searchCurrency => 'Search currency';

  @override
  String get noCurrenciesFound => 'No currencies found';

  @override
  String get reminderAdded => 'Reminder added successfully';

  @override
  String get reminderUpdated => 'Reminder updated successfully';

  @override
  String get newReminder => 'New Reminder';

  @override
  String get editReminder => 'Edit Reminder';

  @override
  String get reminderName => 'Reminder name';

  @override
  String get reminderNameHint => 'e.g. Log daily expenses';

  @override
  String get reminderFrequency => 'Reminder frequency';

  @override
  String get dateAndTime => 'Date & Time';

  @override
  String get noRemindersYet => 'No reminders yet';

  @override
  String get noRemindersSubtitle =>
      'Tap \"New Reminder\" to create your first expense reminder';

  @override
  String get reminderExpired => 'Reminder expired';

  @override
  String get reminderExpiredMessage =>
      'This reminder is in the past.\nDo you want to edit it?';

  @override
  String get selectADate => 'Select a date';

  @override
  String get selectATime => 'Select a time';

  @override
  String get frequencyOnce => 'Once';

  @override
  String get frequencyDaily => 'Daily';

  @override
  String get frequencyWeekly => 'Weekly';

  @override
  String get frequencyMonthly => 'Monthly';

  @override
  String get errorReminderNameRequired => 'The reminder name is required';

  @override
  String get fullName => 'Full name';

  @override
  String get enterFullName => 'Enter your full name';

  @override
  String get enterNameError => 'Please enter your name';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get editName => 'Edit name';

  @override
  String get nameUpdated => 'Name updated';

  @override
  String get photoUpdated => 'Profile photo updated';

  @override
  String get photoRemoved => 'Profile photo removed';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get resetPasswordTitle => 'Reset your password';

  @override
  String get resetPasswordText =>
      'Enter your email: we\'ll send you a link to choose a new password.';

  @override
  String get sendResetLink => 'Send the link';

  @override
  String resetLinkSent(String email) {
    return 'If an account exists for $email, a reset link is on its way. Check your inbox and your spam folder.';
  }

  @override
  String get ok => 'OK';

  @override
  String get accountSection => 'Account';

  @override
  String get deleteMyAccount => 'Delete my account';

  @override
  String get deleteAccountWarning =>
      'This permanently deletes your account and all your data — accounts, transactions, budgets, reminders, photos — on this phone and in the cloud. This cannot be undone.';

  @override
  String get confirmWithPassword => 'Enter your password';

  @override
  String get deleteForever => 'Delete forever';

  @override
  String get accountDeleted => 'Your account has been deleted';

  @override
  String get verifyEmailTitle => 'Verify your email';

  @override
  String verifyEmailMessage(String email) {
    return 'We sent a confirmation link to $email. Open it, then come back here.';
  }

  @override
  String get verifyEmailSpamHint => 'Nothing? Check your spam folder.';

  @override
  String get verifyEmailDone => 'I\'ve verified it';

  @override
  String get verifyEmailResend => 'Resend the email';

  @override
  String verifyEmailResendIn(int seconds) {
    return 'Resend in $seconds s';
  }

  @override
  String verifyEmailSent(String email) {
    return 'Email sent to $email.';
  }

  @override
  String get verifyEmailNotYet =>
      'Your address isn\'t verified yet. Open the link in the email.';

  @override
  String get verifyEmailOtherAddress => 'Use another address';

  @override
  String get repeat => 'Repeat';

  @override
  String get frequencyYearly => 'Yearly';

  @override
  String get repeatHint =>
      'The next ones are added automatically on their date.';

  @override
  String get recurringTitle => 'Recurring transactions';

  @override
  String get noRecurringYet => 'No recurring transactions';

  @override
  String get noRecurringSubtitle =>
      'When adding a transaction, choose \"Repeat\": rent, salary, subscriptions…';

  @override
  String everyDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count days',
      one: 'Every day',
    );
    return '$_temp0';
  }

  @override
  String everyWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count weeks',
      one: 'Every week',
    );
    return '$_temp0';
  }

  @override
  String everyMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count months',
      one: 'Every month',
    );
    return '$_temp0';
  }

  @override
  String everyYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count years',
      one: 'Every year',
    );
    return '$_temp0';
  }

  @override
  String nextOn(String date) {
    return 'Next: $date';
  }

  @override
  String untilDate(String date) {
    return 'Until $date';
  }

  @override
  String get seriesEnded => 'Ended';

  @override
  String get seriesPaused => 'Paused';

  @override
  String get editRecurring => 'Recurring transaction';

  @override
  String get frequency => 'Frequency';

  @override
  String get endDate => 'End date';

  @override
  String get noEndDate => 'No end';

  @override
  String get activeSeries => 'Active';

  @override
  String get stopSeries => 'Stop this series';

  @override
  String get stopSeriesMessage =>
      'Future occurrences won\'t be created. Transactions already recorded are kept.';

  @override
  String get recurringSaved => 'Recurring transaction updated';

  @override
  String get recurringFutureOnly =>
      'Changes apply to the next occurrences only.';

  @override
  String get recurringBadge => 'Recurring';

  @override
  String get export => 'Export';

  @override
  String get exportEmpty => 'Nothing to export';

  @override
  String get exportSubject => 'Matumizi transactions';

  @override
  String get originalAmount => 'Original amount';

  @override
  String get originalCurrency => 'Original currency';

  @override
  String get exportFailed => 'The export failed. Please try again.';

  @override
  String averageSpending(String amount) {
    return 'Average spending: $amount/month';
  }

  @override
  String get otherCategories => 'Other';

  @override
  String keptShare(String percent) {
    return 'You kept $percent of your income';
  }

  @override
  String overspent(String amount) {
    return 'You spent $amount more than you earned';
  }

  @override
  String get goalsTab => 'Goals';

  @override
  String get walletTitle => 'Wallet';

  @override
  String get profileTitle => 'Profile';

  @override
  String get noGoalsYet => 'No savings goals yet';

  @override
  String get noGoalsSubtitle =>
      'Holidays, a new phone, an emergency fund: set a target and follow your progress.';

  @override
  String get createAGoal => 'Create a goal';

  @override
  String get newGoal => 'New goal';

  @override
  String get editGoal => 'Edit goal';

  @override
  String get goalNameHint => 'e.g. Holidays, New laptop';

  @override
  String get goalTarget => 'Target amount';

  @override
  String get deadline => 'Deadline';

  @override
  String get noDeadline => 'No deadline';

  @override
  String get color => 'Color';

  @override
  String get goalReached => 'Goal reached';

  @override
  String get goalOverdue => 'Deadline passed';

  @override
  String goalMonthly(String amount, String date) {
    return 'Save $amount/month until $date';
  }

  @override
  String goalLeft(String amount) {
    return '$amount to go';
  }

  @override
  String get addMoney => 'Add money';

  @override
  String get withdraw => 'Withdraw';

  @override
  String get history => 'History';

  @override
  String get noContributions => 'No money added yet';

  @override
  String get goalVirtualHint =>
      'Money set aside here doesn\'t change your account balances.';

  @override
  String get deleteGoal => 'Delete goal';

  @override
  String deleteGoalMessage(String name) {
    return 'Delete \"$name\" and its history?';
  }

  @override
  String get goalSaved => 'Goal saved';

  @override
  String get currencyGoal => 'Goal Currency';

  @override
  String get errorWithdrawTooMuch =>
      'You can\'t withdraw more than what is saved';

  @override
  String get security => 'Security';

  @override
  String get appLock => 'App lock';

  @override
  String get changePin => 'Change PIN';

  @override
  String get unlockWithBiometrics => 'Unlock with fingerprint or face';

  @override
  String get lockAfter => 'Lock after';

  @override
  String get lockImmediately => 'Immediately';

  @override
  String get lockAfterOneMinute => '1 minute';

  @override
  String get lockAfterFiveMinutes => '5 minutes';

  @override
  String get enterPin => 'Enter your PIN';

  @override
  String get enterCurrentPin => 'Enter your current PIN';

  @override
  String get chooseNewPin => 'Choose a 4-digit PIN';

  @override
  String get confirmNewPin => 'Enter it again';

  @override
  String get pinsDontMatch => 'The PINs don\'t match. Try again.';

  @override
  String get wrongPin => 'Wrong PIN';

  @override
  String tryAgainIn(int seconds) {
    return 'Too many attempts. Try again in $seconds s';
  }

  @override
  String get forgotPin => 'Forgot PIN?';

  @override
  String get forgotPinMessage =>
      'For your security, you will be signed out. Sign in again with your password: your data is kept and the lock is turned off.';

  @override
  String get unlockReason => 'Unlock Matumizi';

  @override
  String get useBiometrics => 'Use fingerprint or face';

  @override
  String get appLockOn => 'App lock turned on';

  @override
  String get appLockOff => 'App lock turned off';

  @override
  String get pinChanged => 'PIN changed';

  @override
  String get pinBackspace => 'Erase';

  @override
  String pinProgress(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count digits of $total entered',
      one: '1 digit of $total entered',
      zero: 'No digit entered',
    );
    return '$_temp0';
  }

  @override
  String get accountsSwapped => 'Accounts swapped';

  @override
  String get debtsTitle => 'Debts & loans';

  @override
  String get debtsLent => 'Owed to me';

  @override
  String get debtsBorrowed => 'I owe';

  @override
  String get newDebt => 'New debt';

  @override
  String get editDebt => 'Edit debt';

  @override
  String get debtDirectionLent => 'I lent';

  @override
  String get debtDirectionBorrowed => 'I borrowed';

  @override
  String get debtPerson => 'Person';

  @override
  String get debtPersonHint => 'e.g. Marie, my brother';

  @override
  String get debtDueDate => 'Pay back by';

  @override
  String get debtVirtualHint =>
      'A record of who owes what: your account balances don\'t change.';

  @override
  String get noDebtsLent => 'Nobody owes you money';

  @override
  String get noDebtsBorrowed => 'You don\'t owe anyone';

  @override
  String get noDebtsSubtitle =>
      'Note money lent or borrowed, then record repayments as they come.';

  @override
  String debtsToReceive(String amounts) {
    return 'Still to receive: $amounts';
  }

  @override
  String debtsToPay(String amounts) {
    return 'Still to pay back: $amounts';
  }

  @override
  String debtOwesYou(String person) {
    return '$person owes you';
  }

  @override
  String debtYouOwe(String person) {
    return 'You owe $person';
  }

  @override
  String debtRemainingOf(String remaining, String total) {
    return '$remaining left of $total';
  }

  @override
  String get debtSettled => 'Paid back';

  @override
  String debtDueOn(String date) {
    return 'Due $date';
  }

  @override
  String debtOverdueSince(String date) {
    return 'Overdue since $date';
  }

  @override
  String debtLentOn(String date) {
    return 'Lent on $date';
  }

  @override
  String debtBorrowedOn(String date) {
    return 'Borrowed on $date';
  }

  @override
  String get recordRepayment => 'Record a repayment';

  @override
  String get settleDebt => 'Mark as paid back';

  @override
  String get repayments => 'Repayments';

  @override
  String get noRepayments => 'No repayment yet';

  @override
  String get deleteDebt => 'Delete this debt';

  @override
  String deleteDebtMessage(String person) {
    return 'This debt with $person and its repayments will be deleted.';
  }

  @override
  String get debtSaved => 'Debt saved';

  @override
  String get errorRepayTooMuch => 'That\'s more than what is left to pay back';

  @override
  String get currencyDebt => 'Debt currency';

  @override
  String get subscriptionsTitle => 'Subscriptions & bills';

  @override
  String get subscriptionsPerMonth => 'Per month';

  @override
  String subscriptionsPerYear(String amount) {
    return '$amount per year';
  }

  @override
  String subscriptionsActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active subscriptions',
      one: '1 active subscription',
    );
    return '$_temp0';
  }

  @override
  String subscriptionsNotCounted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count subscriptions in other currencies are not counted (no exchange rate)',
      one:
          '1 subscription in another currency is not counted (no exchange rate)',
    );
    return '$_temp0';
  }

  @override
  String get noSubscriptions => 'No subscriptions';

  @override
  String get noSubscriptionsSubtitle =>
      'Add Netflix, your phone plan or your rent as a monthly expense: you will see here what they cost you and when the next charge comes.';

  @override
  String get addSubscription => 'Add a subscription';

  @override
  String get chargeToday => 'Today';

  @override
  String get chargeTomorrow => 'Tomorrow';

  @override
  String chargeInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In $days days',
      one: 'In 1 day',
    );
    return '$_temp0';
  }

  @override
  String perMonthApprox(String amount) {
    return '≈ $amount/month';
  }

  @override
  String get subscriptionsPaused => 'Paused';

  @override
  String get paymentReminders => 'Subscription and debt reminders';

  @override
  String subscriptionReminderTitle(String name) {
    return '$name tomorrow';
  }

  @override
  String subscriptionReminderBody(String amount) {
    return '$amount will be charged tomorrow.';
  }

  @override
  String get debtDueReminderTitle => 'Debt due today';

  @override
  String debtDueLentBody(String person, String amount) {
    return '$person should pay you back $amount today.';
  }

  @override
  String debtDueBorrowedBody(String person, String amount) {
    return 'You should pay back $amount to $person today.';
  }

  @override
  String get channelPaymentReminders => 'Subscriptions and debts';

  @override
  String get channelPaymentRemindersDescription =>
      'The day before a charge and on a debt\'s due date';

  @override
  String widgetMonthExpenses(String amount) {
    return 'Spent this month: $amount';
  }

  @override
  String get widgetSignedOut => 'Open the app to sign in';

  @override
  String get widgetHidden => 'Hidden while the app lock is on';

  @override
  String get widgetAdd => 'Add a transaction';

  @override
  String get transactionDetails => 'Transaction details';

  @override
  String get expenseLabel => 'Expense';

  @override
  String get incomeLabel => 'Income';

  @override
  String get fromRecurring => 'Added by a recurring transaction';

  @override
  String get photos => 'Photos';

  @override
  String get photoMissing => 'Photo unavailable';

  @override
  String get photoLoading => 'Loading the photo';

  @override
  String get offlineBadge => 'Offline';

  @override
  String get syncProblem =>
      'Sync problem: some changes may not be saved online. If it keeps happening, write to us from Profile > About.';

  @override
  String get offlineExplained =>
      'Offline. Your changes are saved on this phone and will sync when the network is back.';

  @override
  String photoCounter(int index, int total) {
    return '$index of $total';
  }

  @override
  String get close => 'Close';

  @override
  String helloName(String name) {
    return 'Hello, $name';
  }

  @override
  String get hello => 'Hello';

  @override
  String get hideBalance => 'Hide amounts';

  @override
  String get showBalance => 'Show amounts';

  @override
  String get quickTransfer => 'Transfer';

  @override
  String get glanceTitle => 'At a glance';

  @override
  String get glanceNextCharge => 'Next charge';

  @override
  String get glanceGoal => 'Savings goal';

  @override
  String get glanceToReceive => 'To receive';

  @override
  String get glanceToPay => 'To pay back';

  @override
  String glanceBudgetsOk(int ok, int total) {
    return '$ok of $total on track';
  }

  @override
  String get glanceStartBudget =>
      'Create a budget to keep your spending in check';

  @override
  String accountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count accounts',
      one: '1 account',
    );
    return '$_temp0';
  }

  @override
  String get defaultBadge => 'Default';

  @override
  String get logoutTitle => 'Log out';

  @override
  String get logoutConfirm => 'Are you sure you want to logout?';

  @override
  String get appearance => 'Appearance';

  @override
  String get currency => 'Currency';

  @override
  String get notifications => 'Notifications';

  @override
  String get budgetAlerts => 'Budget alerts';

  @override
  String get weeklyRecap => 'Weekly recap (Sun 7 PM)';

  @override
  String get exchangeRatesAttribution =>
      'Exchange rates by ExchangeRate-API\nwww.exchangerate-api.com';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System default';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System default';

  @override
  String get categoryFood => 'Food';

  @override
  String get categoryGroceries => 'Groceries';

  @override
  String get categoryCoffee => 'Coffee';

  @override
  String get categorySoftDrink => 'Soft Drink';

  @override
  String get categoryTransport => 'Transport';

  @override
  String get categoryBike => 'Bike';

  @override
  String get categoryBeautyNails => 'Beauty & Nails';

  @override
  String get categoryBeautySalon => 'Beauty Salon';

  @override
  String get categoryHealthcare => 'Healthcare';

  @override
  String get categoryMedical => 'Medical';

  @override
  String get categoryFitness => 'Fitness';

  @override
  String get categoryEntertainment => 'Entertainment';

  @override
  String get categoryStreaming => 'Streaming';

  @override
  String get categoryEducation => 'Education';

  @override
  String get categoryBooks => 'Books';

  @override
  String get categoryKitchen => 'Kitchen';

  @override
  String get categoryCakeSweets => 'Cake & Sweets';

  @override
  String get categoryWaterBill => 'Water Bill';

  @override
  String get categoryPhoneBill => 'Phone Bill';

  @override
  String get categoryHouseRent => 'House Rent';

  @override
  String get categoryFreelancing => 'Freelancing';

  @override
  String get categoryBusiness => 'Business';

  @override
  String get categoryInvestment => 'Investment';

  @override
  String get categorySalary => 'Salary';

  @override
  String get homeMonthlyBudget => 'Monthly budget';

  @override
  String get homeStartGoal => 'Set a goal and watch your savings grow';

  @override
  String homeBudgetSpentOf(String spent, String total) {
    return '$spent spent of $total';
  }

  @override
  String get overviewDisplay => 'Display';

  @override
  String get overviewFilterCharts => 'Filter charts';

  @override
  String get overviewPeriod => 'Period';

  @override
  String periodMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get chartType => 'Chart type';

  @override
  String get chartBars => 'Bars';

  @override
  String get chartLines => 'Lines';

  @override
  String get noIncomeInPeriod => 'No income in this period';

  @override
  String get noExpensesInPeriod => 'No expenses in this period';

  @override
  String get chartPie => 'Pie';

  @override
  String get overviewDisplayHint =>
      'Choose the period and how to see your chart';

  @override
  String get chartNet => 'Net';

  @override
  String budgetCurrentPeriod(String range) {
    return 'Current period: $range';
  }

  @override
  String get allExpensesHint => 'Every expense counts toward this budget';

  @override
  String get budgetOrPickCategories => 'Or only some categories';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String get noDeadlineHint => 'Save at your own pace';

  @override
  String yearsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String get deadlineNone => 'None';

  @override
  String deadlineOn(String date) {
    return 'Deadline: $date';
  }

  @override
  String get repeatOff => 'Just this once';

  @override
  String get byCategory => 'By category';

  @override
  String get profileMoneySection => 'My money';

  @override
  String get profileAppSection => 'App';

  @override
  String get accountsActionTransfer => 'Transfer';

  @override
  String get accountsActionHistory => 'History';

  @override
  String get accountsActionAdd => 'Add';

  @override
  String get accountsBreakdown => 'Breakdown';

  @override
  String transfersThisMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transfers this month',
      one: '1 transfer this month',
      zero: 'No transfer this month',
    );
    return '$_temp0';
  }

  @override
  String transfersTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transfers in all',
      one: '1 transfer in all',
    );
    return '$_temp0';
  }

  @override
  String get transfersFrequentRoute => 'Most frequent';

  @override
  String get goalDeposit => 'Money added';

  @override
  String get goalWithdrawal => 'Withdrawal';

  @override
  String get repaymentLabel => 'Repayment';

  @override
  String get authSignInHint => 'Welcome back! Sign in to find your accounts.';

  @override
  String get authSignUpHint =>
      'A few seconds to start taking control of your money.';

  @override
  String get swapAccounts => 'Swap the accounts';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get previousPeriod => 'Previous period';

  @override
  String get nextPeriod => 'Next period';

  @override
  String get repeatMoreOften => 'More often';

  @override
  String get repeatLessOften => 'Less often';

  @override
  String ratesFrom(String date) {
    return 'Rates from $date (offline)';
  }

  @override
  String get aboutTitle => 'About';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get termsOfUse => 'Terms of use';

  @override
  String get contactSupport => 'Contact support';

  @override
  String get licenses => 'Licenses';

  @override
  String get notificationsOff =>
      'Notifications are off for Matumizi: reminders and alerts won\'t show.';

  @override
  String get notificationsTurnOn => 'Turn on';

  @override
  String get exportMyData => 'Export my data';

  @override
  String get restoreFromExport => 'Restore from an export';

  @override
  String get restoreConfirmTitle => 'Restore this data?';

  @override
  String restoreSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missing items will be added back.',
      one: '1 missing item will be added back.',
    );
    return '$_temp0';
  }

  @override
  String get restoreKeepsExisting =>
      'What is already in the app stays as it is: nothing is replaced or deleted.';

  @override
  String restoreUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items of the file can\'t be read and will be left out.',
      one: '1 item of the file can\'t be read and will be left out.',
    );
    return '$_temp0';
  }

  @override
  String get restoreConfirm => 'Restore';

  @override
  String restoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items restored.',
      one: '1 item restored.',
      zero: 'Your settings were restored.',
    );
    return '$_temp0';
  }

  @override
  String get restoreNothingMissing =>
      'Nothing to restore: everything in this file is already in the app.';

  @override
  String get restoreNotAnExport => 'This file isn\'t a Matumizi export.';

  @override
  String get restoreNewerVersion =>
      'This export comes from a newer version of Matumizi. Update the app, then try again.';

  @override
  String get restoreFailed => 'The restore failed. Try again.';

  @override
  String get rateApp => 'Rate the app';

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
    return 'Exchange rates: $source';
  }

  @override
  String get linkOpenFailed => 'Couldn\'t open the link.';

  @override
  String noMailApp(String email) {
    return 'No mail app found. Write to us at $email.';
  }

  @override
  String legalNotice(String terms, String privacy) {
    return 'By continuing, you accept the $terms and the $privacy.';
  }

  @override
  String get legalNoticeTerms => 'terms of use';

  @override
  String get legalNoticePrivacy => 'privacy policy';
}
