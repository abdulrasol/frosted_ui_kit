import 'package:material_ui/material_ui.dart';
import 'package:frosted_ui_kit/src/core/l10n/arb/app_localizations.dart';
import 'package:frosted_ui_kit/src/shared/widgets/buttons.dart';
import 'package:frosted_ui_kit/src/shared/widgets/loading.dart';

/// The possible states for the [FrostLoadingButton].
enum FrostLoadingButtonState {
  /// The default state where the normal button title and icon are shown.
  idle,

  /// The loading state where the text is hidden and the [AppLoadingIndicator] is shown.
  loading,

  /// The success state where a success icon is shown.
  success,

  /// The error state where an error icon is shown.
  error,
}

/// Controller to manage the state of an [FrostLoadingButton].
class FrostLoadingButtonController
    extends ValueNotifier<FrostLoadingButtonState> {
  /// Creates a controller with the initial state set to [FrostLoadingButtonState.idle].
  FrostLoadingButtonController() : super(FrostLoadingButtonState.idle);

  /// Changes the state to [FrostLoadingButtonState.loading].
  void start() => value = FrostLoadingButtonState.loading;

  /// Changes the state to [FrostLoadingButtonState.success].
  void success() => value = FrostLoadingButtonState.success;

  /// Changes the state to [FrostLoadingButtonState.error].
  void error() => value = FrostLoadingButtonState.error;

  /// Resets the state back to [FrostLoadingButtonState.idle].
  void reset() => value = FrostLoadingButtonState.idle;
}

/// An animated button that transitions between states managed by an [FrostLoadingButtonController].
///
/// It supports showing an [AppLoadingIndicator] when loading, and success/error icons
/// for feedback. It is built on top of [AppButton].
class FrostLoadingButton extends StatelessWidget with Buttons {
  /// Creates an [FrostLoadingButton].
  const FrostLoadingButton({
    super.key,
    required this.controller,
    required this.title,
    required this.onPressed,
    this.icon,
    this.style = AppButtonStyle.colored,
    this.role = FrostedActionRole.primary,
    this.backgroundColor,
    this.successColor,
    this.errorColor,
    this.textStyle,
    this.iconColor,
    this.height = 48,
    this.width,
    this.borderRadius,
    this.margin,
    this.padding,
    this.successIcon = Icons.check_circle_rounded,
    this.errorIcon = Icons.error_rounded,
    this.isFullWidth = true,
    this.collapseOnLoading = false,
    this.loadingColor,
    this.loadingLabel,
    this.successLabel,
    this.errorLabel,
  });

  /// The controller that drives the state of the button.
  final FrostLoadingButtonController controller;

  /// The normal title of the button.
  final String title;

  /// The callback to trigger when the button is tapped in the idle state.
  final VoidCallback? onPressed;

  /// The optional icon shown in the idle state.
  final IconData? icon;

  /// The style variant of the button.
  final AppButtonStyle style;

  /// Semantic action role, independent from [style].
  final FrostedActionRole role;

  /// Custom background color for the idle state.
  final Color? backgroundColor;

  /// The background color to use for the success state. Defaults to green.
  final Color? successColor;

  /// The background color to use for the error state. Defaults to red.
  final Color? errorColor;

  /// Text style for the idle state.
  final TextStyle? textStyle;

  /// Icon color for the idle state.
  final Color? iconColor;

  /// Fixed height for the button. Defaults to 48.
  final double? height;

  /// Optional fixed width for the button.
  final double? width;

  /// Custom border radius.
  final BorderRadiusGeometry? borderRadius;

  /// Outer margin surrounding the button container.
  final EdgeInsetsGeometry? margin;

  /// Inner padding inside the button container.
  final EdgeInsetsGeometry? padding;

  /// Icon used for the success state.
  final IconData successIcon;

  /// Icon used for the error state.
  final IconData errorIcon;

  /// Whether the button should stretch to full width in idle/success/error states.
  /// Loading retains this width unless [collapseOnLoading] is enabled.
  final bool isFullWidth;

  /// Whether loading collapses the button to a square spinner.
  /// Defaults to false so surrounding content does not move when loading starts.
  final bool collapseOnLoading;

  /// Optional loading indicator color.
  final Color? loadingColor;

  /// Accessible label announced while loading.
  ///
  /// Defaults to the localized "Loading".
  final String? loadingLabel;

  /// Accessible label announced after success.
  ///
  /// Defaults to the localized "Completed".
  final String? successLabel;

