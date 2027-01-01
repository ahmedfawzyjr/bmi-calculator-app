import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screenshot/screenshot.dart';
import 'package:bmi_calculator/core/services/haptic_service.dart';
import 'package:bmi_calculator/core/services/share_service.dart';
import 'package:bmi_calculator/core/services/sound_service.dart';
import 'package:bmi_calculator/core/theme/app_theme.dart';
import 'package:bmi_calculator/core/utils/number_formatter.dart';
import 'package:bmi_calculator/core/widgets/animated_background.dart';
import 'package:bmi_calculator/core/widgets/pressable.dart';
import 'package:bmi_calculator/core/widgets/glass_card.dart';
import 'package:bmi_calculator/core/widgets/pulse_button.dart';
import 'package:bmi_calculator/features/bmi/data/models/bmi_history.dart';
import 'package:bmi_calculator/features/bmi/domain/bmi_category.dart';
import 'package:bmi_calculator/features/bmi/domain/calculator_brain.dart';
import 'package:bmi_calculator/features/bmi/domain/gender.dart';
import 'package:bmi_calculator/features/bmi/presentation/bmi_category_l10n.dart';
import 'package:bmi_calculator/features/bmi/presentation/providers/bmi_providers.dart';
import 'package:bmi_calculator/features/bmi/presentation/widgets/bmi_gauge.dart';
import 'package:bmi_calculator/features/bmi/presentation/widgets/bmi_range_bar.dart';
import 'package:bmi_calculator/features/bmi/presentation/widgets/body_figure_icon.dart';
import 'package:bmi_calculator/l10n/generated/app_localizations.dart';
import 'package:bmi_calculator/shared/widgets/confirm_dialog.dart';

/// Measurement passed from the input page to the result page.
@immutable
class ResultArguments {
  const ResultArguments({
    required this.calculation,
    required this.gender,
    required this.age,
  });

  final Calculate calculation;
  final Gender gender;
  final int age;
}

class ResultPage extends ConsumerStatefulWidget {
  const ResultPage({super.key, required this.arguments});

  final ResultArguments arguments;

  @override
  ConsumerState<ResultPage> createState() => ResultPageState();
}

@visibleForTesting
class ResultPageState extends ConsumerState<ResultPage> {
  /// Pulling the page down this far and letting go closes it.
  static const double _dismissDistance = 80;

  /// BMI-for-age charts apply below this age.
  static const int _adultAge = 20;

  final ConfettiController confetti = ConfettiController(
    duration: const Duration(seconds: 3),
  );
  final ScreenshotController _screenshot = ScreenshotController();
  bool _saved = false;
  bool _pulledDown = false;

  /// Latest saved measurement when the page opened. Saving the current result
  /// does not replace it, so the comparison stays meaningful.
  BMIHistory? _previous;

  Calculate get _calculation => widget.arguments.calculation;
  BMICategory get _category => _calculation.getCategory();

