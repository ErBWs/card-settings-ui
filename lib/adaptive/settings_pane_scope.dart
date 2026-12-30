import 'package:flutter/material.dart';

/// Provides adaptive layout and navigation context from an enclosing
/// [SettingsAdaptiveLayout] to its detail pane descendants.
///
/// Pages inside the detail pane can read this scope via [maybeOf] or
/// [isEmbedded] to adapt their chrome (such as app bars and back buttons)
/// without coupling to any specific router implementation.
class SettingsPaneScope extends InheritedWidget {
  const SettingsPaneScope({
    super.key,
    required this.embedded,
    this.showBackButton,
    this.onBack,
    required super.child,
  });

  /// Whether the detail pane is currently shown side-by-side beside the
  /// category rail (wide layout).
  final bool embedded;

  /// Explicit override for whether a detail page should display a back button
  /// while [embedded] is `true`.
  ///
  /// When `null`, [hasBackButton] falls back to
  /// `ModalRoute.of(context)?.impliesAppBarDismissal`.
  final bool? showBackButton;

  /// Optional callback invoked when the detail page's back button is pressed.
  ///
  /// When `null`, a default [BackButton] pops the nearest [Navigator].
  final VoidCallback? onBack;

  /// Returns the nearest [SettingsPaneScope] ancestor, or `null` if none
  /// exists.
  ///
  /// Set [listen] to `false` when reading outside of `build` or
  /// `didChangeDependencies` (such as inside gesture or route callbacks).
  static SettingsPaneScope? maybeOf(
    BuildContext context, {
    bool listen = true,
  }) {
    if (listen) {
      return context.dependOnInheritedWidgetOfExactType<SettingsPaneScope>();
    }
    return context.getInheritedWidgetOfExactType<SettingsPaneScope>();
  }

  /// Returns `true` when [context] is hosted inside the wide side-by-side
  /// pane of a [SettingsAdaptiveLayout].
  static bool isEmbedded(
    BuildContext context, {
    bool listen = true,
  }) {
    return maybeOf(context, listen: listen)?.embedded ?? false;
  }

  /// Whether a detail page hosted inside this scope should display a back
  /// button.
  ///
  /// In wide ([embedded]) mode, [showBackButton] takes precedence so callers
  /// using nested routers can hide the back button on primary category routes
  /// and show it on secondary routes. When [showBackButton] is `null`, this
  /// falls back to the enclosing [ModalRoute]'s dismissal state.
  ///
  /// In compact (`!embedded`) mode, a detail page is standalone and shows a
  /// back button whenever [onBack] is provided or the enclosing [ModalRoute]
  /// implies dismissal.
  bool hasBackButton(BuildContext context) {
    if (embedded) {
      return showBackButton ??
          (ModalRoute.of(context)?.impliesAppBarDismissal ?? false);
    }
    return onBack != null ||
        (ModalRoute.of(context)?.impliesAppBarDismissal ?? false);
  }

  @override
  bool updateShouldNotify(SettingsPaneScope oldWidget) {
    return embedded != oldWidget.embedded ||
        showBackButton != oldWidget.showBackButton ||
        onBack != oldWidget.onBack;
  }
}
