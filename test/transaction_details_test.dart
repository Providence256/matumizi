import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:matumizi/src/common_widgets/skeleton.dart';
import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/features/transaction/data/attachment_repository.dart';
import 'package:matumizi/src/features/account/application/accounts_service.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/transaction/data/transaction_repository.dart';
import 'package:matumizi/src/features/transaction/presentation/transaction_details_screen.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/photo_viewer.dart';
import 'package:matumizi/src/features/sync/application/attachment_sync.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'helpers/l10n.dart';

final eur = Currency(code: 'EUR', name: 'Euro', symbol: '€');
final usd = Currency(code: 'USD', name: 'US Dollar', symbol: '\$');

/// A 1x1 transparent PNG.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

const food = Category(
  id: 'food',
  title: 'Food',
  iconName: AppAssets.food,
  iconColor: Colors.green,
  categoryType: TransactionType.expense,
);

Transaction lunch({List<String> images = const []}) => Transaction(
  id: 't1',
  categoryId: 'food',
  type: TransactionType.expense,
  date: DateTime(2026, 10, 20, 12, 30),
  accountId: 'main',
  accountCurrency: eur,
  transactionCurrency: usd,
  amountInTransactionCurr: 25,
  amountInAccountCurr: 21.5,
  comment: 'Lunch with the team',
  images: images,
);

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('details_test');
    await Directory('${dir.path}/attachments').create();
    await File('${dir.path}/attachments/receipt.png').writeAsBytes(_png);
  });
  tearDown(() => dir.delete(recursive: true));

  /// [download]: how a photo missing here is fetched from the cloud.
  Widget app(
    Stream<List<Transaction>> transactions, {
    Future<bool> Function(String path)? download,
  }) {
    final router = GoRouter(
      initialLocation: '/details',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(),
          routes: [
            GoRoute(
              path: 'details',
              builder: (_, _) =>
                  const TransactionDetailsScreen(transactionId: 't1'),
            ),
          ],
        ),
      ],
    );
    return ProviderScope(
      overrides: [
        transactionListProvider.overrideWith((ref) => transactions),
        categoriesListProvider.overrideWith((ref) => Stream.value([food])),
        accountByIdProvider.overrideWith(
          (ref, id) => Account(
            id: 'main',
            name: 'Main account',
            currency: eur,
            iconName: AppAssets.moneyBag,
            iconColor: Colors.blue,
          ),
        ),
        attachmentRepositoryProvider.overrideWithValue(
          AttachmentRepository(dir),
        ),
        if (download != null)
          attachmentAvailableProvider.overrideWith(
            (ref, path) => download(path),
          ),
      ],
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
  }

  testWidgets('shows a skeleton while loading', (tester) async {
    await tester.pumpWidget(app(const Stream.empty()));
    await tester.pump();
    expect(find.byType(SkeletonDetails), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('shows everything about the transaction', (tester) async {
    await tester.pumpWidget(app(Stream.value([lunch()])));
    await tester.pumpAndSettle();

    expect(find.text('Food'), findsOneWidget);
    expect(find.text('- € 21.50'), findsOneWidget);
    // Paid in dollars from a euro account.
    expect(find.text('${en.originalAmount} : \$ 25.00'), findsOneWidget);
    expect(find.text(en.expenseLabel), findsOneWidget);
    expect(
      find.text(
        '${DateFormat.yMMMMEEEEd().format(DateTime(2026, 10, 20))} · 12:30',
      ),
      findsOneWidget,
    );
    expect(find.text('Main account'), findsOneWidget);
    expect(find.text('Lunch with the team'), findsOneWidget);
    // No photos: no photo section.
    expect(find.text(en.photos), findsNothing);
  });

  testWidgets('photos open full screen; a missing one says so', (tester) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        Stream.value([
          lunch(images: ['attachments/receipt.png', 'attachments/gone.png']),
        ]),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(en.photos), findsOneWidget);
    // Decoding the files is real I/O.
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(MissingPhoto), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(en.photoCounter(1, 2)));
    await tester.pumpAndSettle();
    expect(find.byType(PhotoViewer), findsOneWidget);
    expect(find.text(en.photoCounter(1, 2)), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text(en.photoCounter(2, 2)), findsOneWidget);

    await tester.tap(find.byTooltip(en.close));
    await tester.pumpAndSettle();
    expect(find.byType(PhotoViewer), findsNothing);
  });

  testWidgets('a photo from another phone shows once downloaded', (
    tester,
  ) async {
    final downloaded = Completer<bool>();
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        Stream.value([
          lunch(images: ['attachments/theirs.png']),
        ]),
        download: (_) => downloaded.future,
      ),
    );
    await tester.pump();
    // The tile's label (« 1 of 1 ») and the loading one are merged.
    expect(find.bySemanticsLabel(RegExp(en.photoLoading)), findsOneWidget);

    await tester.runAsync(
      () => File('${dir.path}/attachments/theirs.png').writeAsBytes(_png),
    );
    downloaded.complete(true);
    await tester.pump();
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(MissingPhoto), findsNothing);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('a photo that cannot be downloaded says so', (tester) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        Stream.value([
          lunch(images: ['attachments/theirs.png']),
        ]),
        download: (_) async => false,
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.byType(MissingPhoto), findsOneWidget);
    expect(find.text(en.photoMissing), findsOneWidget);
  });

  testWidgets('skeletons stay still when animations are off', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Scaffold(body: SkeletonList()),
        ),
      ),
    );
    // Nothing keeps animating: settles at once.
    await tester.pumpAndSettle();
    expect(find.byType(SkeletonTransactionTile), findsWidgets);
  });
}
