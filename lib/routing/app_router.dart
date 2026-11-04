import 'package:expense_tracker/common/widgets/animations.dart';
import 'package:expense_tracker/features/account/presentation/account_screen.dart';
import 'package:expense_tracker/features/account/presentation/add_account_screen.dart';
import 'package:expense_tracker/features/account/presentation/default_account_screen.dart';
import 'package:expense_tracker/features/authentication/data/auth_repository.dart';
import 'package:expense_tracker/features/authentication/presentation/auth_screen.dart';
import 'package:expense_tracker/features/budget/domain/budget.dart';
import 'package:expense_tracker/features/budget/presentation/add_budget_screen.dart';
import 'package:expense_tracker/features/budget/presentation/budgets_screen.dart';
import 'package:expense_tracker/features/category/domain/category_args.dart';
import 'package:expense_tracker/features/category/presentation/add_category_screen.dart';
import 'package:expense_tracker/features/category/presentation/categories_screen.dart';
import 'package:expense_tracker/features/category/presentation/select_category_screen.dart';
import 'package:expense_tracker/features/currency/presentation/currency_screen.dart';
import 'package:expense_tracker/features/currency/presentation/currency_screen_args.dart';
import 'package:expense_tracker/features/currency/presentation/default_currency_screen.dart';
import 'package:expense_tracker/features/debts/domain/debt.dart';
import 'package:expense_tracker/features/debts/presentation/add_debt_screen.dart';
import 'package:expense_tracker/features/debts/presentation/debt_details_screen.dart';
import 'package:expense_tracker/features/debts/presentation/debts_screen.dart';
import 'package:expense_tracker/features/goals/domain/savings_goal.dart';
import 'package:expense_tracker/features/goals/presentation/add_goal_screen.dart';
import 'package:expense_tracker/features/goals/presentation/goal_details_screen.dart';
import 'package:expense_tracker/features/home/presentation/home_screen.dart';
import 'package:expense_tracker/features/lock/presentation/pin_setup_screen.dart';
import 'package:expense_tracker/features/onboarding/presentation/onboarding_screen.dart';
import 'package:expense_tracker/features/overview/presentation/overview_screen.dart';
import 'package:expense_tracker/features/profile/presentation/profile_screen.dart';
import 'package:expense_tracker/features/recurring/domain/recurring_transaction.dart';
import 'package:expense_tracker/features/recurring/presentation/edit_recurring_screen.dart';
import 'package:expense_tracker/features/recurring/presentation/recurring_screen.dart';
import 'package:expense_tracker/features/reminder/domain/reminder.dart';
import 'package:expense_tracker/features/reminder/presentation/add_reminder_screen.dart';
import 'package:expense_tracker/features/reminder/presentation/reminder_screen.dart';
import 'package:expense_tracker/features/settings/presentation/appearance_screen.dart';
import 'package:expense_tracker/features/settings/presentation/settings_screen.dart';
import 'package:expense_tracker/features/subscriptions/presentation/subscriptions_screen.dart';
import 'package:expense_tracker/features/transaction/presentation/all_transactions_screen.dart';
import 'package:expense_tracker/features/transaction/presentation/transaction_details_screen.dart';
import 'package:expense_tracker/features/transaction/presentation/transaction_screen.dart';
import 'package:expense_tracker/features/transfer/domain/transfer.dart';
import 'package:expense_tracker/features/transfer/presentation/new_tranfer_screen.dart';
import 'package:expense_tracker/features/transfer/presentation/transfer_history_screen.dart';
import 'package:expense_tracker/models/account.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:expense_tracker/persistence/hive_data_store.dart';
import 'package:expense_tracker/persistence/session.dart';
import 'package:expense_tracker/routing/animated_branch_container.dart';
import 'package:expense_tracker/routing/application_screen.dart';
import 'package:expense_tracker/routing/go_router_refresh_listenable_stream.dart';
import 'package:expense_tracker/routing/session_loading_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

enum AppRoute {
  onboarding,
  authentication,
  defaultCurrency,
  defaultAccount,
  home,
  transaction,
  categories,
  reminders,
  addReminder,
  selectCategory,
  addCategory,
  currency,
  accounts,
  newAccount,
  transferHistory,
  newTransfer,
  settings,
  budgets,
  newBudget,
  allTransactions,
  appearance,
  recurring,
  editRecurring,
  goal,
  goalDetails,
  debts,
  debt,
  debtDetails,
  subscriptions,
  transactionDetails,
  pinSetup,
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _homeNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'homeNavigatorKey',
);
final _profileNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'profileNavigaorKey',
);

/// Where the app must go from [path], or null to stay.
String? appRedirect({
  required String? signedInUid,
  required String? sessionUid,
  required bool wasOnboarded,
  required bool didAddFirstAccount,
  required String path,
}) {
  // Signed in, but their data is still being opened / synced.
  if (signedInUid != null && sessionUid != signedInUid) {
    return path == '/loading' ? null : '/loading';
  }

  if (signedInUid == null) {
    // Someone already used the app here: straight to sign-in.
    if (wasOnboarded) return path == '/auth' ? null : '/auth';
    return path == '/' || path == '/auth' ? null : '/';
  }

  final isOnSetupFlow =
      path == '/default-currency' || path == '/default-account';
  if (!didAddFirstAccount) {
    return isOnSetupFlow ? null : '/default-currency';
  }

  final isOnMainApp =
      path.startsWith('/home') ||
      path.startsWith('/overview') ||
      path.startsWith('/wallet') ||
      path.startsWith('/profile') ||
      path.startsWith('/transaction');
  return isOnMainApp ? null : '/home';
}

