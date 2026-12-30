import 'package:flutter/material.dart';
import 'package:card_settings_ui/adaptive/settings_pane_scope.dart';
import 'package:card_settings_ui/list/settings_list.dart';
import 'package:card_settings_ui/section/settings_section.dart';
import 'package:card_settings_ui/tile/settings_tile.dart';

/// Describes a top-level settings category displayed in a
/// [SettingsAdaptiveLayout] rail and [SettingsCategoryList].
///
/// This is a pure data model without route builders so it can be paired with
/// any router (`go_router`, `flutter_modular`, `auto_route`, or `Navigator`).
@immutable
class SettingsCategory<T> {
  const SettingsCategory({
    required this.id,
    required this.title,
    required this.icon,
    required this.description,
  });

  /// Identifier matched against [SettingsAdaptiveLayout.selectedId] and passed
  /// to [SettingsAdaptiveLayout.onCategorySelected].
  final T id;

  /// Primary title shown in both the wide rail and compact category list.
  final String title;

  /// Leading icon shown in the rail and category tile.
  final IconData icon;

  /// Subtitle shown in [SettingsCategoryList].
  final String description;
}

/// A titled (or untitled) group of [SettingsCategory] entries.
@immutable
class SettingsCategoryGroup<T> {
  const SettingsCategoryGroup({
    this.title,
    required this.categories,
  });

  final String? title;
  final List<SettingsCategory<T>> categories;
}

/// Builder signature for replacing the default wide-mode category rail inside
/// [SettingsAdaptiveLayout].
typedef SettingsRailBuilder<T> = Widget Function(
  BuildContext context,
  List<SettingsCategoryGroup<T>> groups,
  T? selectedId,
  ValueChanged<T> onCategorySelected,
);

/// A router-agnostic adaptive master-detail shell for settings pages.
///
/// When the available width (measured via [LayoutBuilder]) is at least
/// [breakpoint], a category rail is shown beside [child]. Below [breakpoint],
/// the rail is hidden with [Offstage] while keeping [child] at the exact same
/// position in the widget tree so nested navigators or router outlets preserve
/// their full route stack and state across window resizes.
///
/// Works seamlessly with any routing solution:
/// - `go_router`: wrap a `ShellRoute`'s `child` in [SettingsAdaptiveLayout].
/// - `flutter_modular`: pass `RouterOutlet()` as [child].
/// - `auto_route`: pass `const AutoRouter()` as [child].
/// - `Navigator`: pass a single `Navigator` as [child].
class SettingsAdaptiveLayout<T> extends StatelessWidget {
  const SettingsAdaptiveLayout({
    super.key,
    required this.groups,
    required this.selectedId,
    required this.onCategorySelected,
    required this.child,
    this.title,
    this.leading,
    this.actions,
    this.appBar,
    this.showDetailBackButton,
    this.onDetailBack,
    this.railBuilder,
  }) : assert(
          appBar == null ||
              (title == null && leading == null && actions == null),
          'Provide either appBar or title/leading/actions, not both.',
        );

  /// Grouped categories displayed in the wide-mode rail.
  final List<SettingsCategoryGroup<T>> groups;

  /// Currently selected category id highlighted in the wide-mode rail.
  final T? selectedId;

  /// Invoked when the user selects a category in the wide-mode rail.
  final ValueChanged<T> onCategorySelected;

  /// Content pane slot, typically a router outlet (`ShellRoute` child,
  /// `RouterOutlet`, `AutoRouter`) or a single nested `Navigator`.
  final Widget child;

  /// Title for the default wide-mode [AppBar]. Ignored in compact mode.
  final Widget? title;

  /// Leading widget for the default wide-mode [AppBar]. Ignored in compact
  /// mode.
  final Widget? leading;

  /// Actions for the default wide-mode [AppBar]. Ignored in compact mode.
  final List<Widget>? actions;

  /// Custom [PreferredSizeWidget] shown at the top in wide mode instead of the
  /// default [AppBar]. Ignored in compact mode so compact routes own their own
  /// app bars.
  final PreferredSizeWidget? appBar;

  /// Passed to [SettingsPaneScope.showBackButton] to control whether embedded
  /// detail pages show a back button (for example, `true` on secondary routes
  /// and `false` on primary category routes).
  final bool? showDetailBackButton;

  /// Passed to [SettingsPaneScope.onBack] for detail page back buttons.
  final VoidCallback? onDetailBack;

  /// Optional builder to completely customize the wide-mode category rail.
  final SettingsRailBuilder<T>? railBuilder;

