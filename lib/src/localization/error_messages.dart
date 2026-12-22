import 'package:matumizi/src/exceptions/app_exception.dart';
import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:matumizi/src/features/category/presentation/category_save_provider.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:flutter/foundation.dart';

/// The sentence to show the user for [error], in their language.
String errorMessage(Object error, AppLocalizations l10n) {
  return switch (error) {
    AppException.amountMin => l10n.errorAmountMin,
    AppException.amountMax => l10n.errorAmountMax,
    AppException.balanceNegative => l10n.errorBalanceNegative,
    AppException.accountRequired => l10n.errorAccountRequired,
    AppException.categoryRequired => l10n.errorCategoryRequired,
    AppException.dateRequired => l10n.errorDateRequired,
    AppException.timeRequired => l10n.errorTimeRequired,
    AppException.referenceAmountRequired => l10n.errorReferenceAmountRequired,
    AppException.nameRequired => l10n.errorNameRequired,
    AppException.budgetNameRequired => l10n.errorBudgetNameRequired,
    AppException.reminderNameRequired => l10n.errorReminderNameRequired,
    AppException.iconRequired => l10n.errorIconRequired,
    AppException.colorRequired => l10n.errorColorRequired,
    AppException.currencyRequired => l10n.errorCurrencyRequired,
    AppException.sameAccounts => l10n.errorSameAccounts,
    AppException.convertedAmountMin => l10n.errorConvertedAmountMin,
    AppException.insufficientBalance => l10n.errorInsufficientBalance,
    AppException.accountNotFound => l10n.errorAccountNotFound,
    AppException.transactionNotFound => l10n.errorTransactionNotFound,
    CategoryInUseException(:final transactionCount) => l10n.errorCategoryInUse(
      transactionCount,
    ),
    AuthException(:final code) => switch (code) {
      AuthErrorCode.invalidCredentials => l10n.authErrorInvalidCredentials,
      AuthErrorCode.emailInUse => l10n.authErrorEmailInUse,
      AuthErrorCode.invalidEmail => l10n.authErrorInvalidEmail,
      AuthErrorCode.weakPassword => l10n.authErrorWeakPassword,
      AuthErrorCode.userDisabled => l10n.authErrorUserDisabled,
      AuthErrorCode.tooManyRequests => l10n.authErrorTooManyRequests,
      AuthErrorCode.network => l10n.authErrorNetwork,
      AuthErrorCode.differentSignInMethod =>
        l10n.authErrorDifferentSignInMethod,
      AuthErrorCode.wrongAccount => l10n.authErrorWrongGoogleAccount,
      // Never shown: closing the Google sheet is not an error.
      AuthErrorCode.cancelled => l10n.authErrorGeneric,
      AuthErrorCode.other => l10n.authErrorGeneric,
    },
    // Unexpected errors: the details help while developing, but a user
    // only needs to know it failed.
    _ => kDebugMode ? '${l10n.errorGeneric}\n$error' : l10n.errorGeneric,
  };
}
