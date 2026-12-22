// Every collection a user has in Firestore, under users/<uid>/.
// Must match UserSync.allCollections in the app (checked by
// test/delete_account_page_test.dart).
export const USER_COLLECTIONS = [
  'accounts',
  'categories',
  'transactions',
  'transfers',
  'budgets',
  'reminders',
  'recurring',
  'goals',
  'goalContributions',
  'debts',
  'debtPayments',
  'settings',
];
