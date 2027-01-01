import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:bmi_calculator/core/theme/app_theme.dart';

/// One row of the settings list: an icon, a title and a control.
class SettingsTile extends StatelessWidget {
  const SettingsTile._({
    super.key,
    required this.icon,
    required this.title,
    required this.trailing,
    this.onTap,
    this.color,
    this.changeKey,
    this.mergeSemantics = true,
  });

  /// Row with a switch. Tapping anywhere on the row flips it.
  factory SettingsTile.toggle({
    Key? key,
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => SettingsTile._(
    key: key,
    icon: icon,
    title: title,
    changeKey: value,
    onTap: () => onChanged(!value),
    trailing: Switch(value: value, onChanged: onChanged),
  );

  /// Row with a drop-down list.
  static SettingsTile dropdown<T>({
    Key? key,
    required IconData icon,
    required String title,
    required T value,
    required Map<T, String> options,
    required ValueChanged<T> onChanged,
  }) => SettingsTile._(
    key: key,
    icon: icon,
    title: title,
    changeKey: value,
    mergeSemantics: false,
    trailing: Builder(
      builder: (context) => DropdownButton<T>(
        value: value,
        underline: const SizedBox(),
        dropdownColor: context.palette.surface,
        borderRadius: BorderRadius.circular(12),
        style: AppTypography.bodyMedium(
          context.isArabic,
          context.palette.textPrimary,
        ),
        items: [
          for (final MapEntry(:key, :value) in options.entries)
            DropdownMenuItem(value: key, child: Text(value)),
        ],
        onChanged: (value) {
          if (value != null) onChanged(value);
        },
      ),
    ),
  );

  /// Row that acts as a button, or shows [value] when [onTap] is null.
  factory SettingsTile.action({
    Key? key,
    required IconData icon,
    required String title,
    String? value,
    VoidCallback? onTap,
    Color? color,
  }) => SettingsTile._(
    key: key,
    icon: icon,
    title: title,
    onTap: onTap,
    color: color,
    trailing: value != null
        ? Builder(
            builder: (context) => Text(
              value,
              style: AppTypography.bodyMedium(
                context.isArabic,
                context.palette.textSecondary,
              ),
            ),
          )
        : const Icon(Icons.chevron_right_rounded),
  );

  final IconData icon;
  final String title;
  final Widget trailing;
  final VoidCallback? onTap;
  final Color? color;

  /// The icon bounces whenever this value changes.
  final Object? changeKey;
  final bool mergeSemantics;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final row = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              Icon(icon, color: color ?? palette.accent)
                  .animate(key: ValueKey(changeKey))
                  .scaleXY(begin: 0.8, duration: AppAnimations.fast),
              const SizedBox(width: 12),
              Expanded(
                // The control drops to its own line when the text is large.
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  children: [
                    Text(
                      title,
                      style: AppTypography.bodyMedium(
                        context.isArabic,
                        color ?? palette.textPrimary,
                      ),
                    ),
                    trailing,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Material(
      type: MaterialType.transparency,
      child: mergeSemantics ? MergeSemantics(child: row) : row,
    );
  }
}
