import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:shimmer/shimmer.dart';
import 'package:bmi_calculator/core/services/haptic_service.dart';
import 'package:bmi_calculator/core/services/share_service.dart';
import 'package:bmi_calculator/core/services/sound_service.dart';
import 'package:bmi_calculator/core/theme/app_theme.dart';
import 'package:bmi_calculator/core/utils/number_formatter.dart';
import 'package:bmi_calculator/core/widgets/animated_background.dart';
import 'package:bmi_calculator/core/widgets/pressable.dart';
import 'package:bmi_calculator/features/bmi/data/models/bmi_history.dart';
import 'package:bmi_calculator/features/bmi/domain/history_range.dart';
import 'package:bmi_calculator/features/bmi/presentation/bmi_category_l10n.dart';
import 'package:bmi_calculator/features/bmi/presentation/providers/bmi_providers.dart';
import 'package:bmi_calculator/features/bmi/presentation/widgets/bmi_chart.dart';
import 'package:bmi_calculator/features/bmi/presentation/widgets/bmi_statistics_card.dart';
import 'package:bmi_calculator/features/bmi/presentation/widgets/history_card.dart';
import 'package:bmi_calculator/l10n/generated/app_localizations.dart';
import 'package:bmi_calculator/shared/widgets/confirm_dialog.dart';

