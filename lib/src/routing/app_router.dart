import 'package:matumizi/src/features/account/presentation/account_screen.dart';
import 'package:matumizi/src/features/account/presentation/add_account_screen.dart';
import 'package:matumizi/src/features/account/presentation/default_account_screen.dart';
import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:matumizi/src/features/authentication/presentation/auth_screen.dart';
import 'package:matumizi/src/features/authentication/presentation/verify_email_screen.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/budget/presentation/add_budget_screen.dart';
import 'package:matumizi/src/features/budget/presentation/budgets_screen.dart';
import 'package:matumizi/src/features/category/presentation/category_args.dart';
import 'package:matumizi/src/features/category/presentation/add_category_screen.dart';
import 'package:matumizi/src/features/category/presentation/categories_screen.dart';
import 'package:matumizi/src/features/currency/presentation/currency_screen.dart';
import 'package:matumizi/src/features/currency/presentation/currency_screen_args.dart';
import 'package:matumizi/src/features/currency/presentation/default_currency_screen.dart';
import 'package:matumizi/src/features/debts/domain/debt.dart';
import 'package:matumizi/src/features/debts/presentation/add_debt_screen.dart';
import 'package:matumizi/src/features/debts/presentation/debt_details_screen.dart';
import 'package:matumizi/src/features/debts/presentation/debts_screen.dart';
import 'package:matumizi/src/features/goals/domain/savings_goal.dart';
import 'package:matumizi/src/features/goals/presentation/add_goal_screen.dart';
import 'package:matumizi/src/features/goals/presentation/goal_details_screen.dart';
import 'package:matumizi/src/features/home/presentation/home_screen.dart';
import 'package:matumizi/src/features/lock/presentation/pin_setup_screen.dart';
import 'package:matumizi/src/features/onboarding/presentation/onboarding_screen.dart';
import 'package:matumizi/src/features/overview/presentation/overview_screen.dart';
import 'package:matumizi/src/features/profile/presentation/profile_screen.dart';
import 'package:matumizi/src/features/recurring/domain/recurring_transaction.dart';
import 'package:matumizi/src/features/recurring/presentation/edit_recurring_screen.dart';
import 'package:matumizi/src/features/recurring/presentation/recurring_screen.dart';
import 'package:matumizi/src/features/reminder/domain/reminder.dart';
import 'package:matumizi/src/features/reminder/presentation/add_reminder_screen.dart';
import 'package:matumizi/src/features/reminder/presentation/reminder_screen.dart';
import 'package:matumizi/src/features/about/presentation/about_screen.dart';
import 'package:matumizi/src/features/settings/presentation/appearance_screen.dart';
import 'package:matumizi/src/features/settings/presentation/settings_screen.dart';
import 'package:matumizi/src/features/subscriptions/presentation/subscriptions_screen.dart';
import 'package:matumizi/src/features/transaction/presentation/all_transactions_screen.dart';
import 'package:matumizi/src/features/transaction/presentation/transaction_details_screen.dart';
import 'package:matumizi/src/features/transaction/presentation/transaction_screen.dart';
import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/features/transfer/presentation/new_tranfer_screen.dart';
import 'package:matumizi/src/features/transfer/presentation/transfer_history_screen.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:matumizi/src/common_widgets/tablet_scale.dart';
import 'package:matumizi/src/routing/animated_branch_container.dart';
import 'package:matumizi/src/routing/app_layout.dart';
import 'package:matumizi/src/routing/branch_root.dart';
import 'package:matumizi/src/routing/scaffold_with_nested_navigation.dart';
import 'package:matumizi/src/routing/go_router_refresh_listenable_stream.dart';
import 'package:matumizi/src/routing/session_loading_screen.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:matumizi/src/routing/app_startup_redirect.dart';
import 'package:matumizi/src/routing/fade_through_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _homeNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'homeNavigatorKey',
);
final _profileNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'profileNavigaorKey',
);

