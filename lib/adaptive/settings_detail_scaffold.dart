import 'package:flutter/material.dart';
import 'package:card_settings_ui/adaptive/settings_pane_scope.dart';
import 'package:card_settings_ui/list/settings_list.dart';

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
    this.subtitle,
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
  final Widget? subtitle;
  final Widget body;
  final List<Widget>? actions;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final Color? backgroundColor;
  final double embeddedToolbarHeight;

  Widget _buildBackButton(BuildContext context, VoidCallback? onPressed) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: onPressed ?? () => Navigator.maybePop(context),
    );
  }

  Widget _buildTitle(BuildContext context, {bool isSliver = false}) {
    final theme = Theme.of(context);

    Widget buildColumn(Widget titleWidget) {
      if (subtitle == null) {
        return titleWidget;
      }
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          titleWidget,
          DefaultTextStyle.merge(
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            child: subtitle!,
          ),
        ],
      );
    }

    if (!isSliver) {
      return buildColumn(title);
    }

    return Builder(
      builder: (context) {
        final currentSize = DefaultTextStyle.of(context).style.fontSize;
        final isExpanded =
            currentSize == theme.textTheme.headlineSmall?.fontSize;
        if (!isExpanded) {
          return title;
        }
        return buildColumn(
          DefaultTextStyle.merge(
            style: theme.textTheme.headlineMedium?.copyWith(fontSize: 30),
            child: title,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final scope = SettingsPaneScope.maybeOf(context);
    final embedded = scope?.embedded ?? false;
    final effectiveActions = (actions == null || actions!.isEmpty)
        ? actions
        : [...actions!, const SizedBox(width: 8)];

    if (embedded) {
      final showBack =
          automaticallyImplyLeading && (scope?.hasBackButton(context) ?? false);
      final effectiveLeading = leading ??
          (showBack ? _buildBackButton(context, scope?.onBack) : null);

      return Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: false,
          centerTitle: false,
          toolbarHeight: embeddedToolbarHeight,
          titleSpacing: effectiveLeading != null ? 0 : null,
          leading: effectiveLeading,
          title: _buildTitle(context),
          actions: effectiveActions,
        ),
        body: body,
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: bottomNavigationBar,
      );
    }

    final showBack = automaticallyImplyLeading &&
        (scope != null
            ? scope.hasBackButton(context)
            : (ModalRoute.of(context)?.impliesAppBarDismissal ?? false));
    final effectiveLeading =
        leading ?? (showBack ? _buildBackButton(context, scope?.onBack) : null);

    final sliverAppBar = SliverAppBar.medium(
      backgroundColor: backgroundColor,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      centerTitle: false,
      expandedHeight: subtitle != null ? 144 : 128,
      titleSpacing: effectiveLeading != null ? 0 : null,
      leading: effectiveLeading,
      title: _buildTitle(context, isSliver: true),
      actions: effectiveActions,
    );

    final Widget compactBody = body is SettingsList
        ? CustomScrollView(
            physics: (body as SettingsList).physics,
            slivers: [
              sliverAppBar,
              (body as SettingsList).buildSliver(context),
            ],
          )
        : NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              sliverAppBar,
            ],
            body: body,
          );

    return Scaffold(
      backgroundColor: backgroundColor,
      body: compactBody,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
