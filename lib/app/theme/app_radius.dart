import 'package:flutter/material.dart';

class AppRadius {
  AppRadius._();

  /// 4.0
  static const double sm = 4.0;

  /// 8.0
  static const double md = 8.0;

  /// 12.0
  static const double lg = 12.0;

  /// 16.0
  static const double xl = 16.0;

  /// 24.0
  static const double xxl = 24.0;

  /// 32.0
  static const double xxxl = 32.0;

  /// 9999.0
  static const double full = 9999.0;

  // BorderRadius equivalents
  static const BorderRadius smBorderRadius = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdBorderRadius = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgBorderRadius = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlBorderRadius = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius xxlBorderRadius = BorderRadius.all(Radius.circular(xxl));
  static const BorderRadius xxxlBorderRadius = BorderRadius.all(Radius.circular(xxxl));
  static const BorderRadius fullBorderRadius = BorderRadius.all(Radius.circular(full));
}
