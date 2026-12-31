import 'package:flutter/physics.dart';

/// Material 3 Expressive tokens referenced from Jetpack Compose Material 3
/// (`ListTokens`, `MeasurementTokens`, `ShapeTokens`, `StateLayerTokens`,
/// `ExpressiveMotionTokens`, `SwitchTokens`, `CheckboxTokens`,
/// `RadioButtonTokens`, `SliderTokens`, `FilledTextFieldTokens`).
abstract final class SettingsTileTokens {
  static const double minHeight = 72; // ItemTwoLineContainerHeight
  static const double horizontalPadding = 16; // ItemLeading / TrailingSpace
  static const double verticalPadding = 10; // ItemTop / BottomSpace
  static const double betweenSpace = 12; // ItemBetweenSpace
  static const double segmentedGap = 2; // SegmentedGap

  static const double outerRadius = 16; // CornerLarge
  static const double hoverRadius = 12; // CornerMedium
  static const double innerRadius = 4; // CornerExtraSmall

  static const double iconSize = 24;
  static const double disabledOpacity = 0.38;
  static const double hoverOpacity = 0.08;
  static const double focusOpacity = 0.10;
  static const double pressedOpacity = 0.10;

  static final SpringDescription fastSpatial =
      SpringDescription.withDampingRatio(mass: 1, stiffness: 800, ratio: 0.6);
  static final SpringDescription defaultEffects =
      SpringDescription.withDampingRatio(mass: 1, stiffness: 1600, ratio: 1.0);

  static const double switchWidth = 52;
  static const double switchHeight = 32;
  static const double controlSplashRadius = 20; // StateLayerSize (40) / 2
  static const double radioStrokeWidth = 2;
  static const double radioDotRadius = 5; // 10dp inner dot, 20dp outer ring
  static const double sliderTrackHeight = 16;
  static const double sliderHandleWidth = 4;
  static const double sliderTrackGap = 8; // handleWidth/2 (2) + handleGap (6)
  static const double textFieldVerticalPadding = 16;
  static const double textFieldHelperBottomPadding = 4;
}
