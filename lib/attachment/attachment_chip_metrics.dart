import 'package:flutter/material.dart';

/// Chip geometry: Figma on compact density, touch-sized on standard.
@immutable
class AttachmentChipMetrics {
  const AttachmentChipMetrics._({
    required this.iconSize,
    required this.pillHeight,
    required this.startInset,
    required this.iconNameGap,
    required this.nameActionsGap,
    required this.actionGap,
    required this.endInset,
    required this.nameSlotWidth,
  });

  final double iconSize;
  final double pillHeight;
  final double startInset;
  final double iconNameGap;
  final double nameActionsGap;
  final double actionGap;
  final double endInset;
  final double nameSlotWidth;

  static const compact = AttachmentChipMetrics._(
    iconSize: 16,
    pillHeight: 32,
    startInset: 12,
    iconNameGap: 4,
    nameActionsGap: 4,
    actionGap: 4,
    endInset: 8,
    nameSlotWidth: 79,
  );

  static const standard = AttachmentChipMetrics._(
    iconSize: 20,
    pillHeight: 36,
    startInset: 8,
    iconNameGap: 8,
    nameActionsGap: 4,
    actionGap: 8,
    endInset: 8,
    nameSlotWidth: 164,
  );

  bool get isCompact => identical(this, compact);

  /// Glyph scale relative to the 16 Figma slot.
  double get glyphScale => iconSize / compact.iconSize;

  static AttachmentChipMetrics of(BuildContext context) =>
      Theme.of(context).visualDensity.vertical < 0 ? compact : standard;
}
