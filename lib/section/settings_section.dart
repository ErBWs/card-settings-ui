import 'package:flutter/material.dart';
import 'package:card_settings_ui/tile/abstract_settings_tile.dart';
import 'package:card_settings_ui/tile/settings_tile_info.dart';
import 'package:card_settings_ui/section/abstract_settings_section.dart';

class SettingsSection extends AbstractSettingsSection {
  const SettingsSection({
    required this.tiles,
    this.margin,
    this.title,
    this.bottomInfo,
    super.key,
  });

  final List<AbstractSettingsTile> tiles;
  final EdgeInsetsDirectional? margin;
  final Widget? title;
  final Widget? bottomInfo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          margin ?? EdgeInsetsDirectional.only(start: 16, end: 16, bottom: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.all(10),
              child: DefaultTextStyle(
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.w500,
                ),
                child: title!,
              ),
            ),
          tileList,
          if (bottomInfo != null)
            Padding(
              padding: const EdgeInsets.all(10),
              child: DefaultTextStyle(
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context).hintColor,
                  fontWeight: FontWeight.w500,
                ),
                child: bottomInfo!,
              ),
            ),
        ],
      ),
    );
  }

  Widget get tileList {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int index = 0; index < tiles.length; index++)
          SettingsTileInfo(
            isTopTile: index == 0,
            isBottomTile: index == tiles.length - 1,
            needDivider: index != tiles.length - 1,
            child: tiles[index],
          ),
      ],
    );
  }
}
