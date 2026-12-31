import 'dart:math' as math;

import 'package:card_settings_ui/tile/abstract_settings_tile.dart';
import 'package:card_settings_ui/tile/settings_tile_info.dart';
import 'package:card_settings_ui/tile/settings_tile_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';

enum SettingsTileType {
  simpleTile,
  switchTile,
  navigationTile,
  checkboxTile,
  radioTile,
  sliderTile,
  textFieldTile,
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

  SettingsTile.textField({
    required this.title,
    this.controller,
    this.initialText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.suffixIcon,
    Function(String)? onChanged,
    Function(String)? onSubmitted,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.leading,
    this.trailing,
    this.enabled = true,
    super.key,
  })  : assert(
          controller == null || initialText == null,
          'Cannot provide both controller and initialText.',
        ),
        description = null {
    onPressed = null;
    onToggle = null;
    this.onChanged = null;
    initialValue = null;
    value = null;
    onTextChanged = onChanged;
    onTextSubmitted = onSubmitted;
    tileType = SettingsTileType.textFieldTile;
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

  /// A function that is called when the text field value changes
  late final Function(String)? onTextChanged;

  /// A function that is called when the user submits the text field
  late final Function(String)? onTextSubmitted;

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

  /// Optional controller for [SettingsTile.textField]
  late final TextEditingController? controller;

  /// Initial text for [SettingsTile.textField] when [controller] is omitted
  late final String? initialText;

  /// Placeholder text for [SettingsTile.textField]
  late final String? hintText;

  /// Supporting text displayed below [SettingsTile.textField]
  late final String? helperText;

  /// Error text displayed below [SettingsTile.textField]
  late final String? errorText;

  /// Optional trailing icon inside [SettingsTile.textField]
  late final Widget? suffixIcon;

  /// Optional form validator for [SettingsTile.textField]
  late final FormFieldValidator<String>? validator;

  /// Keyboard type for [SettingsTile.textField]
  late final TextInputType? keyboardType;

  /// Action button on the soft keyboard for [SettingsTile.textField]
  late final TextInputAction? textInputAction;

  /// Whether to hide the text being edited in [SettingsTile.textField]
  late final bool obscureText;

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
        SettingsTileType.simpleTile ||
        SettingsTileType.navigationTile =>
          onPressed != null,
        SettingsTileType.switchTile ||
        SettingsTileType.checkboxTile =>
          onToggle != null,
        SettingsTileType.radioTile => onChanged != null,
        SettingsTileType.sliderTile || SettingsTileType.textFieldTile => false,
      };

  void _handleTap(BuildContext context) {
    if (!enabled) return;
    onPressed?.call(context);
    onToggle?.call(null);
    onChanged?.call(radioValue);
  }

  @override
  Widget build(BuildContext context) {
    final info = SettingsTileInfo.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SegmentedTile<T>(tile: this, info: info),
        if (info.needDivider)
          const SizedBox(height: SettingsTileTokens.segmentedGap),
      ],
    );
  }
}

class _SegmentedTile<T> extends StatefulWidget {
  const _SegmentedTile({required this.tile, required this.info});

  final SettingsTile<T> tile;
  final SettingsTileInfo info;

  @override
  State<_SegmentedTile<T>> createState() => _SegmentedTileState<T>();
}

