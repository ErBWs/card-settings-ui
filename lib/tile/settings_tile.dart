import 'dart:math' as math;

import 'package:card_settings_ui/tile/abstract_settings_tile.dart';
import 'package:card_settings_ui/tile/settings_tile_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

enum SettingsTileType {
  simpleTile,
  switchTile,
  navigationTile,
  checkboxTile,
  radioTile,
  sliderTile,
}

/// Compose Material 3 Expressive tokens for `SegmentedListItem` and controls.
abstract final class _M3ESpec {
  // ListTokens / MeasurementTokens
  static const double minHeight = 72.0; // ItemTwoLineContainerHeight
  static const double horizontalPadding = 16.0; // ItemLeading/TrailingSpace
  static const double verticalPadding = 10.0; // ItemTop/BottomSpace
  static const double betweenSpace = 12.0; // ItemBetweenSpace
  static const double segmentedGap = 2.0; // SegmentedGap

  // ShapeTokens
  static const double outerRadius = 16.0; // ContainerShape / Pressed / Selected / Focused
  static const double innerRadius = 4.0; // ItemContainerExpressiveShape
  static const double hoverRadius = 12.0; // ItemHoveredContainerExpressiveShape

  // Icon & StateLayerTokens
  static const double iconSize = 24.0;
  static const double disabledOpacity = 0.38;
  static const double hoverOpacity = 0.08;
  static const double focusOpacity = 0.10;
  static const double pressedOpacity = 0.10;

  // ExpressiveMotionTokens
  static final SpringDescription fastSpatial =
      SpringDescription.withDampingRatio(mass: 1.0, stiffness: 800.0, ratio: 0.6);
  static final SpringDescription defaultEffects =
      SpringDescription.withDampingRatio(mass: 1.0, stiffness: 1600.0, ratio: 1.0);

  // Switch / Checkbox / Radio / Slider tokens
  static const double switchWidth = 52.0;
  static const double switchHeight = 32.0;
  static const double controlSplashRadius = 20.0; // StateLayerSize (40dp) / 2
  static const double radioStrokeWidth = 2.0;
  static const double radioInnerRadius = 5.0; // 10dp inner dot, 20dp outer ring
  static const double sliderTrackHeight = 16.0;
  static const double sliderHandleWidth = 4.0;
  static const double sliderTrackGap = 8.0; // thumbWidth/2 (2) + handleGap (6)
}

class SettingsTile<T> extends AbstractSettingsTile {
  SettingsTile({
    this.leading,
    this.trailing,
    required this.title,
    this.description,
    this.onPressed,
    this.enabled = true,
    super.key,
  }) {
    onToggle = null;
    onChanged = null;
    initialValue = null;
    value = null;
    tileType = SettingsTileType.simpleTile;
  }

  SettingsTile.navigation({
    this.leading,
    this.trailing,
    this.value,
    required this.title,
    this.description,
    this.onPressed,
    this.enabled = true,
    super.key,
  }) {
    onToggle = null;
    onChanged = null;
    initialValue = null;
    tileType = SettingsTileType.navigationTile;
  }

  SettingsTile.switchTile({
    required this.initialValue,
    required this.onToggle,
    this.leading,
    this.trailing,
    required this.title,
    this.description,
    this.enabled = true,
    super.key,
  }) {
    onPressed = null;
    onChanged = null;
    value = null;
    tileType = SettingsTileType.switchTile;
  }

  SettingsTile.checkboxTile({
    required this.initialValue,
    required this.onToggle,
    this.leading,
    this.trailing,
    required this.title,
    this.description,
    this.enabled = true,
    super.key,
  }) {
    onPressed = null;
    onChanged = null;
    value = null;
    tileType = SettingsTileType.checkboxTile;
  }

