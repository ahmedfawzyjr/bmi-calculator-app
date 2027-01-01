import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:bmi_calculator/core/services/haptic_service.dart';
import 'package:bmi_calculator/core/services/shake_detector.dart';
import 'package:bmi_calculator/core/services/sound_service.dart';
import 'package:bmi_calculator/core/theme/app_theme.dart';
import 'package:bmi_calculator/core/utils/number_formatter.dart';
import 'package:bmi_calculator/core/widgets/animated_3d_card.dart';
import 'package:bmi_calculator/core/widgets/animated_background.dart';
import 'package:bmi_calculator/core/widgets/counter_button.dart';
import 'package:bmi_calculator/core/widgets/glow_icon.dart';
import 'package:bmi_calculator/core/widgets/glow_slider.dart';
import 'package:bmi_calculator/core/widgets/pressable.dart';
import 'package:bmi_calculator/core/widgets/pulse_button.dart';
import 'package:bmi_calculator/features/bmi/domain/calculator_brain.dart';
import 'package:bmi_calculator/features/bmi/domain/gender.dart';
import 'package:bmi_calculator/features/bmi/domain/input_validator.dart';
import 'package:bmi_calculator/features/bmi/presentation/providers/bmi_providers.dart';
import 'package:bmi_calculator/features/bmi/presentation/screens/result_page.dart';
import 'package:bmi_calculator/l10n/generated/app_localizations.dart';
import 'package:bmi_calculator/shared/widgets/confirm_dialog.dart';

class InputPage extends ConsumerStatefulWidget {
  const InputPage({super.key});

  @override
  ConsumerState<InputPage> createState() => _InputPageState();
}

