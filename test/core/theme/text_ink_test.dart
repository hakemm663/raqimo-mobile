import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/theme/app_colors.dart';

double _contrast(Color a, Color b) {
  final double x = a.computeLuminance(), y = b.computeLuminance();
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

void main() {
  test('coloured and quiet text is readable on light cards and pages', () {
    for (final Color text in <Color>[
      AppColors.positive.onLight,
      AppColors.brandTeal.onLight,
      AppColors.warning.onLight,
      AppColors.brandBlue.onLight,
      AppColors.negative.onLight,
      AppColors.lightTextSecondary,
    ]) {
      for (final Color page in <Color>[AppColors.lightSurface, AppColors.lightBackground, AppColors.lightSurfaceAlt]) {
        expect(_contrast(text, page), greaterThanOrEqualTo(4.5), reason: '$text on $page');
      }
    }
  });
}
