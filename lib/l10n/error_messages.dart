import 'package:expense_tracker/core/domain/app_error.dart';
import 'package:expense_tracker/features/authentication/data/auth_repository.dart';
import 'package:expense_tracker/features/category/presentation/category_save_provider.dart';
import 'package:expense_tracker/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';

/// The sentence to show the user for [error], in their language.
String errorMessage(Object error, AppLocalizations l10n) {
  return switch (error) {
    AppError.amountMin => l10n.errorAmountMin,
    AppError.amountMax => l10n.errorAmountMax,
    AppError.balanceNegative => l10n.errorBalanceNegative,
    AppError.accountRequired => l10n.errorAccountRequired,
    AppError.categoryRequired => l10n.errorCategoryRequired,
    AppError.dateRequired => l10n.errorDateRequired,
    AppError.timeRequired => l10n.errorTimeRequired,
    AppError.referenceAmountRequired => l10n.errorReferenceAmountRequired,
    AppError.nameRequired => l10n.errorNameRequired,
    AppError.budgetNameRequired => l10n.errorBudgetNameRequired,
    AppError.reminderNameRequired => l10n.errorReminderNameRequired,
    AppError.iconRequired => l10n.errorIconRequired,
    AppError.colorRequired => l10n.errorColorRequired,
    AppError.currencyRequired => l10n.errorCurrencyRequired,
    AppError.commentRequired => l10n.errorCommentRequired,
    AppError.sameAccounts => l10n.errorSameAccounts,
    AppError.convertedAmountMin => l10n.errorConvertedAmountMin,
    AppError.insufficientBalance => l10n.errorInsufficientBalance,
    AppError.accountNotFound => l10n.errorAccountNotFound,
    AppError.transactionNotFound => l10n.errorTransactionNotFound,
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
      AuthErrorCode.other => l10n.authErrorGeneric,
    },
    // Unexpected errors: the details help while developing, but a user
    // only needs to know it failed.
    _ => kDebugMode ? '${l10n.errorGeneric}\n$error' : l10n.errorGeneric,
  };
}
