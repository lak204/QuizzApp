import 'package:flutter/material.dart';
import 'package:simple_quiz_app/core/constants/app_spacing.dart';

/// Reusable button component with consistent styling
class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isFullWidth;
  final IconData? icon;
  final AppButtonType type;
  final AppButtonSize size;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isFullWidth = true,
    this.icon,
    this.type = AppButtonType.primary,
    this.size = AppButtonSize.medium,
  });

  @override
  Widget build(BuildContext context) {
    final Widget buttonChild = isLoading
        ? SizedBox(
            height: _getLoadingSize(),
            width: _getLoadingSize(),
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                _getLoadingColor(context),
              ),
            ),
          )
        : Row(
            mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: _getIconSize()),
                const SizedBox(width: AppSpacing.sm),
              ],
              Text(
                text,
                style: _getTextStyle(context),
              ),
            ],
          );

    Widget button;
    switch (type) {
      case AppButtonType.primary:
        button = ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            minimumSize: isFullWidth ? Size(double.infinity, _getHeight()) : null,
            padding: _getPadding(),
          ),
          child: buttonChild,
        );
        break;
      case AppButtonType.secondary:
        button = OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            minimumSize: isFullWidth ? Size(double.infinity, _getHeight()) : null,
            padding: _getPadding(),
          ),
          child: buttonChild,
        );
        break;
      case AppButtonType.text:
        button = TextButton(
          onPressed: isLoading ? null : onPressed,
          style: TextButton.styleFrom(
            minimumSize: isFullWidth ? Size(double.infinity, _getHeight()) : null,
            padding: _getPadding(),
          ),
          child: buttonChild,
        );
        break;
    }

    return button;
  }

  double _getHeight() {
    switch (size) {
      case AppButtonSize.small:
        return 40;
      case AppButtonSize.medium:
        return AppSpacing.minTouchTarget;
      case AppButtonSize.large:
        return 56;
    }
  }

  EdgeInsets _getPadding() {
    switch (size) {
      case AppButtonSize.small:
        return const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        );
      case AppButtonSize.medium:
        return const EdgeInsets.symmetric(
          horizontal: AppSpacing.buttonPaddingHorizontal,
          vertical: AppSpacing.buttonPaddingVertical,
        );
      case AppButtonSize.large:
        return const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.lg,
        );
    }
  }

  double _getIconSize() {
    switch (size) {
      case AppButtonSize.small:
        return AppSpacing.iconSizeSmall;
      case AppButtonSize.medium:
        return AppSpacing.iconSizeMedium;
      case AppButtonSize.large:
        return AppSpacing.iconSizeMedium;
    }
  }

  double _getLoadingSize() {
    switch (size) {
      case AppButtonSize.small:
        return 16;
      case AppButtonSize.medium:
        return 20;
      case AppButtonSize.large:
        return 24;
    }
  }

  Color _getLoadingColor(BuildContext context) {
    switch (type) {
      case AppButtonType.primary:
        return Theme.of(context).colorScheme.onPrimary;
      case AppButtonType.secondary:
        return Theme.of(context).colorScheme.primary;
      case AppButtonType.text:
        return Theme.of(context).colorScheme.primary;
    }
  }

  TextStyle? _getTextStyle(BuildContext context) {
    final theme = Theme.of(context);
    switch (size) {
      case AppButtonSize.small:
        return theme.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w600,
        );
      case AppButtonSize.medium:
        return theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
        );
      case AppButtonSize.large:
        return theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 16,
        );
    }
  }
}

enum AppButtonType {
  primary,
  secondary,
  text,
}

enum AppButtonSize {
  small,
  medium,
  large,
}

