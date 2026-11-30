import 'dart:async';

import 'package:flutter/material.dart';

import '../data/local_stores.dart';

/// Light / dark / system preference, persisted locally.
class ThemeProvider extends ChangeNotifier {
  ThemeProvider({required ThemeStore store}) : _store = store {
    _mode = store.read();
  }

  final ThemeStore _store;
  late ThemeMode _mode;

  ThemeMode get mode => _mode;

  void setMode(ThemeMode mode) {
    if (mode == _mode) {
      return;
    }
    _mode = mode;
    unawaited(_store.write(mode));
    notifyListeners();
  }
}
