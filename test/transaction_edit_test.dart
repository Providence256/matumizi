// Reading StateNotifier.state from outside the class is fine in tests.
// ignore_for_file: invalid_use_of_protected_member

import 'package:matumizi/src/features/account/data/account_adapter.dart';
import 'package:matumizi/src/features/category/data/category_adapter.dart';
import 'package:matumizi/src/features/currency/data/currency_adapter.dart';
import 'package:matumizi/src/features/transaction/data/transaction_adapter.dart';
import 'dart:io';

import 'package:matumizi/src/features/transaction/data/attachment_repository.dart';
import 'package:matumizi/src/features/account/data/account_repository.dart';
import 'package:matumizi/src/features/budget/application/budget_alert_service.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/transaction/data/transaction_repository.dart';
import 'package:matumizi/src/features/transaction/presentation/transaction_save_notifier.dart';
import 'package:matumizi/src/features/review/application/review_service.dart';
import 'package:matumizi/src/features/transaction/data/transaction_type_adapter.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/utils/local_storage/adapters/color_adapter.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/features/transaction/presentation/transaction_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matumizi/src/utils/id_generator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:path/path.dart' as p;

import 'helpers/fake_review.dart';
import 'helpers/l10n.dart';

final usd = Currency(code: 'USD', name: 'US Dollar', symbol: '\$');
final eur = Currency(code: 'EUR', name: 'Euro', symbol: '€');

Account account(String id, double balance, Currency currency) => Account(
  id: id,
  name: id,
  currency: currency,
  balance: balance,
  iconName: 'icon',
  iconColor: Colors.blue,
);

const food = Category(
  id: 'food',
  title: 'Food',
  iconName: 'food.svg',
  iconColor: Colors.green,
  categoryType: TransactionType.expense,
);
const salary = Category(
  id: 'salary',
  title: 'Salary',
  iconName: 'salary.svg',
  iconColor: Colors.purple,
  categoryType: TransactionType.income,
);