  SettingsTile.radioTile({
    required this.radioValue,
    required this.groupValue,
    required this.onChanged,
    this.leading,
    this.trailing,
    required this.title,
    this.description,
    this.enabled = true,
    super.key,
  }) {
    onPressed = null;
    onToggle = null;
    value = null;
    tileType = SettingsTileType.radioTile;
  }

  SettingsTile.slider({
    required this.title,
    required double value,
    required Function(double)? onChanged,
    this.min = 0.0,
    this.max = 1.0,
    this.divisions,
    String? valueLabel,
    this.leading,
    this.trailing,
    this.description,
    this.enabled = true,
    super.key,
  }) {
    onPressed = null;
    onToggle = null;
    this.onChanged = null;
    initialValue = null;
    this.value = Text(valueLabel ?? value.toString());
    sliderValue = value;
    onSliderChanged = onChanged;
    tileType = SettingsTileType.sliderTile;
  }

  /// The widget at the beginning of the tile
  final Widget? leading;

  /// The Widget at the end of the tile
  final Widget? trailing;

  /// The widget at the center of the tile
  final Widget title;

  /// The widget at the bottom of the [title]
  final Widget? description;

  /// A function that is called by tap on a tile
  late final Function(BuildContext)? onPressed;

  /// A function that is called by tap on a switch or checkbox
  /// !! Caution: bool value could be null, you may have to add null check
  late final Function(bool?)? onToggle;

  /// A function that is called by tap on a radio button
  late final Function(T?)? onChanged;

  /// A function that is called by dragging a slider
  late final Function(double)? onSliderChanged;

  /// The text displayed at the end of the tile
  late final Widget? value;

  /// The bool value used by switch or checkbox
  late final bool? initialValue;

  /// The value represented by this radio tile
  late final T radioValue;

  /// The currently selected value for a group of radio tiles
  late final T? groupValue;

  /// Whether this tile is clickable
  late final bool enabled;

  /// The double value used by slider
  late final double sliderValue;

  /// The minimum value of the slider
  late final double min;

  /// The maximum value of the slider
  late final double max;

  /// The number of discrete divisions of the slider
  late final int? divisions;

  late final SettingsTileType tileType;

  static const WidgetStateProperty<Icon> thumbIcon =
      WidgetStateProperty<Icon>.fromMap(
    <WidgetStatesConstraint, Icon>{
      WidgetState.selected: Icon(Icons.check_rounded),
      WidgetState.any: Icon(Icons.close_rounded),
    },
  );

  bool get _isSelected => switch (tileType) {
        SettingsTileType.radioTile => radioValue == groupValue,
        SettingsTileType.checkboxTile => initialValue == true,
        _ => false,
      };

  bool get _isInteractive => switch (tileType) {
        SettingsTileType.simpleTile || SettingsTileType.navigationTile =>
          onPressed != null,
        SettingsTileType.switchTile || SettingsTileType.checkboxTile =>
          onToggle != null,
        SettingsTileType.radioTile => onChanged != null,
        SettingsTileType.sliderTile => false,
      };

  void _handleTap(BuildContext context) {
    if (!enabled) return;
    onPressed?.call(context);
    onToggle?.call(null);
    onChanged?.call(radioValue);
  }