  PreferredSizeWidget? _buildWideAppBar() {
    if (appBar != null) {
      return appBar;
    }
    if (title == null && leading == null && actions == null) {
      return null;
    }
    return AppBar(
      scrolledUnderElevation: 0,
      title: title,
      leading: leading,
      actions: (actions == null || actions!.isEmpty)
          ? actions
          : [...actions!, const SizedBox(width: 8)],
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 600;
        final wideAppBar = _buildWideAppBar();
        final railWidget = railBuilder != null
            ? railBuilder!(context, groups, selectedId, onCategorySelected)
            : _SettingsCategoryRail<T>(
                groups: groups,
                selectedId: selectedId,
                onCategorySelected: onCategorySelected,
              );
        final duration = MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 250);

        return TweenAnimationBuilder<double>(
          tween: Tween<double>(end: isWide ? 1.0 : 0.0),
          duration: duration,
          curve: Curves.easeInOutCubic,
          builder: (context, t, bodyChild) {
            final opacity = t.clamp(0.0, 1.0);

            return Scaffold(
              appBar: wideAppBar != null && t > 0
                  ? _AnimatedAppBar(factor: t, child: wideAppBar)
                  : null,
              body: SafeArea(
                top: false,
                bottom: false,
                left: t > 0,
                right: t > 0,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Keep child at the exact same Row index across resizes so
                    // nested Navigators / RouterOutlets preserve their stack.
                    Offstage(
                      offstage: t == 0,
                      child: ClipRect(
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          widthFactor: t,
                          child: Opacity(
                            opacity: opacity,
                            child: SizedBox(
                              width: 280,
                              height: double.infinity,
                              child: railWidget,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(child: bodyChild!),
                  ],
                ),
              ),
            );
          },
          child: SettingsPaneScope(
            embedded: isWide,
            showBackButton: showDetailBackButton,
            onBack: onDetailBack,
            child: child,
          ),
        );
      },
    );
  }
}

class _AnimatedAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _AnimatedAppBar({
    required this.child,
    required this.factor,
  });

  final PreferredSizeWidget child;
  final double factor;

  @override
  Size get preferredSize =>
      Size.fromHeight(child.preferredSize.height * factor);

  @override
  Widget build(BuildContext context) {
    final fullHeight =
        child.preferredSize.height + MediaQuery.paddingOf(context).top;
    return ClipRect(
      child: OverflowBox(
        alignment: Alignment.bottomCenter,
        minHeight: fullHeight,
        maxHeight: fullHeight,
        child: Opacity(
          opacity: factor.clamp(0.0, 1.0),
          child: child,
        ),
      ),
    );
  }
}

/// Renders [SettingsCategoryGroup]s as card-based sections using [SettingsList],
/// [SettingsSection], and [SettingsTile.navigation].
///
/// Intended for the compact-mode settings index route when
/// `!SettingsPaneScope.isEmbedded(context)`.
class SettingsCategoryList<T> extends StatelessWidget {
  const SettingsCategoryList({
    super.key,
    required this.groups,
    required this.onCategorySelected,
    this.maxWidth,
    this.physics,
    this.contentPadding,
    this.shrinkWrap = false,
  });

  final List<SettingsCategoryGroup<T>> groups;
  final ValueChanged<T> onCategorySelected;
  final double? maxWidth;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry? contentPadding;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SettingsList(
      maxWidth: maxWidth,
      physics: physics,
      contentPadding: contentPadding,
      shrinkWrap: shrinkWrap,
      sections: [
        for (final group in groups)
          if (group.categories.isNotEmpty)
            SettingsSection(
              title: group.title != null ? Text(group.title!) : null,
              tiles: [
                for (final category in group.categories)
                  SettingsTile.navigation(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: colorScheme.secondaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        category.icon,
                        size: 24,
                        color: colorScheme.onSecondaryContainer,
                      ),
                    ),
                    title: Text(category.title),
                    description: Text(category.description),
                    onPressed: (_) => onCategorySelected(category.id),
                  ),
              ],
            ),
      ],
    );
  }
}

class _SettingsCategoryRail<T> extends StatelessWidget {
  const _SettingsCategoryRail({
    required this.groups,
    required this.selectedId,
    required this.onCategorySelected,
  });

  final List<SettingsCategoryGroup<T>> groups;
  final T? selectedId;
  final ValueChanged<T> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final mediaPadding = MediaQuery.paddingOf(context);

    return Material(
      color: Colors.transparent,
      child: ListView(
        padding: EdgeInsetsDirectional.fromSTEB(
          0,
          4 + mediaPadding.top,
          0,
          16 + mediaPadding.bottom,
        ),
        children: [
          for (final group in groups)
            if (group.categories.isNotEmpty) ...[
              if (group.title != null && group.title!.isNotEmpty)
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(28, 16, 20, 8),
                  child: Text(
                    group.title!,
                    style: textTheme.titleSmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              for (final category in group.categories)
                _RailDestination<T>(
                  category: category,
                  selected: selectedId == category.id,
                  onTap: () => onCategorySelected(category.id),
                ),
            ],
        ],
      ),
    );
  }
}

class _RailDestination<T> extends StatelessWidget {
  const _RailDestination({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final SettingsCategory<T> category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final foreground = selected
        ? colorScheme.onSecondaryContainer
        : colorScheme.onSurfaceVariant;

    return Semantics(
      selected: selected,
      button: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        child: Material(
          color: selected ? colorScheme.secondaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(28),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 56,
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  Icon(category.icon, size: 24, color: foreground),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      category.title,
                      style: TextStyle(
                        color: foreground,
                        fontWeight: FontWeight.w500,
                        fontSize: 15,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