void main() {
  late Directory dir;
  late Box<Account> accountBox;
  late Box<Transaction> transactionBox;
  late AccountRepository accountRepo;
  late TransactionRepository transactionRepo;
  late AttachmentRepository attachments;
  late TransactionSaveController notifier;
  var nextId = 0;

  /// [budgetAlerts]: none by default.
  TransactionSaveController saveController({
    BudgetAlertService? budgetAlerts,
    ReviewService? review,
  }) {
    final container = ProviderContainer(
      overrides: [
        reviewServiceProvider.overrideWithValue(review),
        transactionRepositoryProvider.overrideWithValue(transactionRepo),
        accountsRepositoryProvider.overrideWithValue(accountRepo),
        attachmentRepositoryProvider.overrideWithValue(attachments),
        idGeneratorProvider.overrideWithValue(() => 'tx${nextId++}'),
        budgetAlertServiceProvider.overrideWithValue(
          budgetAlerts ??
              BudgetAlertService(
                budgets: () => const [],
                rates: () => const {},
                notify: (_) async {},
              ),
        ),
      ],
    );
    addTearDown(container.dispose);
    // Auto-disposed otherwise: nothing else listens to it here.
    container.listen(transactionSaveProvider, (_, _) {});
    return container.read(transactionSaveProvider.notifier);
  }

  setUpAll(() {
    Hive.registerAdapter(AccountAdapter());
    Hive.registerAdapter(CurrencyAdapter());
    Hive.registerAdapter(ColorAdapter());
    Hive.registerAdapter(TransactionTypeAdapter());
    Hive.registerAdapter(CategoryAdapter());
    Hive.registerAdapter(TransactionAdapter());
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('hive_tx_test');
    Hive.init(dir.path);
    accountBox = await Hive.openBox<Account>('accounts');
    transactionBox = await Hive.openBox<Transaction>('transactions');
    accountRepo = AccountRepository(accountBox);
    transactionRepo = TransactionRepository(transactionBox);
    attachments = AttachmentRepository(Directory(p.join(dir.path, 'docs')));
    notifier = saveController();

    await accountBox.add(account('main', 1000, usd));
    await accountBox.add(account('savings', 500, usd));
    await accountBox.add(account('euro', 100, eur));
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await dir.delete(recursive: true);
  });

  Account stored(String id) => accountRepo.getById(id)!;
  double balanceOf(String id) => stored(id).balance;

  Future<Transaction> create({
    double amount = 100,
    TransactionType type = TransactionType.expense,
    String accountId = 'main',
    List<String> images = const [],
  }) async {
    await notifier.saveTransaction(
      TransactionFormData(
        amount: amount,
        account: stored(accountId),
        category: type == TransactionType.expense ? food : salary,
        date: DateTime(2026, 10, 20),
        transactionType: type,
        imagePaths: images,
      ),
    );
    expect(notifier.state.hasError, isFalse, reason: '${notifier.state}');
    return transactionBox.values.last;
  }

  /// Edits [transaction] through the same path as the edit screen.
  Future<void> edit(
    Transaction transaction,
    TransactionFormData Function(TransactionFormData) change,
  ) async {
    final form = TransactionFormData.fromTransaction(
      transaction,
      account: accountRepo.getById(transaction.accountId),
      category: transaction.type == TransactionType.expense ? food : salary,
    );
    await notifier.saveTransaction(change(form));
  }

  test(
    'a new transaction may ask for a review, an edit or a failure not',
    () async {
      final review = CountingReviewService();
      notifier = saveController(review: review);

      final tx = await create(amount: 100);
      expect(review.moments, 1);

      await edit(tx, (f) => f.copyWith(amount: 120));
      expect(review.moments, 1, reason: 'edit');

      // An account that no longer exists: the save fails.
      await accountBox.clear();
      await notifier.saveTransaction(
        TransactionFormData(
          amount: 10,
          account: account('gone', 0, usd),
          category: food,
          date: DateTime(2026, 10, 20),
          transactionType: TransactionType.expense,
        ),
      );
      expect(notifier.state.hasError, isTrue);
      expect(review.moments, 1, reason: 'failure');
    },
  );

  test('changing the amount only applies the difference', () async {
    final tx = await create(amount: 100);
    expect(balanceOf('main'), 900);

    await edit(tx, (f) => f.copyWith(amount: 250, comment: 'groceries'));

    expect(notifier.state.hasError, isFalse);
    expect(balanceOf('main'), 750);
    expect(transactionBox.length, 1);
    final updated = transactionBox.values.single;
    expect(updated.id, tx.id);
    expect(updated.amountInAccountCurr, 250);
    expect(updated.comment, 'groceries');
  });

  test('switching expense to income moves the balance both ways', () async {
    final tx = await create(amount: 100);

    await edit(
      tx,
      (f) => f
          .copyWith(transactionType: TransactionType.income)
          .copyWith(category: salary),
    );

    // 1000 - 100 (expense) undone, + 100 (income).
    expect(balanceOf('main'), 1100);
  });

  test('moving to another account restores the first one', () async {
    final tx = await create(amount: 100);

    await edit(tx, (f) => f.copyWith(account: stored('savings')));

    expect(balanceOf('main'), 1000);
    expect(balanceOf('savings'), 400);
    expect(transactionBox.values.single.accountId, 'savings');
  });

  test('a failed edit leaves balances and record untouched', () async {
    final tx = await create(amount: 100);
    // The target account disappears before the edit is saved.
    final gone = stored('savings');
    await accountRepo.deleteAccount(gone);

    await edit(tx, (f) => f.copyWith(account: gone, amount: 300));

    expect(notifier.state.hasError, isTrue);
    expect(balanceOf('main'), 900);
    expect(transactionBox.values.single.amountInAccountCurr, 100);
    expect(transactionBox.values.single.accountId, 'main');
  });

  test('editing keeps the recorded converted amount', () async {
    // Paid 10 EUR from the USD account; it cost 11.50 USD that day.
    await notifier.saveTransaction(
      TransactionFormData(
        amount: 10,
        referenceAmount: 11.5,
        currency: eur,
        account: stored('main'),
        category: food,
        date: DateTime(2026, 10, 20),
      ),
    );
    final tx = transactionBox.values.single;
    expect(balanceOf('main'), 988.5);

    final form = TransactionFormData.fromTransaction(
      tx,
      account: stored('main'),
      category: food,
    );
    expect(form.amount, 10);
    expect(form.referenceAmount, 11.5);
    expect(form.currency, eur);

    await notifier.saveTransaction(form.copyWith(comment: 'lunch'));
    expect(balanceOf('main'), 988.5);
    expect(transactionBox.values.single.amountInTransactionCurr, 10);
  });

  test('delete gives the amount back and removes attachments', () async {
    final picked = File(p.join(dir.path, 'receipt.jpg'))
      ..writeAsStringSync('img');
    final image = await attachments.import(picked.path);
    final tx = await create(amount: 100, images: [image]);
    expect(balanceOf('main'), 900);

    await notifier.deleteTransaction(tx);

    expect(balanceOf('main'), 1000);
    expect(transactionBox.isEmpty, isTrue);
    expect(File(attachments.resolve(image)).existsSync(), isFalse);
  });

  test('deleting an income takes it back out of the balance', () async {
    final tx = await create(amount: 300, type: TransactionType.income);
    expect(balanceOf('main'), 1300);

    await notifier.deleteTransaction(tx);
    expect(balanceOf('main'), 1000);
  });

  test('an image removed while editing is deleted only on save', () async {
    final picked = File(p.join(dir.path, 'a.jpg'))..writeAsStringSync('a');
    final kept = await attachments.import(picked.path);
    final removed = await attachments.import(picked.path);
    final tx = await create(images: [kept, removed]);

    await edit(tx, (f) => f.copyWith(imagePaths: [kept]));

    expect(transactionBox.values.single.images, [kept]);
    expect(File(attachments.resolve(kept)).existsSync(), isTrue);
    expect(File(attachments.resolve(removed)).existsSync(), isFalse);
  });

  test('editing a deleted transaction reports an error', () async {
    final tx = await create();
    await transactionRepo.delete(tx.id);

    await edit(tx, (f) => f.copyWith(amount: 5));

    expect(notifier.state.hasError, isTrue);
    expect(transactionBox.isEmpty, isTrue);
  });

  test('saving an expense triggers budget alerts once per threshold', () async {
    final alerts = <String>[];
    final withAlerts = saveController(
      budgetAlerts: BudgetAlertService(
        budgets: () => [
          Budget(
            id: 'groceries',
            name: 'Groceries',
            amount: 150,
            currency: usd,
            period: BudgetPeriod.monthly,
            categoryIds: const ['food'],
            createdAt: DateTime(2026),
          ),
        ],
        rates: () => const {},
        notify: (alert) async => alerts.add(alert.title(en)),
        clock: () => DateTime(2026, 10, 21),
      ),
    );

    Future<void> spend(double amount) => withAlerts.saveTransaction(
      TransactionFormData(
        amount: amount,
        account: stored('main'),
        category: food,
        date: DateTime(2026, 10, 20),
      ),
    );

    await spend(100); // 67%
    expect(alerts, isEmpty);
    await spend(30); // 87%
    expect(alerts, ['Budget almost used: Groceries']);
    await spend(10); // 93%, still a warning: no repeat
    expect(alerts, hasLength(1));
    await spend(20); // 107%
    expect(alerts.last, 'Budget exceeded: Groceries');
    expect(alerts, hasLength(2));
  });
}