  Widget? _buildControl(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return switch (tileType) {
      SettingsTileType.switchTile => SizedBox(
          width: _M3ESpec.switchWidth,
          height: _M3ESpec.switchHeight,
          child: OverflowBox(
            minWidth: _M3ESpec.switchWidth,
            maxWidth: _M3ESpec.switchWidth,
            minHeight: 40.0,
            maxHeight: 40.0,
            child: Switch(
              thumbIcon: thumbIcon,
              value: initialValue ?? true,
              onChanged: enabled ? onToggle : null,
              padding: EdgeInsets.zero,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              splashRadius: _M3ESpec.controlSplashRadius,
            ),
          ),
        ),
      SettingsTileType.checkboxTile => Checkbox(
          tristate: true,
          value: initialValue,
          onChanged: enabled ? onToggle : null,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
          splashRadius: _M3ESpec.controlSplashRadius,
        ),
      SettingsTileType.radioTile => RadioGroup<T>(
          groupValue: groupValue,
          onChanged: (newValue) {
            if (enabled) onChanged?.call(newValue);
          },
          child: Radio<T>(
            value: radioValue,
            enabled: enabled && onChanged != null,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
            splashRadius: _M3ESpec.controlSplashRadius,
            innerRadius:
                const WidgetStatePropertyAll<double>(_M3ESpec.radioInnerRadius),
            side: WidgetStateBorderSide.resolveWith((states) {
              final Color color = states.contains(WidgetState.disabled)
                  ? colorScheme.onSurface
                      .withValues(alpha: _M3ESpec.disabledOpacity)
                  : states.contains(WidgetState.selected)
                      ? colorScheme.primary
                      : (states.contains(WidgetState.pressed) ||
                              states.contains(WidgetState.hovered) ||
                              states.contains(WidgetState.focused))
                          ? colorScheme.onSurface
                          : colorScheme.onSurfaceVariant;
              return BorderSide(
                color: color,
                width: _M3ESpec.radioStrokeWidth,
                strokeAlign: BorderSide.strokeAlignOutside,
              );
            }),
          ),
        ),
      _ => null,
    };
  }

  Widget? _buildTrailing(BuildContext context) {
    final control = _buildControl(context);
    final items = <Widget>[
      if (trailing != null) trailing!,
      if (control != null) control,
      if (value != null) value!,
    ];
    if (items.isEmpty) return null;
    if (items.length == 1) return items.first;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: _M3ESpec.betweenSpace),
          items[i],
        ],
      ],
    );
  }

  Widget? _buildSlider(BuildContext context) {
    if (tileType != SettingsTileType.sliderTile) return null;
    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        year2023: false,
        trackHeight: _M3ESpec.sliderTrackHeight,
        trackGap: _M3ESpec.sliderTrackGap,
        overlayShape: SliderComponentShape.noOverlay,
      ),
      child: Slider(
        value: sliderValue,
        min: min,
        max: max,
        divisions: divisions,
        padding: const EdgeInsets.symmetric(
          horizontal: _M3ESpec.sliderHandleWidth / 2,
        ),
        showValueIndicator: ShowValueIndicator.never,
        onChanged: enabled ? onSliderChanged : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final info = SettingsTileInfo.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SegmentedTileContainer(
          isTop: info.isTopTile,
          isBottom: info.isBottomTile,
          enabled: enabled,
          selected: _isSelected,
          interactive: _isInteractive,
          onTap: _isInteractive ? () => _handleTap(context) : null,
          leading: leading,
          title: title,
          description: description,
          trailing: _buildTrailing(context),
          slider: _buildSlider(context),
        ),
        if (info.needDivider) const SizedBox(height: _M3ESpec.segmentedGap),
      ],
    );
  }
}

class _SegmentedTileContainer extends StatefulWidget {
  const _SegmentedTileContainer({
    required this.isTop,
    required this.isBottom,
    required this.enabled,
    required this.selected,
    required this.interactive,
    required this.onTap,
    required this.leading,
    required this.title,
    required this.description,
    required this.trailing,
    required this.slider,
  });

  final bool isTop;
  final bool isBottom;
  final bool enabled;
  final bool selected;
  final bool interactive;
  final VoidCallback? onTap;
  final Widget? leading;
  final Widget title;
  final Widget? description;
  final Widget? trailing;
  final Widget? slider;

  @override
  State<_SegmentedTileContainer> createState() =>
      _SegmentedTileContainerState();
}