class _InputPageState extends ConsumerState<InputPage>
    with TickerProviderStateMixin {
  /// Fields in order: gender, height, weight, age. Swiping moves between them.
  final List<FocusNode> _fields = List.generate(
    4,
    (i) => FocusNode(debugLabel: 'input field $i'),
  );
  late final AnimationController _genderShake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );
  late final AnimationController _wave = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );
  late final StreamSubscription<void> _deviceShakes;
  bool _resetDialogOpen = false;

  @override
  void initState() {
    super.initState();
    _deviceShakes = ref.read(shakeProvider).listen((_) => _confirmReset());
  }

  @override
  void dispose() {
    _deviceShakes.cancel();
    _genderShake.dispose();
    _wave.dispose();
    for (final node in _fields) {
      node.dispose();
    }
    super.dispose();
  }

  Future<void> _confirmReset() async {
    final isVisible = ModalRoute.of(context)?.isCurrent ?? true;
    if (_resetDialogOpen || !isVisible) return;
    _resetDialogOpen = true;
    final l10n = AppLocalizations.of(context)!;
    ref.read(hapticServiceProvider).mediumImpact();
    final confirmed = await confirmAction(
      context,
      title: l10n.resetTitle,
      message: l10n.resetConfirm,
      confirmLabel: l10n.reset,
    );
    _resetDialogOpen = false;
    if (confirmed && mounted) resetInputs(ref);
  }

  void _moveFocus(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity.abs() < 200) return;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final step = (velocity < 0) != isRtl ? 1 : -1;
    final current = _fields.indexWhere((node) => node.hasFocus);
    final next = current == -1
        ? (step > 0 ? 0 : _fields.length - 1)
        : (current + step).clamp(0, _fields.length - 1);
    _fields[next].requestFocus();
    ref.read(hapticServiceProvider).lightImpact();
  }

  void _selectGender(Gender gender) {
    ref.read(genderProvider.notifier).state = gender;
    ref.read(hapticServiceProvider).mediumImpact();
    ref.read(soundServiceProvider).playTap();
  }

  void _changeCounter(StateProvider<int> provider, int value) {
    final sound = ref.read(soundServiceProvider);
    value > ref.read(provider) ? sound.playIncrement() : sound.playDecrement();
    ref.read(hapticServiceProvider).lightImpact();
    ref.read(provider.notifier).state = value;
  }

  void _open(String path) {
    ref.read(hapticServiceProvider).lightImpact();
    ref.read(soundServiceProvider).playTap();
    context.push(path);
  }

  Future<void> _calculate() async {
    if (_wave.isAnimating) return;
    final l10n = AppLocalizations.of(context)!;
    final gender = ref.read(genderProvider);
    final height = ref.read(heightProvider);
    final weight = ref.read(weightProvider);
    final age = ref.read(ageProvider);

    final validation = InputValidator.validate(
      gender: gender,
      height: height,
      weight: weight,
      age: age,
    );
    if (!validation.isValid) {
      ref.read(soundServiceProvider).playWarning();
      ref.read(hapticServiceProvider).errorNotification();
      _genderShake.forward(from: 0);
      final message = switch (validation.errorMessageKey) {
        'errorInvalidHeight' => l10n.errorInvalidHeight,
        'errorInvalidWeight' => l10n.errorInvalidWeight,
        'errorInvalidAge' => l10n.errorInvalidAge,
        _ => l10n.errorSelectGender,
      };
      showMessage(context, context.digits(message), isError: true);
      return;
    }

    ref.read(soundServiceProvider).playCalculate();
    ref.read(hapticServiceProvider).heavyImpact();
    if (!context.reduceMotion) await _wave.forward(from: 0);
    _wave.reset();
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    context.push(
      '/result',
      extra: ResultArguments(
        calculation: Calculate(height: height, weight: weight),
        gender: gender!,
        age: age,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final gender = ref.watch(genderProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final (glow, gradient, accent) = switch (gender) {
      Gender.male => (
        AppColors.maleBlue,
        AppGradients.maleButton,
        palette.underweight,
      ),
      Gender.female => (
        AppColors.femalePink,
        AppGradients.femaleButton,
        palette.accent,
      ),
      null => (AppColors.hotPink, AppGradients.primaryButton, palette.accent),
    };

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: FittedBox(child: Text(l10n.appTitle)),
        actions: [
          Bounce(
            child: IconButton(
              tooltip: l10n.toggleTheme,
              icon: Icon(
                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              ),
              onPressed: () {
                ref
                    .read(themeProvider.notifier)
                    .setTheme(isDark ? ThemeMode.light : ThemeMode.dark);
                ref.read(hapticServiceProvider).lightImpact();
                ref.read(soundServiceProvider).playTap();
              },
            ),
          ),
          Bounce(
            child: IconButton(
              tooltip: l10n.history,
              icon: const Icon(Icons.history_rounded),
              onPressed: () => _open('/history'),
            ),
          ),
          Bounce(
            child: IconButton(
              tooltip: l10n.settings,
              icon: const Icon(Icons.settings_rounded),
              onPressed: () => _open('/settings'),
            ),
          ),
        ],
      ),
      body: AnimatedBackground(
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          excludeFromSemantics: true,
          onHorizontalDragEnd: _moveFocus,
          child: Stack(
            fit: StackFit.expand,
            children: [
              SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppTheme.maxContentWidth,
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: _buildFields(l10n, gender, glow, accent),
                        ),
                        PulseButton(
                          text: l10n.calculate,
                          isPulsing: gender != null,
                          gradient: gradient,
                          glowColor: glow,
                          onTap: _calculate,
                        ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2),
                      ],
                    ),
                  ),
                ),
              ),
              IgnorePointer(
                child: CustomPaint(painter: _WavePainter(_wave, glow)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The three rows fill the screen when they fit, and scroll on small screens
  /// or with large text.
  Widget _buildFields(
    AppLocalizations l10n,
    Gender? gender,
    Color glow,
    Color accent,
  ) {
    final minRowHeight = 100 + MediaQuery.textScalerOf(context).scale(100);
    final height = ref.watch(heightProvider);
    final weight = ref.watch(weightProvider);
    final age = ref.watch(ageProvider);

    Widget appear(Widget child, int order) => Expanded(
      child: child
          .animate()
          .fadeIn(delay: AppAnimations.stagger * order)
          .slideY(begin: 0.1, curve: AppAnimations.defaultCurve),
    );

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: SizedBox(
          height: math.max(constraints.maxHeight, minRowHeight * 3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child:
                    Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            appear(
                              _GenderCard(
                                label: l10n.male,
                                icon: FontAwesomeIcons.mars,
                                colors: const [
                                  AppColors.maleBlue,
                                  AppColors.maleDarkBlue,
                                ],
                                focusNode: _fields[0],
                                isSelected: gender == Gender.male,
                                onTap: () => _selectGender(Gender.male),
                              ),
                              0,
                            ),
                            appear(
                              _GenderCard(
                                label: l10n.female,
                                icon: FontAwesomeIcons.venus,
                                colors: const [
                                  AppColors.femalePink,
                                  AppColors.femalePurple,
                                ],
                                isSelected: gender == Gender.female,
                                onTap: () => _selectGender(Gender.female),
                              ),
                              1,
                            ),
                          ],
                        )
                        .animate(controller: _genderShake, autoPlay: false)
                        .shakeX(hz: 8, duration: 400.ms),
              ),
              appear(
                Animated3DCard(
                  isSelected: gender != null,
                  selectionColor: glow,
                  maxTilt: 0,
                  child: GlowSlider(
                    label: l10n.height,
                    unit: l10n.cm,
                    value: height,
                    min: 100,
                    max: 220,
                    color: accent,
                    focusNode: _fields[1],
                    onChanged: (value) {
                      ref.read(heightProvider.notifier).state = value;
                      ref.read(hapticServiceProvider).lightImpact();
                      ref.read(soundServiceProvider).playSlide();
                    },
                  ),
                ),
                2,
              ),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    appear(
                      Animated3DCard(
                        isSelected: gender != null,
                        selectionColor: glow,
                        child: AnimatedCounterWidget(
                          label: l10n.weight,
                          unit: l10n.kg,
                          value: weight,
                          minValue: InputValidator.minWeight,
                          maxValue: InputValidator.maxWeight,
                          activeColor: accent,
                          focusNode: _fields[2],
                          onChanged: (v) => _changeCounter(weightProvider, v),
                        ),
                      ),
                      3,
                    ),
                    appear(
                      Animated3DCard(
                        isSelected: gender != null,
                        selectionColor: glow,
                        child: AnimatedCounterWidget(
                          label: l10n.age,
                          unit: l10n.years,
                          value: age,
                          minValue: InputValidator.minAge,
                          maxValue: InputValidator.maxAge,
                          activeColor: accent,
                          focusNode: _fields[3],
                          onChanged: (v) => _changeCounter(ageProvider, v),
                        ),
                      ),
                      4,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GenderCard extends StatelessWidget {
  const _GenderCard({
    required this.label,
    required this.icon,
    required this.colors,
    required this.isSelected,
    required this.onTap,
    this.focusNode,
  });

  final String label;
  final IconData icon;
  final List<Color> colors;
  final bool isSelected;
  final VoidCallback onTap;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Animated3DCard(
      isSelected: isSelected,
      selectionColor: colors.first,
      child: Pressable(
        label: label,
        selected: isSelected,
        focusNode: focusNode,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GlowIcon(icon, colors: colors, isActive: isSelected),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTypography.labelLarge(
                context.isArabic,
                isSelected ? palette.textPrimary : palette.textSecondary,
              ).copyWith(fontWeight: isSelected ? FontWeight.bold : null),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ring that spreads from the centre of the screen while calculating.
class _WavePainter extends CustomPainter {
  _WavePainter(this.progress, this.color) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    if (t == 0) return;
    final reach = size.longestSide * 0.7;
    for (final delay in const [0.0, 0.15, 0.3]) {
      final local = ((t - delay) / (1 - delay)).clamp(0.0, 1.0);
      canvas.drawCircle(
        size.center(Offset.zero),
        reach * Curves.easeOut.transform(local),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 24 * (1 - local)
          ..color = color.withValues(alpha: 0.4 * (1 - local)),
      );
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.color != color;
}