  @override
  void initState() {
    super.initState();
    final sound = ref.read(soundServiceProvider);
    final haptics = ref.read(hapticServiceProvider);
    if (_category == BMICategory.normal) {
      sound.playSuccess();
      haptics.successNotification();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !context.reduceMotion) confetti.play();
      });
    } else {
      sound.playWarning();
      haptics.mediumImpact();
    }
    _loadPrevious();
  }

  Future<void> _loadPrevious() async {
    try {
      final history = await ref.read(historyProvider.future);
      if (mounted) setState(() => _previous = history.firstOrNull);
    } catch (error) {
      // The comparison is optional; the history page reports storage errors.
      debugPrint('Could not load the previous measurement: $error');
    }
  }

  @override
  void dispose() {
    confetti.dispose();
    super.dispose();
  }

  String _shareText(AppLocalizations l10n) => l10n.shareText(
    context.digits(_calculation.result()),
    _category.label(l10n),
  );

  Future<void> _save() async {
    setState(() => _saved = true);
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    ref.read(hapticServiceProvider).mediumImpact();
    ref.read(soundServiceProvider).playTap();
    await ref
        .read(historyRepositoryProvider)
        .addResult(
          BMIHistory(
            id: now.microsecondsSinceEpoch.toString(),
            bmi: _calculation.bmiValue,
            category: _category,
            date: now,
            gender: widget.arguments.gender,
            height: _calculation.height,
            weight: _calculation.weight,
          ),
        );
    ref.invalidate(historyProvider);
    if (mounted) showMessage(context, l10n.resultSaved);
  }

  Future<void> _share(BuildContext buttonContext) async {
    final l10n = AppLocalizations.of(context)!;
    final text = _shareText(l10n);
    final origin = globalRectOf(buttonContext);
    final service = ref.read(shareServiceProvider);
    ref.read(hapticServiceProvider).mediumImpact();
    ref.read(soundServiceProvider).playTap();
    try {
      final image = await _screenshot.capture(pixelRatio: 3);
      if (image == null) {
        await service.shareText(text, origin: origin);
      } else {
        await service.shareFile(
          image,
          name: 'bmi_result.png',
          mimeType: 'image/png',
          text: text,
          origin: origin,
        );
      }
    } catch (error) {
      debugPrint('Sharing failed: $error');
      if (mounted) showMessage(context, l10n.shareFailed, isError: true);
    }
  }

  Future<void> _copy() async {
    final l10n = AppLocalizations.of(context)!;
    await Clipboard.setData(ClipboardData(text: _calculation.result()));
    ref.read(hapticServiceProvider).lightImpact();
    if (mounted) showMessage(context, l10n.copied);
  }

  void _close() {
    ref.read(soundServiceProvider).playTap();
    ref.read(hapticServiceProvider).lightImpact();
    context.pop();
  }

  bool _onScroll(ScrollNotification notification) {
    // Ignore the scrolling of anything nested in the page.
    if (notification.depth != 0) return false;
    final isDragging =
        notification is ScrollUpdateNotification &&
        notification.dragDetails != null;
    if (isDragging) {
      _pulledDown = notification.metrics.pixels < -_dismissDistance;
    } else if (_pulledDown) {
      _pulledDown = false;
      _close();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(l10n.yourResult),
        leading: Bounce(
          child: IconButton(
            tooltip: l10n.back,
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: _close,
          ),
        ),
      ),
      body: AnimatedBackground(
        child: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppTheme.maxContentWidth,
                  ),
                  child: NotificationListener<ScrollNotification>(
                    onNotification: _onScroll,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      child: _buildContent(l10n),
                    ),
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: confetti,
                blastDirectionality: BlastDirectionality.explosive,
                numberOfParticles: 50,
                emissionFrequency: 0.01,
                maxBlastForce: 20,
                minBlastForce: 5,
                colors: const [
                  AppColors.hotPink,
                  AppColors.electricCyan,
                  AppColors.neonGreen,
                  Colors.white,
                  Colors.yellow,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: BMIGauge(bmiValue: _calculation.bmiValue, category: _category),
        ).animate().fadeIn(delay: 200.ms),
        Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Screenshot(
                controller: _screenshot,
                child: DecoratedBox(
                  // Gives the shared image an opaque background.
                  decoration: BoxDecoration(
                    gradient: context.palette.backgroundGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: _buildCard(l10n),
                ),
              ),
            )
            .animate()
            .fadeIn(delay: 300.ms)
            .slideY(begin: 0.05, curve: AppAnimations.defaultCurve),
        _buildActions(l10n).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2),
        PulseButton(
          text: l10n.recalculate,
          isPulsing: false,
          onTap: _close,
        ).animate().fadeIn(delay: 700.ms).slideY(begin: 0.2),
      ],
    );
  }

  Widget _buildCard(AppLocalizations l10n) {
    final palette = context.palette;
    final isArabic = context.isArabic;
    final categoryColor = palette.category(_category);
    final tips = _category.tips(l10n);
    final previous = _previous;
    final bodyStyle = AppTypography.bodyLarge(isArabic, palette.textPrimary);

    return GlassCard(
      glowColor: categoryColor,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ExcludeSemantics(
                child: BodyFigureIcon(
                  category: _category,
                  color: categoryColor,
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  _category.label(l10n).toUpperCase(),
                  style: AppTypography.headlineLarge(isArabic, categoryColor),
                ),
              ),
            ],
          ).animate().fadeIn(delay: 400.ms).scaleXY(begin: 0.8),
          Semantics(
            label: l10n.bmiLabel,
            value: context.digits(_calculation.result()),
            hint: l10n.doubleTapToCopy,
            excludeSemantics: true,
            onLongPress: _copy,
            child: GestureDetector(
              onDoubleTap: _copy,
              child: FittedBox(
                child: Text(
                  context.digits(_calculation.result()),
                  style: AppTypography.displayLarge(
                    isArabic,
                    palette.textPrimary,
                  ).copyWith(height: 1.1),
                ),
              ),
            ),
          ).animate().scaleXY(
            begin: 0.5,
            delay: 400.ms,
            duration: 800.ms,
            curve: Curves.elasticOut,
          ),
          BMIRangeBar(bmi: _calculation.bmiValue),
          const SizedBox(height: 12),
          Text(
            '${l10n.normalRange} ${context.digits(l10n.normalRangeValue)}',
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium(isArabic, palette.textSecondary),
          ),
          if (previous != null) ...[
            const SizedBox(height: 12),
            _Comparison(previous: previous.bmi, current: _calculation.bmiValue),
          ],
          const SizedBox(height: 12),
          Text(
            _category.advice(l10n),
            textAlign: TextAlign.center,
            style: bodyStyle,
          ),
          if (widget.arguments.age < _adultAge) ...[
            const SizedBox(height: 12),
            Text(
              context.digits(l10n.childNote),
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium(isArabic, palette.overweight),
            ),
          ],
          if (tips.isNotEmpty)
            Material(
              type: MaterialType.transparency,
              child: ExpansionTile(
                shape: const Border(),
                leading: const Icon(Icons.health_and_safety_outlined),
                title: Text(l10n.recommendations, style: bodyStyle),
                children: [
                  for (final tip in tips)
                    ListTile(
                      dense: true,
                      leading: Icon(
                        Icons.check_circle_outline_rounded,
                        color: palette.normal,
                      ),
                      title: Text(
                        context.digits(tip),
                        style: AppTypography.bodyMedium(
                          isArabic,
                          palette.textPrimary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActions(AppLocalizations l10n) {
    final palette = context.palette;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
    );
    const padding = EdgeInsets.symmetric(vertical: 14, horizontal: 8);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Bounce(
              child: FilledButton.icon(
                onPressed: _saved ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: palette.surface,
                  foregroundColor: palette.textPrimary,
                  disabledBackgroundColor: palette.surface,
                  disabledForegroundColor: palette.normal,
                  side: BorderSide(color: palette.glassBorder),
                  shape: shape,
                  padding: padding,
                ),
                icon: AnimatedSwitcher(
                  duration: AppAnimations.normal,
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: Icon(
                    _saved ? Icons.check_circle_rounded : Icons.save_rounded,
                    key: ValueKey(_saved),
                  ),
                ),
                label: Text(_saved ? l10n.saved : l10n.save),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Builder(
              builder: (buttonContext) => Bounce(
                child: OutlinedButton.icon(
                  onPressed: () => _share(buttonContext),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: palette.surface,
                    foregroundColor: palette.textPrimary,
                    side: BorderSide(
                      color: palette.category(_category),
                      width: 1.5,
                    ),
                    shape: shape,
                    padding: padding,
                  ),
                  icon: const Icon(Icons.share_rounded),
                  label: Text(l10n.share),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Change since the last saved measurement. The arrow shows the direction and
/// the colour shows whether it leads towards the healthy range.
class _Comparison extends StatelessWidget {
  const _Comparison({required this.previous, required this.current});

  final double previous;
  final double current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final isArabic = context.isArabic;
    final delta = current - previous;
    final isSame = delta.abs() < 0.05;
    final progress =
        Calculate.distanceFromHealthy(previous) -
        Calculate.distanceFromHealthy(current);
    final (color, note) = switch (progress) {
      > 0.05 => (palette.normal, l10n.improving),
      < -0.05 => (palette.obese, l10n.worsening),
      _ => (palette.textSecondary, null),
    };

    return MergeSemantics(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!isSame)
                Icon(
                  delta > 0
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded,
                  color: color,
                ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  isSame
                      ? l10n.sameAsLast
                      : l10n.comparedToLast(
                          NumberFormatter.signed(delta, isArabic: isArabic),
                        ),
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium(
                    isArabic,
                    color,
                  ).copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          if (note != null)
            Text(
              note,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium(isArabic, palette.textSecondary),
            ),
        ],
      ),
    );
  }
}
