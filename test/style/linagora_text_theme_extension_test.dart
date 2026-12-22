import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linagora_design_flutter/linagora_design_flutter.dart';

List<TextStyle> _styles(LinagoraTextThemeExtension theme) => [
  theme.titleSemibold,
  theme.titleSmall2,
  theme.bodyLargeBold,
  theme.bodyLarge1,
  theme.bodyLarge2,
  theme.bodyMedium1,
  theme.bodyMedium2,
  theme.bodyMedium3,
  theme.bodyMedium4,
];

/// Every entry gets its own size, so a swapped field cannot go unnoticed.
LinagoraTextThemeExtension _sized(double first) {
  TextStyle size(int index) => TextStyle(fontSize: first + index);
  return LinagoraTextThemeExtension(
    titleSemibold: size(0),
    titleSmall2: size(1),
    bodyLargeBold: size(2),
    bodyLarge1: size(3),
    bodyLarge2: size(4),
    bodyMedium1: size(5),
    bodyMedium2: size(6),
    bodyMedium3: size(7),
    bodyMedium4: size(8),
  );
}

void main() {
  final base = _sized(10);
  final other = _sized(30);

  test('copyWith without arguments keeps every style', () {
    expect(_styles(base.copyWith()), _styles(base));
  });

  test('copyWith replaces every given style', () {
    final copy = base.copyWith(
      titleSemibold: other.titleSemibold,
      titleSmall2: other.titleSmall2,
      bodyLargeBold: other.bodyLargeBold,
      bodyLarge1: other.bodyLarge1,
      bodyLarge2: other.bodyLarge2,
      bodyMedium1: other.bodyMedium1,
      bodyMedium2: other.bodyMedium2,
      bodyMedium3: other.bodyMedium3,
      bodyMedium4: other.bodyMedium4,
    );
    expect(_styles(copy), _styles(other));
  });

  test('lerp interpolates every style', () {
    expect(_styles(base.lerp(other, 0.5)), _styles(_sized(20)));
  });

  test('lerp with no other theme keeps this one', () {
    expect(base.lerp(null, 0.5), same(base));
  });
}
