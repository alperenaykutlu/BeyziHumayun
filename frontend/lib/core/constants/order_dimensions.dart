import 'package:flutter/material.dart';

abstract final class OrderDimensions {
  static const gap = 12.0,
      padding = 16.0,
      sectionGap = 24.0,
      radius = 16.0,
      bar = 84.0,
      maxWidth = 690.0;
}

abstract final class OrderMotion {
  static const fade = Duration(milliseconds: 150),
      stamp = Duration(milliseconds: 280),
      focus = Duration(milliseconds: 250);
  static Duration duration(BuildContext context, Duration normal) =>
      MediaQuery.disableAnimationsOf(context) ? fade : normal;
}
