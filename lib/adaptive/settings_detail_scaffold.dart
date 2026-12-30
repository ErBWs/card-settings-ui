import 'package:flutter/material.dart';
import 'package:card_settings_ui/adaptive/settings_pane_scope.dart';

/// A scaffold for settings detail pages that automatically adapts between
/// standalone (compact) presentation and embedded (wide two-pane) presentation
/// inside a [SettingsAdaptiveLayout].
///
/// The underlying [Scaffold] remains opaque in both modes so nested route
/// transitions never ghost over previous pages.
class SettingsDetailScaffold extends StatelessWidget {
  const SettingsDetailScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.backgroundColor,
    this.embeddedToolbarHeight = 64,
  }) : assert(
          embeddedToolbarHeight > 0,
          'embeddedToolbarHeight must be greater than 0.',
        );

  final Widget title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final Color? backgroundColor;
  final double embeddedToolbarHeight;

  @override
  Widget build(BuildContext context) {
    final scope = SettingsPaneScope.maybeOf(context);
    final embedded = scope?.embedded ?? false;

    if (embedded) {
      final showBack =
          automaticallyImplyLeading && (scope?.hasBackButton(context) ?? false);
      final effectiveLeading =
          leading ?? (showBack ? BackButton(onPressed: scope?.onBack) : null);

      return Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: false,
          toolbarHeight: embeddedToolbarHeight,
          titleSpacing: effectiveLeading == null
              ? 24
              : NavigationToolbar.kMiddleSpacing,
          leading: effectiveLeading,
          title: title,
          titleTextStyle: Theme.of(context).textTheme.headlineSmall,
          actions: actions,
        ),
        body: body,
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: bottomNavigationBar,
      );
    }

    final Widget? effectiveLeading;
    if (leading != null) {
      effectiveLeading = leading;
    } else if (automaticallyImplyLeading &&
        scope != null &&
        scope.hasBackButton(context)) {
      effectiveLeading = BackButton(onPressed: scope.onBack);
    } else {
      effectiveLeading = null;
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: title,
        actions: actions,
        automaticallyImplyLeading: automaticallyImplyLeading,
        leading: effectiveLeading,
      ),
      body: body,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
