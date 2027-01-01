import 'package:flutter/material.dart';
import 'package:bmi_calculator/core/theme/app_theme.dart';

/// Scale of a button as it springs back: 0.9 → 1.05 → 1.
final Animatable<double> _bounceBack = TweenSequence<double>([
  TweenSequenceItem(tween: Tween(begin: 0.9, end: 1.05), weight: 60),
  TweenSequenceItem(tween: Tween(begin: 1.05, end: 1), weight: 40),
]).chain(CurveTween(curve: Curves.easeOut));

/// Adds the bounce to a ready-made button, such as an [IconButton].
class Bounce extends StatefulWidget {
  const Bounce({super.key, required this.child});

  final Widget child;

  @override
  State<Bounce> createState() => _BounceState();
}

class _BounceState extends State<Bounce> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppAnimations.normal,
    value: 1,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _controller.value = 0,
    onPointerUp: (_) => _controller.forward(from: 0),
    onPointerCancel: (_) => _controller.forward(from: 0),
    child: ScaleTransition(
      scale: _bounceBack.animate(_controller),
      child: widget.child,
    ),
  );
}

/// Base for the app's custom buttons: a ripple, a bounce (0.9 → 1.05 → 1),
/// keyboard activation, a visible focus ring, a tooltip and a screen-reader
/// label.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    required this.onTap,
    this.onLongPress,
    this.label,
    this.tooltip,
    this.selected,
    this.focusNode,
    this.borderRadius = const BorderRadius.all(Radius.circular(15)),
    this.onPressedChanged,
  });

  final Widget child;

  /// Null disables the button.
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Replaces the child's own semantics when given.
  final String? label;
  final String? tooltip;
  final bool? selected;
  final FocusNode? focusNode;
  final BorderRadius borderRadius;
  final ValueChanged<bool>? onPressedChanged;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce = AnimationController(
    vsync: this,
    duration: AppAnimations.normal,
    value: 1,
  );
  late final Animation<double> _scale = _bounceBack.animate(_bounce);
  bool _focused = false;
  bool _pressed = false;

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  void _setPressed(bool pressed) {
    if (!mounted || _pressed == pressed) return;
    setState(() => _pressed = pressed);
    widget.onPressedChanged?.call(pressed);
  }

  void _handleTap() {
    _bounce.forward(from: 0);
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final onLongPress = widget.onLongPress;
    Widget result = Semantics(
      // Without its own node, the button could merge into an ancestor.
      container: true,
      button: true,
      enabled: enabled,
      selected: widget.selected,
      label: widget.label,
      excludeSemantics: widget.label != null,
      onTap: enabled && widget.label != null ? _handleTap : null,
      onLongPress: widget.label != null ? onLongPress : null,
      child: AnimatedScale(
        scale: _pressed ? 0.9 : 1,
        duration: const Duration(milliseconds: 100),
        child: ScaleTransition(
          scale: _scale,
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              widget.child,
              Positioned.fill(
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    focusNode: widget.focusNode,
                    borderRadius: widget.borderRadius,
                    onTap: enabled ? _handleTap : null,
                    onLongPress: onLongPress,
                    onHighlightChanged: _setPressed,
                    onFocusChange: (focused) =>
                        setState(() => _focused = focused),
                  ),
                ),
              ),
              if (_focused)
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: widget.borderRadius,
                        border: Border.all(
                          color: context.palette.textPrimary,
                          width: 3,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    final tooltip = widget.tooltip;
    if (tooltip != null) {
      result = Tooltip(
        message: tooltip,
        excludeFromSemantics: true,
        // A long press already has a meaning on buttons that handle it.
        triggerMode: onLongPress == null ? null : TooltipTriggerMode.manual,
        child: result,
      );
    }
    return result;
  }
}