  /// Accessible label announced after an error.
  ///
  /// Defaults to the localized "Action failed".
  final String? errorLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = FrostedAppLocalizations.of(context);

    // Default colors for feedback states
    final resolvedSuccessColor = successColor ?? Colors.green.shade600;
    final resolvedErrorColor = errorColor ?? theme.colorScheme.error;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : null;

        return ValueListenableBuilder<FrostLoadingButtonState>(
          valueListenable: controller,
          builder: (context, state, child) {
            // Determine the background color based on the current state.
            Color? currentBgColor = backgroundColor;
            if (state == FrostLoadingButtonState.success) {
              currentBgColor = resolvedSuccessColor;
            } else if (state == FrostLoadingButtonState.error) {
              currentBgColor = resolvedErrorColor;
            }

            // Determine if the button should be disabled (non-clickable).
            final isDisabled =
                state != FrostLoadingButtonState.idle || onPressed == null;

            // Build the inner content based on the state.
            Widget content;
            switch (state) {
              case FrostLoadingButtonState.idle:
                final roleColors = role.resolveColors(context);
                final Color defaultContentColor =
                    style == AppButtonStyle.colored
                    ? roleColors.onAccent
                    : roleColors.accent;
                final Color contentColor = isDisabled
                    ? theme.colorScheme.onSurface.withValues(alpha: 0.38)
                    : (iconColor ?? defaultContentColor);

                content = Row(
                  key: const ValueKey('idle'),
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 8,
                  children: [
                    if (icon != null) Icon(icon, size: 20, color: contentColor),
                    Flexible(
                      child: Text(
                        title,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style:
                            textStyle ??
                            theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: contentColor,
                            ),
                      ),
                    ),
                  ],
                );
                break;
              case FrostLoadingButtonState.loading:
                content = AppLoadingIndicator(
                  key: ValueKey('loading'),
                  size: 24,
                  color: loadingColor ?? theme.colorScheme.onPrimary,
                );
                break;
              case FrostLoadingButtonState.success:
                content = Icon(
                  successIcon,
                  key: const ValueKey('success'),
                  size: 24,
                  color: Colors.white,
                );
                break;
              case FrostLoadingButtonState.error:
                content = Icon(
                  errorIcon,
                  key: const ValueKey('error'),
                  size: 24,
                  color: Colors.white,
                );
                break;
            }

            final statusLabel = switch (state) {
              FrostLoadingButtonState.idle => title,
              FrostLoadingButtonState.loading =>
                loadingLabel ?? l10n?.buttonLoading ?? 'Loading',
              FrostLoadingButtonState.success =>
                successLabel ?? l10n?.buttonCompleted ?? 'Completed',
              FrostLoadingButtonState.error =>
                errorLabel ?? l10n?.buttonFailed ?? 'Action failed',
            };

            return Semantics(
              button: true,
              enabled:
                  state == FrostLoadingButtonState.idle && onPressed != null,
              liveRegion: true,
              label: statusLabel,
              excludeSemantics: true,
              onTap: isDisabled
                  ? null
                  : () {
                      if (controller.value == FrostLoadingButtonState.idle) {
                        onPressed?.call();
                      }
                    },
              child: AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: appButton(
                  context: context,
                  title: null, // Title handled in custom content
                  icon: null, // Icon handled in custom content
                  style: style,
                  role: role,
                  backgroundColor: currentBgColor,
                  isDisabled:
                      state == FrostLoadingButtonState.idle &&
                      onPressed == null,
                  onPressed: isDisabled
                      ? null
                      : () {
                          // Read the live value: a second tap can arrive before
                          // ValueListenableBuilder has rebuilt after start().
                          if (controller.value ==
                              FrostLoadingButtonState.idle) {
                            onPressed?.call();
                          }
                        },
                  height: height,
                  width:
                      state == FrostLoadingButtonState.loading &&
                          collapseOnLoading
                      ? (height ?? 48)
                      : (isFullWidth ? (maxWidth ?? width) : width),
                  borderRadius: borderRadius,
                  margin: margin,
                  padding: state == FrostLoadingButtonState.loading
                      ? EdgeInsets.zero
                      : padding,
                  textStyle: textStyle,
                  iconColor: iconColor,
                  // Override the standard button content with our AnimatedSwitcher
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    switchInCurve: Curves.easeIn,
                    switchOutCurve: Curves.easeOut,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(scale: animation, child: child),
                      );
                    },
                    child: content,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
