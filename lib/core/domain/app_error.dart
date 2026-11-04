/// Errors shown to the user, as codes rather than text so the domain stays
/// language-free. They are turned into a sentence in the user's language by
/// `errorMessage()` (lib/l10n/error_messages.dart).
enum AppError implements Exception {
  amountMin,
  amountMax,
  balanceNegative,
  accountRequired,
  categoryRequired,
  dateRequired,
  timeRequired,
  referenceAmountRequired,
  nameRequired,
  budgetNameRequired,
  reminderNameRequired,
  iconRequired,
  colorRequired,
  currencyRequired,
  commentRequired,
  sameAccounts,
  convertedAmountMin,
  insufficientBalance,
  accountNotFound,
  transactionNotFound,
}
