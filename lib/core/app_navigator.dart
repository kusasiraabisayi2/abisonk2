import 'dart:async';

import 'package:flutter/material.dart';

/// All detail screens are pushed on the root navigator so they cover the
/// bottom navigation bar and get the full screen.
abstract final class AppNavigator {
  static NavigatorState _root(BuildContext context) =>
      Navigator.of(context, rootNavigator: true);

  /// Pushes [page]; resolves when the page is popped.
  static Future<T?> push<T>(BuildContext context, Widget page) =>
      _root(context).push<T>(MaterialPageRoute(builder: (context) => page));

  /// Fire-and-forget push for UI callbacks that don't care about the result.
  static void open(BuildContext context, Widget page) =>
      unawaited(_root(context).push<void>(
        MaterialPageRoute(builder: (context) => page),
      ));

  static void pop<T>(BuildContext context, [T? result]) =>
      _root(context).pop<T>(result);

  /// Pops every route above the main shell.
  static void popToRoot(BuildContext context) =>
      _root(context).popUntil((route) => route.isFirst);
}
