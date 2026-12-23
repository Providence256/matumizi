part of 'demo_seed.dart';

extension _DemoPlans on DemoSeed {
  /// Budget, goal, debts, reminders and recurring payments.
  Future<void> _seedPlans(String Function(String title) category) async {
    final t = _texts;
    await BudgetRepository(_store.box(HiveDataStore.budgetBoxName)).save(
      Budget(
        id: 'demo-budget',
        name: t.groceriesBudget,
        amount: 200,
        currency: DemoSeed.usd,
        period: BudgetPeriod.monthly,
        categoryIds: [
          category(_l10n.categoryFood),
          category(_l10n.categoryGroceries),
        ],
        createdAt: _day(60),
      ),
    );

    final goals = GoalsRepository(
      _store.box(HiveDataStore.goalBoxName),
      _store.box(HiveDataStore.goalContributionBoxName),
    );
    await goals.saveGoal(
      SavingsGoal(
        id: 'demo-goal',
        name: t.phoneGoal,
        target: 600,
        currency: DemoSeed.usd,
        deadline: DateTime(_now.year, _now.month + 5),
        color: const Color(0xFF00897B),
        createdAt: _day(45),
      ),
    );
    for (final (i, (amount, daysAgo)) in [(150.0, 30), (120.0, 5)].indexed) {
      await goals.addContribution(
        GoalContribution(
          id: 'demo-contribution$i',
          goalId: 'demo-goal',
          amount: amount,
          date: _day(daysAgo),
        ),
      );
    }

    final debts = DebtsRepository(
      _store.box(HiveDataStore.debtBoxName),
      _store.box(HiveDataStore.debtPaymentBoxName),
    );
    await debts.saveDebt(
      Debt(
        id: 'demo-lent',
        direction: DebtDirection.lent,
        person: 'Patrick',
        amount: 150,
        currency: DemoSeed.usd,
        date: _day(20),
        dueDate: _day(-10),
        note: t.lentNote,
        createdAt: _day(20),
      ),
    );
    await debts.addPayment(
      DebtPayment(
        id: 'demo-payment',
        debtId: 'demo-lent',
        amount: 50,
        date: _day(4),
      ),
    );
    await debts.saveDebt(
      Debt(
        id: 'demo-borrowed',
        direction: DebtDirection.borrowed,
        person: 'Neema',
        amount: 200000,
        currency: DemoSeed.cdf,
        date: _day(35),
        dueDate: _day(-25),
        note: t.borrowedNote,
        createdAt: _day(35),
      ),
    );

    final reminders = ReminderRepository(
      _store.box(HiveDataStore.reminderBoxName),
    );
    await reminders.addOrEditReminder(
      Reminder(
        id: 'demo-reminder1',
        name: t.electricity,
        option: FrequencyOptions.once,
        date: _day(-3),
        time: const TimeOfDay(hour: 9, minute: 0),
        comment: t.electricityNote,
        isActive: true,
      ),
    );
    await reminders.addOrEditReminder(
      Reminder(
        id: 'demo-reminder2',
        name: t.savingsReminder,
        option: FrequencyOptions.monthly,
        date: _day(-8),
        time: const TimeOfDay(hour: 18, minute: 30),
        comment: t.savingsReminderNote,
        isActive: true,
      ),
    );

    final recurring = RecurringRepository(
      _store.box(HiveDataStore.recurringBoxName),
    );
    for (final (id, title, amount, note) in [
      ('demo-rent', _l10n.categoryHouseRent, 300.0, t.rent),
      ('demo-tv', _l10n.categoryStreaming, 15.0, t.tv),
    ]) {
      await recurring.save(
        RecurringTransaction(
          id: id,
          type: TransactionType.expense,
          amountInAccountCurr: amount,
          accountId: 'bank',
          accountCurrency: DemoSeed.usd,
          categoryId: category(title),
          comment: note,
          frequency: RecurrenceFrequency.monthly,
          interval: 1,
          startDate: DateTime(_now.year, _now.month - 2, 5),
          nextDate: _nextFifth,
        ),
      );
    }
  }
}