/// Asks, then deletes every measurement.
Future<void> confirmClearHistory(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  ref.read(hapticServiceProvider).heavyImpact();
  ref.read(soundServiceProvider).playWarning();
  final confirmed = await confirmAction(
    context,
    title: l10n.clearHistory,
    message: l10n.clearHistoryConfirm,
    confirmLabel: l10n.delete,
  );
  if (!confirmed || !context.mounted) return;
  await ref.read(historyRepositoryProvider).clearHistory();
  ref.invalidate(historyProvider);
  if (context.mounted) showMessage(context, l10n.historyCleared);
}

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  /// Rows added each time the end of the list is reached.
  static const int pageSize = 50;

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  int _visibleCount = HistoryScreen.pageSize;

  /// Dismissed rows, hidden at once while the database catches up.
  final Set<String> _deletedIds = {};

  void _tapFeedback() {
    ref.read(hapticServiceProvider).lightImpact();
    ref.read(soundServiceProvider).playTap();
  }

  Future<void> _export(BuildContext buttonContext) async {
    final l10n = AppLocalizations.of(context)!;
    final origin = globalRectOf(buttonContext);
    _tapFeedback();
    try {
      final history = await ref.read(historyProvider.future);
      if (history.isEmpty) {
        if (mounted) showMessage(context, l10n.noHistory);
        return;
      }
      final csv = await ref.read(historyRepositoryProvider).exportToCSV();
      await ref
          .read(shareServiceProvider)
          .shareFile(
            utf8.encode(csv),
            name: 'bmi_history.csv',
            mimeType: 'text/csv',
            text: l10n.shareHistoryText,
            origin: origin,
          );
    } catch (error) {
      debugPrint('Export failed: $error');
      if (mounted) showMessage(context, l10n.exportFailed, isError: true);
    }
  }

  Future<bool> _confirmDelete() {
    final l10n = AppLocalizations.of(context)!;
    return confirmAction(
      context,
      title: l10n.deleteRecordTitle,
      message: l10n.deleteRecordConfirm,
      confirmLabel: l10n.delete,
    );
  }

  Future<void> _delete(BMIHistory item) async {
    setState(() => _deletedIds.add(item.id));
    ref.read(hapticServiceProvider).mediumImpact();
    await ref.read(historyRepositoryProvider).deleteResult(item.id);
    ref.invalidate(historyProvider);
  }

  String _shareText(BMIHistory item) {
    final l10n = AppLocalizations.of(context)!;
    return l10n.shareText(
      context.digits(item.bmi.toStringAsFixed(1)),
      item.category.label(l10n),
    );
  }

  Future<void> _showOptions(BMIHistory item) async {
    final l10n = AppLocalizations.of(context)!;
    final text = _shareText(item);
    _tapFeedback();
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(text),
                subtitle: switch (describeMeasurement(context, item)) {
                  final details? => Text(details),
                  null => null,
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.share_rounded),
                title: Text(l10n.share),
                onTap: () async {
                  final origin = globalRectOf(sheet);
                  Navigator.pop(sheet);
                  try {
                    await ref
                        .read(shareServiceProvider)
                        .shareText(text, origin: origin);
                  } catch (error) {
                    debugPrint('Sharing failed: $error');
                    if (mounted) {
                      showMessage(context, l10n.shareFailed, isError: true);
                    }
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.copy_rounded),
                title: Text(l10n.copy),
                onTap: () async {
                  Navigator.pop(sheet);
                  await Clipboard.setData(ClipboardData(text: text));
                  if (mounted) showMessage(context, l10n.copied);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_rounded),
                iconColor: context.palette.obese,
                textColor: context.palette.obese,
                title: Text(l10n.delete),
                onTap: () async {
                  Navigator.pop(sheet);
                  if (await _confirmDelete() && mounted) await _delete(item);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final all = ref.watch(historyProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(l10n.history),
        leading: context.canPopRoute
            ? Bounce(
                child: IconButton(
                  tooltip: l10n.back,
                  icon: const Icon(Icons.arrow_back_ios_new_rounded),
                  onPressed: () {
                    _tapFeedback();
                    context.pop();
                  },
                ),
              )
            : null,
        actions: [
          Builder(
            builder: (buttonContext) => Bounce(
              child: IconButton(
                tooltip: l10n.exportCsv,
                icon: const Icon(Icons.download_rounded),
                onPressed: () => _export(buttonContext),
              ),
            ),
          ),
          Bounce(
            child: IconButton(
              tooltip: l10n.clearHistory,
              icon: Icon(
                Icons.delete_sweep_rounded,
                color: context.palette.obese,
              ),
              onPressed: () => confirmClearHistory(context, ref),
            ),
          ),
        ],
      ),
      body: AnimatedBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppTheme.maxContentWidth,
              ),
              child: all.when(
                skipLoadingOnReload: true,
                data: (history) => history.isEmpty
                    ? _Message(
                        animation: 'assets/animations/empty_history.json',
                        title: l10n.noHistory,
                        body: l10n.calculateBmiPrompt,
                      )
                    : _buildHistory(l10n),
                loading: () => const _LoadingList(),
                error: (error, _) {
                  debugPrint('Could not load history: $error');
                  return _Message(
                    animation: 'assets/animations/error.json',
                    title: l10n.historyLoadFailed,
                    action: Bounce(
                      child: FilledButton.icon(
                        onPressed: () => ref.invalidate(historyProvider),
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text(l10n.retry),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHistory(AppLocalizations l10n) {
    final items = (ref.watch(filteredHistoryProvider).valueOrNull ?? const [])
        .where((item) => !_deletedIds.contains(item.id))
        .toList();
    final statistics = ref.watch(bmiStatisticsProvider);
    final count = math.min(_visibleCount, items.length);

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.axis == Axis.vertical &&
            notification.metrics.extentAfter < 400 &&
            _visibleCount < items.length) {
          setState(() => _visibleCount += HistoryScreen.pageSize);
        }
        return false;
      },
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            sliver: SliverList.list(
              children: [
                if (items.length >= 2) ...[
                  BMIChart(
                    history: items,
                  ).animate().fadeIn().slideY(begin: -0.1),
                  const SizedBox(height: 12),
                ],
                if (items.isNotEmpty) ...[
                  BMIStatisticsCard(
                    statistics: statistics,
                  ).animate().fadeIn(delay: AppAnimations.stagger),
                  const SizedBox(height: 12),
                ],
                const _RangeFilter(),
              ],
            ),
          ),
          if (items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text(
                  l10n.noResultsInRange,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyLarge(
                    context.isArabic,
                    context.palette.textSecondary,
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              sliver: SliverList.builder(
                itemCount: count,
                itemBuilder: (context, index) => _buildRow(items[index], index),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRow(BMIHistory item, int index) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      key: ValueKey(item.id),
      padding: const EdgeInsets.only(bottom: 12),
      child:
          Dismissible(
                key: ValueKey('dismiss-${item.id}'),
                direction: DismissDirection.endToStart,
                confirmDismiss: (_) => _confirmDelete(),
                onDismissed: (_) => _delete(item),
                background: Container(
                  alignment: AlignmentDirectional.centerEnd,
                  padding: const EdgeInsetsDirectional.only(end: 24),
                  decoration: BoxDecoration(
                    color: AppColors.errorSurface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    Icons.delete_rounded,
                    color: Colors.white,
                    semanticLabel: l10n.delete,
                  ),
                ),
                child: HistoryCard(
                  item: item,
                  onOptions: () => _showOptions(item),
                ),
              )
              // Rows further down appear at once when scrolled to.
              .animate(delay: AppAnimations.stagger * (index < 8 ? index : 0))
              .fadeIn()
              .slideX(
                begin: Directionality.of(context) == TextDirection.rtl
                    ? -0.2
                    : 0.2,
                curve: AppAnimations.defaultCurve,
              ),
    );
  }
}

extension on BuildContext {
  bool get canPopRoute => ModalRoute.of(this)?.canPop ?? false;
}

class _RangeFilter extends ConsumerWidget {
  const _RangeFilter();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final selected = ref.watch(historyRangeProvider);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      children: [
        for (final range in HistoryRange.values)
          ChoiceChip(
            label: Text(switch (range) {
              HistoryRange.week => l10n.filterWeek,
              HistoryRange.month => l10n.filterMonth,
              HistoryRange.threeMonths => l10n.filterThreeMonths,
              HistoryRange.all => l10n.filterAll,
            }),
            selected: range == selected,
            showCheckmark: false,
            backgroundColor: palette.surface,
            selectedColor: palette.accent,
            labelStyle: AppTypography.bodyMedium(
              context.isArabic,
              range == selected ? palette.surface : palette.textPrimary,
            ),
            onSelected: (_) {
              ref.read(historyRangeProvider.notifier).state = range;
              ref.read(hapticServiceProvider).lightImpact();
              ref.read(soundServiceProvider).playTap();
            },
          ),
      ],
    );
  }
}

/// Centred animation with text, for the empty and error states.
class _Message extends StatelessWidget {
  const _Message({
    required this.animation,
    required this.title,
    this.body,
    this.action,
  });

  final String animation;
  final String title;
  final String? body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isArabic = context.isArabic;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            ExcludeSemantics(
              child: Lottie.asset(
                animation,
                width: 180,
                height: 180,
                animate: !context.reduceMotion,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.titleLarge(isArabic, palette.textPrimary),
            ),
            if (body case final body?) ...[
              const SizedBox(height: 8),
              Text(
                body,
                textAlign: TextAlign.center,
                style: AppTypography.bodyLarge(isArabic, palette.textSecondary),
              ),
            ],
            if (action case final action?) ...[
              const SizedBox(height: 20),
              action,
            ],
          ],
        ),
      ),
    ).animate().fadeIn();
  }
}

/// Placeholder rows shown while the history loads.
class _LoadingList extends StatelessWidget {
  const _LoadingList();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final rows = ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        for (final height in const [200.0, 90.0, 90.0, 90.0, 90.0])
          Container(
            height: height,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
      ],
    );
    return Semantics(
      label: AppLocalizations.of(context)!.loading,
      child: context.reduceMotion
          ? rows
          : Shimmer.fromColors(
              baseColor: palette.surface,
              highlightColor: palette.surfaceVariant,
              child: rows,
            ),
    );
  }
}