final goRouterProvider = Provider<GoRouter>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  final dataStore = ref.watch(dataStoreProvider);
  final refresh = RouterRefresh(ref, authRepository.authStateChanges());
  ref.onDispose(refresh.dispose);
  // On a tablet, the screens opened from a tab stay in it: shown on the
  // right of the tab's main screen (two columns), or in the tab's column
  // next to the rail. On a phone they cover the tabs (and the tab bar).
  final tablet = ref.read(tabletDeviceProvider);
  final inTab = tablet ? null : _rootNavigatorKey;
  // A transaction's details: on a tablet in the Home tab (on the right of
  // Home or of the list it was opened from), on a phone over everything.
  GoRoute transactionDetails(String path) => GoRoute(
    path: path,
    name: AppRoute.transactionDetails.name,
    builder: (context, state) =>
        TransactionDetailsScreen(transactionId: state.extra as String),
  );

  return GoRouter(
    initialLocation: '/',
    navigatorKey: _rootNavigatorKey,
    redirect: (context, state) => appRedirect(
      signedInUid: authRepository.currentUser?.uid,
      emailVerified: authRepository.currentUser?.emailVerified ?? false,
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
        pageBuilder: (context, state) => fadeThroughPage(
          state,
          const TabletColumn(child: OnboardingScreen()),
        ),
      ),
      GoRoute(
        path: '/loading',
        pageBuilder: (context, state) => fadeThroughPage(
          state,
          const TabletColumn(child: SessionLoadingScreen()),
        ),
      ),
      GoRoute(
        path: '/auth',
        name: AppRoute.authentication.name,
        pageBuilder: (context, state) =>
            fadeThroughPage(state, const TabletColumn(child: AuthScreen())),
      ),
      GoRoute(
        path: '/verify-email',
        name: AppRoute.verifyEmail.name,
        pageBuilder: (context, state) => fadeThroughPage(
          state,
          const TabletColumn(child: VerifyEmailScreen()),
        ),
      ),
      GoRoute(
        path: '/default-currency',
        name: AppRoute.defaultCurrency.name,
        pageBuilder: (context, state) => fadeThroughPage(
          state,
          const TabletColumn(child: DefaultCurrencyScreen()),
        ),
      ),
      GoRoute(
        path: '/default-account',
        name: AppRoute.defaultAccount.name,
        pageBuilder: (context, state) => fadeThroughPage(
          state,
          const TabletColumn(child: DefaultAccountScreen()),
        ),
      ),
      StatefulShellRoute(
        pageBuilder: (context, state, navigationShell) => fadeThroughPage(
          state,
          ScaffoldWithNestedNavigation(
            navigationShell: navigationShell,
            // On the left in two columns. Overview has none: it takes both.
            listPanes: const [
              HomeScreen(),
              null,
              BudgetsScreen(),
              ProfileScreen(),
            ],
          ),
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
                builder: (context, state) =>
                    const BranchRoot(child: HomeScreen()),
                routes: [
                  GoRoute(
                    parentNavigatorKey: inTab,
                    path: 'transactions',
                    name: AppRoute.allTransactions.name,
                    builder: (context, state) => const AllTransactionsScreen(),
                  ),
                  if (tablet) transactionDetails('transaction-details'),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/overview',
                builder: (context, state) => const OverviewScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/wallet',
                name: AppRoute.budgets.name,
                builder: (context, state) =>
                    const BranchRoot(child: BudgetsScreen()),
                routes: [
                  GoRoute(
                    parentNavigatorKey: inTab,
                    path: 'goal',
                    name: AppRoute.goal.name,
                    pageBuilder: (context, state) => MaterialPage(
                      fullscreenDialog: true,
                      child: AddGoalScreen(goal: state.extra as SavingsGoal?),
                    ),
                  ),
                  GoRoute(
                    parentNavigatorKey: inTab,
                    path: 'goal-details',
                    name: AppRoute.goalDetails.name,
                    builder: (context, state) =>
                        GoalDetailsScreen(goalId: state.extra as String),
                  ),
                  GoRoute(
                    parentNavigatorKey: inTab,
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
                builder: (context, state) =>
                    const BranchRoot(child: ProfileScreen()),
                routes: [
                  GoRoute(
                    parentNavigatorKey: inTab,
                    path: 'accounts',
                    name: AppRoute.accounts.name,
                    builder: (context, state) => const AccountScreen(),
                    routes: [
                      GoRoute(
                        parentNavigatorKey: inTab,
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
                        parentNavigatorKey: inTab,
                        path: 'transfer-history',
                        name: AppRoute.transferHistory.name,
                        builder: (context, state) =>
                            const TransferHistoryScreen(),
                      ),
                      GoRoute(
                        parentNavigatorKey: inTab,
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
                    parentNavigatorKey: inTab,
                    path: 'subscriptions',
                    name: AppRoute.subscriptions.name,
                    builder: (context, state) => const SubscriptionsScreen(),
                  ),
                  GoRoute(
                    parentNavigatorKey: inTab,
                    path: 'debts',
                    name: AppRoute.debts.name,
                    builder: (context, state) => const DebtsScreen(),
                    routes: [
                      GoRoute(
                        parentNavigatorKey: inTab,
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
                        parentNavigatorKey: inTab,
                        path: 'details',
                        name: AppRoute.debtDetails.name,
                        builder: (context, state) =>
                            DebtDetailsScreen(debtId: state.extra as String),
                      ),
                    ],
                  ),
                  GoRoute(
                    parentNavigatorKey: inTab,
                    path: 'recurring',
                    name: AppRoute.recurring.name,
                    builder: (context, state) => const RecurringScreen(),
                    routes: [
                      GoRoute(
                        parentNavigatorKey: inTab,
                        path: 'edit',
                        name: AppRoute.editRecurring.name,
                        builder: (context, state) => EditRecurringScreen(
                          series: state.extra as RecurringTransaction,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    parentNavigatorKey: inTab,
                    path: 'categories',
                    name: AppRoute.categories.name,
                    builder: (context, state) => const CategoriesScreen(),
                  ),
                  GoRoute(
                    parentNavigatorKey: inTab,
                    path: 'reminders',
                    name: AppRoute.reminders.name,
                    builder: (context, state) => const ReminderScreen(),
                    routes: [
                      GoRoute(
                        parentNavigatorKey: inTab,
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
                    parentNavigatorKey: inTab,
                    path: 'settings',
                    name: AppRoute.settings.name,
                    builder: (context, state) => const SettingsScreen(),
                    routes: [
                      GoRoute(
                        parentNavigatorKey: inTab,
                        path: 'pin',
                        name: AppRoute.pinSetup.name,
                        builder: (context, state) =>
                            PinSetupScreen(mode: state.extra as PinSetupMode),
                      ),
                      GoRoute(
                        parentNavigatorKey: inTab,
                        path: 'appearance',
                        name: AppRoute.appearance.name,
                        builder: (context, state) => const AppearanceScreen(),
                      ),
                    ],
                  ),
                  GoRoute(
                    parentNavigatorKey: inTab,
                    path: 'about',
                    name: AppRoute.about.name,
                    builder: (context, state) => const AboutScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      if (!tablet) transactionDetails('/transaction-details'),
      GoRoute(
        path: '/transaction',
        name: AppRoute.transaction.name,
        pageBuilder: (context, state) => MaterialPage(
          fullscreenDialog: true,
          // A Transaction as extra opens it for editing; a frequency starts
          // a new recurring one.
          child: TabletColumn(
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
        ),
        routes: [
          GoRoute(
            path: 'add-category',
            name: AppRoute.addCategory.name,
            pageBuilder: (context, state) {
              final args = state.extra as CategoryArgs;
              return MaterialPage(
                fullscreenDialog: true,
                child: TabletColumn(child: AddCategoryScreen(args: args)),
              );
            },
            routes: [
              GoRoute(
                path: 'currency',
                name: AppRoute.currency.name,
                builder: (context, state) {
                  final extra = state.extra as CurrencyScreenArgs?;
                  return TabletColumn(
                    child: CurrencyScreen(args: extra ?? CurrencyScreenArgs()),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
