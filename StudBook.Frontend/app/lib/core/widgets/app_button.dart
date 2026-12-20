import 'package:flutter/material.dart';

import '../theme/theme_context.dart';
import '../theme/tokens/app_dimens.dart';

enum AppButtonVariant { primary, secondary, tertiary, destructive, small }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.selected = false,
  });

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
  }) : variant = AppButtonVariant.secondary,
       selected = false;

  const AppButton.tertiary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
  }) : variant = AppButtonVariant.tertiary,
       selected = false;

  const AppButton.destructive({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
  }) : variant = AppButtonVariant.destructive,
       selected = false;

  const AppButton.small({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.selected = false,
  }) : variant = AppButtonVariant.small;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final styles = context.buttons;
    final style = switch (variant) {
      AppButtonVariant.primary => styles.primary,
      AppButtonVariant.secondary => styles.secondary,
      AppButtonVariant.tertiary => styles.tertiary,
      AppButtonVariant.destructive => styles.destructive,
      AppButtonVariant.small => selected ? styles.primarySmall : styles.secondarySmall,
    };
    return TextButton(
      style: style,
      onPressed: isLoading ? () {} : onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: styles.iconGap,
        children: [
          if (icon != null) Icon(icon, size: styles.iconSize),
          Text(label),
        ],
      ),
    );
  }
}

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.outlined = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final styles = context.buttons;
    return Tooltip(
      message: tooltip,
      child: TextButton(
        style: outlined ? styles.iconOutlined : styles.icon,
        onPressed: onPressed,
        child: Icon(icon, size: AppSizes.icon, semanticLabel: tooltip),
      ),
    );
  }
}
