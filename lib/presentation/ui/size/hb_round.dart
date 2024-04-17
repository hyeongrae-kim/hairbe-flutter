import 'package:flutter/material.dart';

class HbRound{
  static double get s => 4;

  static double get m => 8;

  static double get l => 12;

  static double get xl => 24;

  static BorderRadius get borderRadiusS => BorderRadius.circular(4);

  static BorderRadius get borderRadiusM => BorderRadius.circular(8);

  static BorderRadius get borderRadiusL => BorderRadius.circular(12);

  static BorderRadius get borderRadiusXl => BorderRadius.circular(24);

  static Radius get radiusS => const Radius.circular(4);

  static Radius get radiusM => const Radius.circular(8);

  static Radius get radiusL => const Radius.circular(12);

  static Radius get radiusXl => const Radius.circular(24);

  static BorderRadius getInnerBoxBorderRadius(double padding, double outerRadiusSize) {
    return BorderRadius.circular(outerRadiusSize - padding);
  }
}