class _SegmentedTileContainerState extends State<_SegmentedTileContainer>
    with TickerProviderStateMixin {
  late final AnimationController _topRadius;
  late final AnimationController _bottomRadius;
  late final AnimationController _selectedAnim;

  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;
  late double _targetTop;
  late double _targetBottom;

  (double, double) _resolveRadii() {
    final baseTop = widget.isTop ? _M3ESpec.outerRadius : _M3ESpec.innerRadius;
    final baseBottom =
        widget.isBottom ? _M3ESpec.outerRadius : _M3ESpec.innerRadius;
    if (!widget.interactive) return (baseTop, baseBottom);
    if (_pressed && widget.enabled) {
      return (_M3ESpec.outerRadius, _M3ESpec.outerRadius);
    }
    if (widget.selected) {
      return (_M3ESpec.outerRadius, _M3ESpec.outerRadius);
    }
    if (_focused && widget.enabled) {
      return (_M3ESpec.outerRadius, _M3ESpec.outerRadius);
    }
    if (_hovered && widget.enabled) {
      return (_M3ESpec.hoverRadius, _M3ESpec.hoverRadius);
    }
    return (baseTop, baseBottom);
  }

  @override
  void initState() {
    super.initState();
    final (top, bottom) = _resolveRadii();
    _targetTop = top;
    _targetBottom = bottom;
    _topRadius = AnimationController.unbounded(vsync: this, value: _targetTop);
    _bottomRadius =
        AnimationController.unbounded(vsync: this, value: _targetBottom);
    _selectedAnim = AnimationController(
      vsync: this,
      value: widget.selected ? 1.0 : 0.0,
    );
  }

  @override
  void didUpdateWidget(covariant _SegmentedTileContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled || !widget.interactive) {
      _pressed = _hovered = _focused = false;
    }
    _syncRadii();
    if (oldWidget.selected != widget.selected) {
      final target = widget.selected ? 1.0 : 0.0;
      if (MediaQuery.disableAnimationsOf(context)) {
        _selectedAnim.value = target;
      } else {
        _selectedAnim.animateWith(
          SpringSimulation(
            _M3ESpec.defaultEffects,
            _selectedAnim.value,
            target,
            _selectedAnim.velocity,
          ),
        );
      }
    }
  }

  void _syncRadii() {
    final (nextTop, nextBottom) = _resolveRadii();
    if (nextTop == _targetTop && nextBottom == _targetBottom) return;
    _targetTop = nextTop;
    _targetBottom = nextBottom;

    if (MediaQuery.disableAnimationsOf(context)) {
      _topRadius.value = nextTop;
      _bottomRadius.value = nextBottom;
      return;
    }
    _animateSpring(_topRadius, nextTop);
    _animateSpring(_bottomRadius, nextBottom);
  }

  void _animateSpring(AnimationController controller, double target) {
    controller.animateWith(
      SpringSimulation(
        _M3ESpec.fastSpatial,
        controller.value,
        target,
        controller.velocity,
        tolerance: const Tolerance(distance: 0.05, velocity: 0.05),
      ),
    );
  }

  void _setInteraction({bool? pressed, bool? hovered, bool? focused}) {
    if (!widget.enabled || !widget.interactive) return;
    _pressed = pressed ?? _pressed;
    _hovered = hovered ?? _hovered;
    _focused = focused ?? _focused;
    _syncRadii();
  }

  @override
  void dispose() {
    _topRadius.dispose();
    _bottomRadius.dispose();
    _selectedAnim.dispose();
    super.dispose();
  }

  Widget _buildBody({
    required TextTheme textTheme,
    required Color contentColor,
    required Color secondaryColor,
  }) {
    final titleColumn = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DefaultTextStyle.merge(
          style: textTheme.bodyLarge?.copyWith(color: contentColor),
          child: widget.title,
        ),
        if (widget.description != null)
          DefaultTextStyle.merge(
            style: textTheme.bodyMedium?.copyWith(color: secondaryColor),
            child: widget.description!,
          ),
      ],
    );

    final leadingWidget = widget.leading == null
        ? null
        : IconTheme.merge(
            data: IconThemeData(color: secondaryColor, size: _M3ESpec.iconSize),
            child: DefaultTextStyle.merge(
              style: textTheme.titleMedium?.copyWith(color: secondaryColor),
              child: widget.leading!,
            ),
          );

    final trailingWidget = widget.trailing == null
        ? null
        : IconTheme.merge(
            data: IconThemeData(color: secondaryColor, size: _M3ESpec.iconSize),
            child: DefaultTextStyle.merge(
              style: textTheme.labelLarge?.copyWith(color: secondaryColor),
              child: widget.trailing!,
            ),
          );

    final bool hasSlider = widget.slider != null;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _M3ESpec.minHeight),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: _M3ESpec.horizontalPadding,
          vertical: _M3ESpec.verticalPadding,
        ),
        child: Row(
          crossAxisAlignment:
              hasSlider ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          children: [
            if (leadingWidget != null) ...[
              leadingWidget,
              const SizedBox(width: _M3ESpec.betweenSpace),
            ],
            Expanded(
              child: hasSlider
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(child: titleColumn),
                            if (trailingWidget != null) ...[
                              const SizedBox(width: _M3ESpec.betweenSpace),
                              trailingWidget,
                            ],
                          ],
                        ),
                        widget.slider!,
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(child: titleColumn),
                        if (trailingWidget != null) ...[
                          const SizedBox(width: _M3ESpec.betweenSpace),
                          trailingWidget,
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final canTap = widget.enabled && widget.onTap != null;

    return AnimatedBuilder(
      animation: Listenable.merge([_topRadius, _bottomRadius, _selectedAnim]),
      builder: (context, _) {
        final t = _selectedAnim.value.clamp(0.0, 1.0);
        final Color containerColor;
        final Color contentColor;
        final Color secondaryColor;

        if (!widget.enabled) {
          containerColor = colorScheme.surfaceContainer;
          contentColor = secondaryColor = colorScheme.onSurface
              .withValues(alpha: _M3ESpec.disabledOpacity);
        } else {
          containerColor = Color.lerp(
            colorScheme.surfaceContainer,
            colorScheme.secondaryContainer,
            t,
          )!;
          contentColor = Color.lerp(
            colorScheme.onSurface,
            colorScheme.onSecondaryContainer,
            t,
          )!;
          secondaryColor = Color.lerp(
            colorScheme.onSurfaceVariant,
            colorScheme.onSecondaryContainer,
            t,
          )!;
        }

        final shape = RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(math.max(0.0, _topRadius.value)),
            bottom: Radius.circular(math.max(0.0, _bottomRadius.value)),
          ),
        );

        final body = _buildBody(
          textTheme: theme.textTheme,
          contentColor: contentColor,
          secondaryColor: secondaryColor,
        );

        return Material(
          animationDuration: Duration.zero,
          color: containerColor,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: widget.interactive
              ? InkWell(
                  onTap: canTap ? widget.onTap : null,
                  onHighlightChanged: (v) => _setInteraction(pressed: v),
                  onHover: (v) => _setInteraction(hovered: v),
                  onFocusChange: (v) => _setInteraction(focused: v),
                  customBorder: shape,
                  mouseCursor: canTap
                      ? SystemMouseCursors.click
                      : SystemMouseCursors.basic,
                  overlayColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.pressed)) {
                      return contentColor
                          .withValues(alpha: _M3ESpec.pressedOpacity);
                    }
                    if (states.contains(WidgetState.focused)) {
                      return contentColor
                          .withValues(alpha: _M3ESpec.focusOpacity);
                    }
                    if (states.contains(WidgetState.hovered)) {
                      return contentColor
                          .withValues(alpha: _M3ESpec.hoverOpacity);
                    }
                    return null;
                  }),
                  child: body,
                )
              : body,
        );
      },
    );
  }
}
