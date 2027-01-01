import 'dart:typed_data';

import 'package:bmi_calculator/features/bmi/data/models/bmi_history.dart';
import 'package:bmi_calculator/features/bmi/data/repositories/history_repository.dart';
import 'package:bmi_calculator/features/bmi/presentation/widgets/history_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'support/test_app.dart';

void main() {
  for (final locale in ['en', 'ar']) {
    testWidgets('measure, save and find it in the history ($locale)', (
      tester,
    ) async {
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(BMIHistoryAdapter());
      }
      // The real repository, on a database kept in memory.
      await Hive.openBox<BMIHistory>(
        HistoryRepository.boxName,
        bytes: Uint8List(0),
      );
      addTearDown(Hive.close);

      final env = await TestEnvironment.create(
        tester,
        locale: locale,
        repository: HistoryRepository(),
      );
      final l10n = env.l10n;
      await env.startApp(location: '/splash');
      await env.settle(15);

      await tester.tap(find.text(l10n.female), warnIfMissed: false);
      for (var i = 0; i < 5; i++) {
        await tester.tap(find.bySemanticsLabel(l10n.increase(l10n.weight)));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.tap(
        find.text(l10n.calculate.toUpperCase()),
        warnIfMissed: false,
      );
      await env.settle();
      expect(find.text(l10n.resultNormal.toUpperCase()), findsOneWidget);
      final bmi = locale == 'en' ? '20.1' : '٢٠٫١';
      expect(find.text(bmi), findsOneWidget);

      await tester.ensureVisible(find.text(l10n.save));
      await tester.tap(find.text(l10n.save));
      await env.settle(50);
      await tester.ensureVisible(find.text(l10n.recalculate.toUpperCase()));
      await tester.tap(
        find.text(l10n.recalculate.toUpperCase()),
        warnIfMissed: false,
      );
      await env.settle();

      await tester.tap(find.byTooltip(l10n.history));
      await env.settle();
      final card = tester.widget<HistoryCard>(find.byType(HistoryCard));
      expect(card.item.weight, 65);
      expect(
        find.descendant(of: find.byType(HistoryCard), matching: find.text(bmi)),
        findsOneWidget,
      );
    });
  }
}