class _SegmentedTileState<T> extends State<_SegmentedTile<T>>
    with TickerProviderStateMixin {
  final _states = WidgetStatesController();
  late final AnimationController _topR;
  late final AnimationController _bottomR;
  late final AnimationController _selectedAnim;
  TextEditingController? _textController;
  FocusNode? _focusNode;

  late double _targetTop;
  late double _targetBottom;
  bool _fieldHovered = false;

  SettingsTile<T> get _tile => widget.tile;
  bool get _isTextField => _tile.tileType == SettingsTileType.textFieldTile;
  bool get _canMorph => _tile._isInteractive || _isTextField;

  (double, double) _resolveRadii() {
    const outer = SettingsTileTokens.outerRadius;
    const inner = SettingsTileTokens.innerRadius;
    final baseTop = widget.info.isTopTile ? outer : inner;
    final baseBottom = widget.info.isBottomTile ? outer : inner;
    if (!_canMorph) return (baseTop, baseBottom);

    final s = _states.value;
    if (_tile.enabled &&
        (s.contains(WidgetState.pressed) || s.contains(WidgetState.focused))) {
      return (outer, outer);
    }
    if (_tile._isSelected) return (outer, outer);
    if (_tile.enabled && s.contains(WidgetState.hovered)) {
      return (SettingsTileTokens.hoverRadius, SettingsTileTokens.hoverRadius);
    }
    return (baseTop, baseBottom);
  }

  @override
  void initState() {
    super.initState();
    _states.addListener(_onStatesChanged);
    final (top, bottom) = _resolveRadii();
    _targetTop = top;
    _targetBottom = bottom;
    _topR = AnimationController.unbounded(vsync: this, value: top);
    _bottomR = AnimationController.unbounded(vsync: this, value: bottom);
    _selectedAnim =
        AnimationController(vsync: this, value: _tile._isSelected ? 1 : 0);
    _syncTextResources(null);
  }

  void _syncTextResources(SettingsTile<T>? old) {
    if (!_isTextField) {
      _textController?.dispose();
      _focusNode?.dispose();
      _textController = null;
      _focusNode = null;
      return;
    }
    _focusNode ??= FocusNode();
    if (_tile.controller != null) {
      _textController?.dispose();
      _textController = null;
    } else if (_textController == null) {
      _textController = TextEditingController(text: _tile.initialText);
    } else if (old != null &&
        _tile.initialText != old.initialText &&
        _tile.initialText != _textController!.text) {
      _textController!.text = _tile.initialText ?? '';
    }
  }

  void _onStatesChanged() {
    void apply() {
      if (!mounted) return;
      _syncRadii();
      if (!_isTextField) return;
      final s = _states.value;
      final hov = _tile.enabled &&
          s.contains(WidgetState.hovered) &&
          !s.contains(WidgetState.focused);
      if (hov != _fieldHovered) {
        setState(() => _fieldHovered = hov);
      }
    }

    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => apply());
    } else {
      apply();
    }
  }

  @override
  void didUpdateWidget(covariant _SegmentedTile<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTextResources(oldWidget.tile);
    if (!_tile.enabled || !_canMorph) _fieldHovered = false;
    _syncRadii();
    if (oldWidget.tile._isSelected != _tile._isSelected) {
      final target = _tile._isSelected ? 1.0 : 0.0;
      if (MediaQuery.disableAnimationsOf(context)) {
        _selectedAnim.value = target;
      } else {
        _selectedAnim.animateWith(SpringSimulation(
          SettingsTileTokens.defaultEffects,
          _selectedAnim.value,
          target,
          _selectedAnim.velocity,
        ));
      }
    }
  }

  void _syncRadii() {
    final (nextTop, nextBottom) = _resolveRadii();
    if (nextTop == _targetTop && nextBottom == _targetBottom) return;
    _targetTop = nextTop;
    _targetBottom = nextBottom;
    if (MediaQuery.disableAnimationsOf(context)) {
      _topR.value = nextTop;
      _bottomR.value = nextBottom;
      return;
    }
    for (final (c, target) in [(_topR, nextTop), (_bottomR, nextBottom)]) {
      c.animateWith(SpringSimulation(
        SettingsTileTokens.fastSpatial,
        c.value,
        target,
        c.velocity,
        tolerance: const Tolerance(distance: 0.05, velocity: 0.05),
      ));
    }
  }

  @override
  void dispose() {
    _states.removeListener(_onStatesChanged);
    _states.dispose();
    _topR.dispose();
    _bottomR.dispose();
    _selectedAnim.dispose();
    _textController?.dispose();
    _focusNode?.dispose();
    super.dispose();
  }

  Widget _slot(Widget child, Color color, TextStyle? style) => IconTheme.merge(
        data: IconThemeData(color: color, size: SettingsTileTokens.iconSize),
        child: DefaultTextStyle.merge(
          style: style?.copyWith(color: color),
          child: child,
        ),
      );

  Widget? _buildControl(ColorScheme cs) => switch (_tile.tileType) {
        SettingsTileType.switchTile => SizedBox(
            width: SettingsTileTokens.switchWidth,
            height: SettingsTileTokens.switchHeight,
            child: OverflowBox(
              minWidth: SettingsTileTokens.switchWidth,
              maxWidth: SettingsTileTokens.switchWidth,
              minHeight: 40,
              maxHeight: 40,
              child: Switch(
                thumbIcon: SettingsTile.thumbIcon,
                value: _tile.initialValue ?? true,
                onChanged: _tile.enabled ? _tile.onToggle : null,
                padding: EdgeInsets.zero,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                splashRadius: SettingsTileTokens.controlSplashRadius,
              ),
            ),
          ),
        SettingsTileType.checkboxTile => Checkbox(
            tristate: true,
            value: _tile.initialValue,
            onChanged: _tile.enabled ? _tile.onToggle : null,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
            splashRadius: SettingsTileTokens.controlSplashRadius,
          ),
        SettingsTileType.radioTile => RadioGroup<T>(
            groupValue: _tile.groupValue,
            onChanged: (v) {
              if (_tile.enabled) _tile.onChanged?.call(v);
            },
            child: Radio<T>(
              value: _tile.radioValue,
              enabled: _tile.enabled && _tile.onChanged != null,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
              splashRadius: SettingsTileTokens.controlSplashRadius,
              innerRadius: const WidgetStatePropertyAll(
                  SettingsTileTokens.radioDotRadius),
              side: WidgetStateBorderSide.resolveWith((s) {
                final color = s.contains(WidgetState.disabled)
                    ? cs.onSurface
                        .withValues(alpha: SettingsTileTokens.disabledOpacity)
                    : s.contains(WidgetState.selected)
                        ? cs.primary
                        : (s.contains(WidgetState.pressed) ||
                                s.contains(WidgetState.hovered) ||
                                s.contains(WidgetState.focused))
                            ? cs.onSurface
                            : cs.onSurfaceVariant;
                return BorderSide(
                  color: color,
                  width: SettingsTileTokens.radioStrokeWidth,
                  strokeAlign: BorderSide.strokeAlignOutside,
                );
              }),
            ),
          ),
        _ => null,
      };

  Widget _buildBody(ThemeData theme, Color content, Color secondary) {
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final isSlider = _tile.tileType == SettingsTileType.sliderTile;
    final disabled =
        cs.onSurface.withValues(alpha: SettingsTileTokens.disabledOpacity);
    final labelBase = tt.bodyLarge ?? const TextStyle(fontSize: 16);

    final control = _buildControl(cs);
    final trailingItems = [
      if (_tile.trailing != null) _tile.trailing!,
      if (control != null) control,
      if (_tile.value != null) _tile.value!,
    ];

    final Widget center = _isTextField
        ? TextFormField(
            controller: _tile.controller ?? _textController!,
            focusNode: _focusNode,
            statesController: _states,
            enabled: _tile.enabled,
            obscureText: _tile.obscureText,
            autocorrect: false,
            keyboardType: _tile.keyboardType,
            textInputAction: _tile.textInputAction,
            maxLines: 1,
            validator: _tile.validator,
            forceErrorText: _tile.errorText,
            onChanged: _tile.onTextChanged,
            onFieldSubmitted: _tile.onTextSubmitted,
            cursorColor: cs.primary,
            cursorErrorColor: cs.error,
            style: tt.bodyLarge?.copyWith(color: content),
            errorBuilder: (_, msg) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(msg, style: tt.bodySmall?.copyWith(color: cs.error)),
            ),
            decoration: InputDecoration(
              label: _tile.title,
              floatingLabelBehavior: FloatingLabelBehavior.always,
              labelStyle: labelBase.copyWith(color: secondary),
              // InputDecorator scales floatingLabelStyle by 0.75 (16sp -> 12sp).
              floatingLabelStyle: WidgetStateTextStyle.resolveWith((s) {
                final color = s.contains(WidgetState.disabled)
                    ? disabled
                    : s.contains(WidgetState.error)
                        ? cs.error
                        : s.contains(WidgetState.focused)
                            ? cs.primary
                            : cs.onSurfaceVariant;
                return labelBase.copyWith(color: color);
              }),
              hintText: _tile.hintText,
              hintStyle: tt.bodyLarge?.copyWith(color: secondary),
              helperText: _tile.helperText,
              helperMaxLines: 4,
              helperStyle: tt.bodySmall?.copyWith(color: secondary),
              suffixIcon: _tile.suffixIcon == null
                  ? null
                  : Padding(
                      padding: const EdgeInsetsDirectional.only(end: 4),
                      child: _tile.suffixIcon!,
                    ),
              suffixIconColor: WidgetStateColor.resolveWith(
                  (s) => s.contains(WidgetState.disabled)
                      ? disabled
                      : cs.onSurfaceVariant),
              filled: false,
              border: InputBorder.none,
              visualDensity: VisualDensity.standard,
              contentPadding: EdgeInsetsDirectional.only(
                top: SettingsTileTokens.textFieldVerticalPadding,
                bottom: _tile.helperText == null
                    ? SettingsTileTokens.textFieldVerticalPadding
                    : SettingsTileTokens.textFieldHelperBottomPadding,
              ),
            ),
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DefaultTextStyle.merge(
                style: tt.bodyLarge?.copyWith(color: content),
                child: _tile.title,
              ),
              if (_tile.description != null)
                DefaultTextStyle.merge(
                  style: tt.bodyMedium?.copyWith(color: secondary),
                  child: _tile.description!,
                ),
            ],
          );

    final header = Row(
      children: [
        Expanded(child: center),
        if (trailingItems.isNotEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: SettingsTileTokens.betweenSpace,
            ),
            child: _slot(
              trailingItems.length == 1
                  ? trailingItems.first
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: SettingsTileTokens.betweenSpace,
                      children: trailingItems,
                    ),
              secondary,
              tt.labelLarge,
            ),
          ),
      ],
    );

    final Widget body = ConstrainedBox(
      constraints:
          const BoxConstraints(minHeight: SettingsTileTokens.minHeight),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: SettingsTileTokens.horizontalPadding,
          vertical: _isTextField ? 0 : SettingsTileTokens.verticalPadding,
        ),
        child: Row(
          crossAxisAlignment:
              isSlider ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          children: [
            if (_tile.leading != null) ...[
              _slot(_tile.leading!, secondary, tt.titleMedium),
              const SizedBox(width: SettingsTileTokens.betweenSpace),
            ],
            Expanded(
              child: isSlider
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        header,
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            year2023: false,
                            trackHeight: SettingsTileTokens.sliderTrackHeight,
                            trackGap: SettingsTileTokens.sliderTrackGap,
                            overlayShape: SliderComponentShape.noOverlay,
                          ),
                          child: Slider(
                            value: _tile.sliderValue,
                            min: _tile.min,
                            max: _tile.max,
                            divisions: _tile.divisions,
                            padding: const EdgeInsets.symmetric(
                              horizontal:
                                  SettingsTileTokens.sliderHandleWidth / 2,
                            ),
                            showValueIndicator: ShowValueIndicator.never,
                            onChanged:
                                _tile.enabled ? _tile.onSliderChanged : null,
                          ),
                        ),
                      ],
                    )
                  : header,
            ),
          ],
        ),
      ),
    );

    return _isTextField
        ? GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _tile.enabled ? _focusNode!.requestFocus : null,
            child: body,
          )
        : body;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final canTap = _tile.enabled && _tile._isInteractive;

    return AnimatedBuilder(
      animation: Listenable.merge([_topR, _bottomR, _selectedAnim]),
      builder: (context, _) {
        final t = _selectedAnim.value.clamp(0.0, 1.0);
        Color container = cs.surfaceContainer;
        Color content = cs.onSurface;
        Color secondary = cs.onSurfaceVariant;

        if (!_tile.enabled) {
          content = secondary = cs.onSurface
              .withValues(alpha: SettingsTileTokens.disabledOpacity);
        } else if (_isTextField) {
          if (_fieldHovered) {
            container = Color.alphaBlend(
              cs.onSurface.withValues(alpha: SettingsTileTokens.hoverOpacity),
              container,
            );
          }
        } else {
          container =
              Color.lerp(cs.surfaceContainer, cs.secondaryContainer, t)!;
          content = Color.lerp(cs.onSurface, cs.onSecondaryContainer, t)!;
          secondary =
              Color.lerp(cs.onSurfaceVariant, cs.onSecondaryContainer, t)!;
        }

        final shape = RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(math.max(0, _topR.value)),
            bottom: Radius.circular(math.max(0, _bottomR.value)),
          ),
        );

        final body = _buildBody(theme, content, secondary);

        return Material(
          animationDuration: Duration.zero,
          color: container,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: _tile._isInteractive
              ? InkWell(
                  onTap: canTap ? () => _tile._handleTap(context) : null,
                  statesController: _states,
                  customBorder: shape,
                  mouseCursor: canTap
                      ? SystemMouseCursors.click
                      : SystemMouseCursors.basic,
                  overlayColor: WidgetStateProperty.resolveWith((s) {
                    if (s.contains(WidgetState.pressed)) {
                      return content.withValues(
                          alpha: SettingsTileTokens.pressedOpacity);
                    }
                    if (s.contains(WidgetState.focused)) {
                      return content.withValues(
                          alpha: SettingsTileTokens.focusOpacity);
                    }
                    if (s.contains(WidgetState.hovered)) {
                      return content.withValues(
                          alpha: SettingsTileTokens.hoverOpacity);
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