/// Onboarding, sign-in, loading, setup and the app replace one another
/// (go, not push), which showed as a cut. They fade through instead: the old
/// screen first disappears behind the background colour, then the new one
/// appears, growing slightly into place (no two screens mixed halfway).
Page<void> fadeThroughPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 500),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (reduceMotion(context)) return child;
      final cover = CurvedAnimation(
        parent: animation,
        curve: const Interval(0, 0.35, curve: Curves.easeOut),
      );
      final content = CurvedAnimation(
        parent: animation,
        curve: const Interval(0.3, 1, curve: Curves.easeOutCubic),
      );
      return Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            child: FadeTransition(
              opacity: cover,
              child: ColoredBox(
                color: Theme.of(context).scaffoldBackgroundColor,
              ),
            ),
          ),
          FadeTransition(
            opacity: content,
            child: ScaleTransition(
              scale: Tween(begin: 0.96, end: 1.0).animate(content),
              child: child,
            ),
          ),
        ],
      );
    },
  );
}

final goRouterProvider = Provider<GoRouter>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  final dataStore = ref.watch(dataStoreProvider);
  final refresh = RouterRefresh(ref, authRepository.authStateChanges());
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/',
    navigatorKey: _rootNavigatorKey,
    redirect: (context, state) => appRedirect(
      signedInUid: authRepository.currentUser?.uid,
      sessionUid: ref.read(sessionProvider),
      wasOnboarded: dataStore.wasOnboarded,
      didAddFirstAccount: dataStore.didAddFirstAccount(),
      path: state.uri.path,
    ),
    refreshListenable: refresh,
    routes: [
      GoRoute(
        path: '/',
        name: AppRoute.onboarding.name,
        pageBuilder: (context, state) =>
            fadeThroughPage(state, const OnboardingScreen()),
      ),
      GoRoute(
        path: '/loading',
        pageBuilder: (context, state) =>
            fadeThroughPage(state, const SessionLoadingScreen()),
      ),
      GoRoute(
        path: '/auth',
        name: AppRoute.authentication.name,
        pageBuilder: (context, state) => fadeThroughPage(state, AuthScreen()),
      ),
      GoRoute(
        path: '/default-currency',
        name: AppRoute.defaultCurrency.name,
        pageBuilder: (context, state) =>
            fadeThroughPage(state, DefaultCurrencyScreen()),
      ),
      GoRoute(
        path: '/default-account',
        name: AppRoute.defaultAccount.name,
        pageBuilder: (context, state) =>
            fadeThroughPage(state, DefaultAccountScreen()),
      ),
      StatefulShellRoute(
        pageBuilder: (context, state, navigationShell) => fadeThroughPage(
          state,
          ApplicationScreen(navigationShell: navigationShell),
        ),
        // Like indexedStack (every tab kept alive), with a cross-fade.
        navigatorContainerBuilder: (context, navigationShell, children) =>
            AnimatedBranchContainer(
              currentIndex: navigationShell.currentIndex,
              children: children,
            ),
        branches: [
          StatefulShellBranch(
            navigatorKey: _homeNavigatorKey,
            routes: [
              GoRoute(
                path: '/home',
                name: AppRoute.home.name,
                builder: (context, state) => HomeScreen(),
                routes: [
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: 'transactions',
                    name: AppRoute.allTransactions.name,
                    builder: (context, state) => const AllTransactionsScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/overview',
                builder: (context, state) => OverviewScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/wallet',
                name: AppRoute.budgets.name,
                builder: (context, state) => const BudgetsScreen(),
                routes: [
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: 'goal',
                    name: AppRoute.goal.name,
                    pageBuilder: (context, state) => MaterialPage(
                      fullscreenDialog: true,
                      child: AddGoalScreen(goal: state.extra as SavingsGoal?),
                    ),
                  ),
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: 'goal-details',
                    name: AppRoute.goalDetails.name,
                    builder: (context, state) =>
                        GoalDetailsScreen(goalId: state.extra as String),
                  ),
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: 'budget',
                    name: AppRoute.newBudget.name,
                    pageBuilder: (context, state) => MaterialPage(
                      fullscreenDialog: true,
                      child: AddBudgetScreen(budget: state.extra as Budget?),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _profileNavigatorKey,
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => ProfileScreen(),
                routes: [
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: 'accounts',
                    name: AppRoute.accounts.name,
                    builder: (context, state) => AccountScreen(),
                    routes: [
                      GoRoute(
                        parentNavigatorKey: _rootNavigatorKey,
                        path: 'new-account',
                        name: AppRoute.newAccount.name,
                        pageBuilder: (context, state) {
                          final account = state.extra as Account?;
                          return MaterialPage(
                            fullscreenDialog: true,
                            child: AddAccountScreen(account: account),
                          );
                        },
                      ),
                      GoRoute(
                        parentNavigatorKey: _rootNavigatorKey,
                        path: 'transfer-history',
                        name: AppRoute.transferHistory.name,
                        builder: (context, state) => TransferHistoryScreen(),
                      ),
                      GoRoute(
                        parentNavigatorKey: _rootNavigatorKey,
                        path: 'add-transfer',
                        name: AppRoute.newTransfer.name,
                        pageBuilder: (context, state) {
                          final transfer = state.extra as Transfer?;
                          return MaterialPage(
                            fullscreenDialog: true,
                            child: NewTransferScreen(transfer: transfer),
                          );
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: 'subscriptions',
                    name: AppRoute.subscriptions.name,
                    builder: (context, state) => const SubscriptionsScreen(),
                  ),
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: 'debts',
                    name: AppRoute.debts.name,
                    builder: (context, state) => const DebtsScreen(),
                    routes: [
                      GoRoute(
                        parentNavigatorKey: _rootNavigatorKey,
                        path: 'edit',
                        name: AppRoute.debt.name,
                        // A Debt to edit, or the direction of a new one.
                        pageBuilder: (context, state) => MaterialPage(
                          fullscreenDialog: true,
                          child: switch (state.extra) {
                            final Debt debt => AddDebtScreen(debt: debt),
                            final DebtDirection direction => AddDebtScreen(
                              direction: direction,
                            ),
                            _ => const AddDebtScreen(),
                          },
                        ),
                      ),
                      GoRoute(
                        parentNavigatorKey: _rootNavigatorKey,
                        path: 'details',
                        name: AppRoute.debtDetails.name,
                        builder: (context, state) =>
                            DebtDetailsScreen(debtId: state.extra as String),
                      ),
                    ],
                  ),
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: 'recurring',
                    name: AppRoute.recurring.name,
                    builder: (context, state) => const RecurringScreen(),
                    routes: [
                      GoRoute(
                        parentNavigatorKey: _rootNavigatorKey,
                        path: 'edit',
                        name: AppRoute.editRecurring.name,
                        builder: (context, state) => EditRecurringScreen(
                          series: state.extra as RecurringTransaction,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: 'categories',
                    name: AppRoute.categories.name,
                    builder: (context, state) => CategoriesScreen(),
                  ),
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: 'reminders',
                    name: AppRoute.reminders.name,
                    builder: (context, state) => ReminderScreen(),
                    routes: [
                      GoRoute(
                        parentNavigatorKey: _rootNavigatorKey,
                        path: 'new-reminder',
                        name: AppRoute.addReminder.name,
                        pageBuilder: (context, state) {
                          final reminder = state.extra as Reminder?;
                          return MaterialPage(
                            fullscreenDialog: true,
                            child: AddReminderScreen(reminder: reminder),
                          );
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: 'settings',
                    name: AppRoute.settings.name,
                    builder: (context, state) => SettingsScreen(),
                    routes: [
                      GoRoute(
                        parentNavigatorKey: _rootNavigatorKey,
                        path: 'pin',
                        name: AppRoute.pinSetup.name,
                        builder: (context, state) =>
                            PinSetupScreen(mode: state.extra as PinSetupMode),
                      ),
                      GoRoute(
                        parentNavigatorKey: _rootNavigatorKey,
                        path: 'appearance',
                        name: AppRoute.appearance.name,
                        builder: (context, state) => const AppearanceScreen(),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/transaction-details',
        name: AppRoute.transactionDetails.name,
        builder: (context, state) =>
            TransactionDetailsScreen(transactionId: state.extra as String),
      ),
      GoRoute(
        path: '/transaction',
        name: AppRoute.transaction.name,
        pageBuilder: (context, state) => MaterialPage(
          fullscreenDialog: true,
          // A Transaction as extra opens it for editing; a frequency starts
          // a new recurring one.
          child: TransactionScreen(
            transaction: state.extra is Transaction
                ? state.extra as Transaction
                : null,
            initialRepeat: state.extra is RecurrenceFrequency
                ? state.extra as RecurrenceFrequency
                : null,
            initialType: state.extra is TransactionType
                ? state.extra as TransactionType
                : null,
          ),
        ),
        routes: [
          GoRoute(
            path: 'select-category',
            name: AppRoute.selectCategory.name,
            builder: (context, state) => SelectCategoryScreen(),
            routes: [
              GoRoute(
                path: 'add-category',
                name: AppRoute.addCategory.name,
                pageBuilder: (context, state) {
                  final args = state.extra as CategoryArgs;
                  return MaterialPage(
                    fullscreenDialog: true,
                    child: AddCategoryScreen(args: args),
                  );
                },
                routes: [
                  GoRoute(
                    path: 'currency',
                    name: AppRoute.currency.name,
                    builder: (context, state) {
                      final extra = state.extra as CurrencyScreenArgs?;
                      return CurrencyScreen(
                        args: extra ?? CurrencyScreenArgs(),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
