import 'package:flutter/material.dart';

/// Lightweight responsive sizing helper based on a 375x812 reference design.
/// Clamps scale factors so UI stays balanced on small phones, tablets, and landscape.
class Responsive {
  Responsive._();

  static const double _refWidth = 375.0;
  static const double _refHeight = 812.0;

  static Size size(BuildContext context) => MediaQuery.sizeOf(context);

  static bool isTablet(BuildContext context) => size(context).width >= 600;

  static double _widthScale(BuildContext context) {
    final width = size(context).width;
    return (width / _refWidth).clamp(0.85, 1.3);
  }

  static double _heightScale(BuildContext context) {
    final height = size(context).height;
    return (height / _refHeight).clamp(0.78, 1.25);
  }

  /// Responsive horizontal value (padding, gaps, icon sizes).
  static double w(BuildContext context, double value) =>
      value * _widthScale(context);

  /// Responsive vertical value (vertical gaps, heights).
  static double h(BuildContext context, double value) =>
      value * _heightScale(context);

  /// Responsive font size scaled smoothly with screen width.
  static double sp(BuildContext context, double size) =>
      size * _widthScale(context);

  /// Constrains centered forms/cards cleanly on tablets and wide screens.
  static double maxContentWidth(BuildContext context) =>
      isTablet(context) ? 460.0 : double.infinity;
}
