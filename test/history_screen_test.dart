import 'dart:convert';

import 'package:bmi_calculator/features/bmi/presentation/widgets/bmi_chart.dart';
import 'package:bmi_calculator/features/bmi/presentation/widgets/bmi_statistics_card.dart';
import 'package:bmi_calculator/features/bmi/presentation/widgets/history_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';

import 'support/test_app.dart';

void main() {
  final now = DateTime.now();
  final items = [
    measurement(21, date: now.subtract(const Duration(days: 1)), id: 'new'),
    measurement(26, date: now.subtract(const Duration(days: 20)), id: 'mid'),
    measurement(31, date: now.subtract(const Duration(days: 200)), id: 'old'),
  ];

  FakeHistoryRepository repositoryOf(TestEnvironment env) =>
      env.history as FakeHistoryRepository;

  List<String> shownIds(WidgetTester tester) => [
    for (final card in tester.widgetList<HistoryCard>(find.byType(HistoryCard)))
      card.item.id,
  ];

  testWidgets('an empty history shows an animation and a prompt', (
    tester,
  ) async {
    final env = await TestEnvironment.create(tester);
    await env.startApp(location: '/history');
    expect(find.byType(Lottie), findsOneWidget);
    expect(find.text(env.l10n.noHistory), findsOneWidget);
    expect(find.text(env.l10n.calculateBmiPrompt), findsOneWidget);
    expect(find.byType(BMIStatisticsCard), findsNothing);
  });

  testWidgets('lists the newest first, with a chart and a summary', (
    tester,
  ) async {
    final env = await TestEnvironment.create(tester, history: items);
    await env.startApp(location: '/history');
    expect(shownIds(tester), ['new', 'mid', 'old']);
    expect(find.byType(BMIChart), findsOneWidget);
    final stats = tester
        .widget<BMIStatisticsCard>(find.byType(BMIStatisticsCard))
        .statistics;
    expect(stats.highest, 31);
    expect(stats.lowest, 21);
    expect(stats.average, 26);
    expect(stats.totalCount, 3);
  });

  testWidgets('the period applies to the list and the summary', (tester) async {
    final env = await TestEnvironment.create(tester, history: items);
    await env.startApp(location: '/history');
    await tester.tap(find.text(env.l10n.filterMonth));
    await env.settle(12);
    expect(shownIds(tester), ['new', 'mid']);
    expect(
      tester
          .widget<BMIStatisticsCard>(find.byType(BMIStatisticsCard))
          .statistics
          .highest,
      26,
    );
  });

  testWidgets('a period without results says so', (tester) async {
    final env = await TestEnvironment.create(tester, history: [items.last]);
    await env.startApp(location: '/history');
    await tester.tap(find.text(env.l10n.filterWeek));
    await env.settle(12);
    expect(find.text(env.l10n.noResultsInRange), findsOneWidget);
  });

  testWidgets('swiping deletes after a confirmation', (tester) async {
    final env = await TestEnvironment.create(tester, history: items);
    await env.startApp(location: '/history');

    await tester.fling(
      find.byType(HistoryCard).first,
      const Offset(-300, 0),
      900,
    );
    await env.settle(10);
    await tester.tap(find.text(env.l10n.cancel));
    await env.settle(10);
    expect(shownIds(tester), ['new', 'mid', 'old']);

    await tester.fling(
      find.byType(HistoryCard).first,
      const Offset(-300, 0),
      900,
    );
    await env.settle(10);
    await tester.tap(find.widgetWithText(FilledButton, env.l10n.delete));
    await env.settle();
    expect(shownIds(tester), ['mid', 'old']);
    expect(repositoryOf(env).items.map((e) => e.id), isNot(contains('new')));
  });

  testWidgets('holding a record offers to share, copy and delete it', (
    tester,
  ) async {
    final env = await TestEnvironment.create(tester, history: items);
    await env.startApp(location: '/history');
    Future<void> choose(String option) async {
      await tester.longPress(find.byType(HistoryCard).first);
      await env.settle(8);
      await tester.tap(find.text(option));
      await env.settle(8);
    }

    await choose(env.l10n.share);
    expect(env.share.texts.single, contains('21.0'));
    await choose(env.l10n.copy);
    expect(env.clipboard, contains('21.0'));
    await choose(env.l10n.delete);
    await tester.tap(find.widgetWithText(FilledButton, env.l10n.delete));
    await env.settle();
    expect(shownIds(tester), ['mid', 'old']);
  });

  testWidgets('exports every record as CSV', (tester) async {
    final env = await TestEnvironment.create(tester, history: items);
    await env.startApp(location: '/history');
    await tester.tap(find.byTooltip(env.l10n.exportCsv));
    await env.settle(5);
    final file = env.share.files.single;
    expect(file.name, 'bmi_history.csv');
    expect(file.mimeType, 'text/csv');
    expect(const LineSplitter().convert(utf8.decode(file.bytes)), hasLength(4));
  });

  testWidgets('clears everything after a confirmation', (tester) async {
    final env = await TestEnvironment.create(tester, history: items);
    await env.startApp(location: '/history');
    await tester.tap(find.byTooltip(env.l10n.clearHistory));
    await env.settle(8);
    expect(repositoryOf(env).items, hasLength(3));
    await tester.tap(find.widgetWithText(FilledButton, env.l10n.delete));
    await env.settle();
    expect(repositoryOf(env).items, isEmpty);
    expect(find.text(env.l10n.noHistory), findsOneWidget);
  });

  testWidgets('loads a long history fifty at a time', (tester) async {
    final env = await TestEnvironment.create(
      tester,
      history: [
        for (var i = 0; i < 120; i++)
          measurement(
            22,
            date: now.subtract(Duration(hours: i)),
            id: '$i',
          ),
      ],
    );
    await env.startApp(location: '/history');
    SliverList list() => tester.widget<SliverList>(
      find.byWidgetPredicate(
        (w) => w is SliverList && w.delegate is SliverChildBuilderDelegate,
      ),
    );
    int? rows() => list().delegate.estimatedChildCount;
    expect(rows(), 50);
    for (var i = 0; i < 40 && rows() != 120; i++) {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -700));
      await env.settle(3);
    }
    expect(rows(), 120);
  });

  testWidgets('a failure can be retried', (tester) async {
    final repository = FakeHistoryRepository(items)..error = StateError('disk');
    final env = await TestEnvironment.create(tester, repository: repository);
    await env.startApp(location: '/history');
    expect(find.text(env.l10n.historyLoadFailed), findsOneWidget);
    repository.error = null;
    await tester.tap(find.text(env.l10n.retry));
    await env.settle();
    expect(shownIds(tester), hasLength(3));
  });
}
