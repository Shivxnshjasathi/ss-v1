import 'package:flutter/widgets.dart';

class Responsive {
  // Defaults match the 375x812 design frame so sizing helpers are safe to
  // call before the first layout pass.
  static late MediaQueryData _mediaQueryData;
  static double screenWidth = 375;
  static double screenHeight = 812;

  static bool isTablet = false;
  static bool isMobile = true;

  void init(BuildContext context) {
    _mediaQueryData = MediaQuery.of(context);
    screenWidth = _mediaQueryData.size.width;
    screenHeight = _mediaQueryData.size.height;

    isMobile = screenWidth < 600;
    isTablet = screenWidth >= 600 && screenWidth < 1200;
  }

  static double _getScaleFactor() {
    double widthToUse = screenWidth > 600 ? 450 : screenWidth;
    return widthToUse / 375.0;
  }

  /// Scaling for Width
  static double w(double width) {
    return width * _getScaleFactor();
  }

  /// Scaling for Height
  static double h(double height) {
    // Height scaling is tricky on web. We cap it to avoid extreme stretching.
    double heightToUse = screenHeight > 1000 ? 1000 : screenHeight;
    return (height / 812.0) * heightToUse;
  }

  /// Scaling for Text (SP)
  static double sp(double fontSize) {
    return fontSize * _getScaleFactor();
  }
}

extension ResponsiveExtension on num {
  /// Scaling for Width
  double get w => Responsive.w(toDouble());

  /// Scaling for Height
  double get h => Responsive.h(toDouble());

  /// Scaling for Text (SP)
  double get sp => Responsive.sp(toDouble());
}

extension BuildContextResponsive on BuildContext {
  bool get isMobile => MediaQuery.of(this).size.width < 600;
  bool get isTablet => MediaQuery.of(this).size.width >= 600 && MediaQuery.of(this).size.width < 1200;
  bool get isDesktop => MediaQuery.of(this).size.width >= 1200;
  
  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;
}
