import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Lets desktop users drag lists with the mouse (useful on Flutter web).
class AppScrollBehavior extends ScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}
