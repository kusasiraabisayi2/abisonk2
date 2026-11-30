import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/address.dart';
import '../models/order.dart';

/// All keys Duka writes to SharedPreferences.
abstract final class PrefKeys {
  static const String cart = 'duka.cart.v1';
  static const String favorites = 'duka.favorites.v1';
  static const String orders = 'duka.orders.v1';
  static const String ordersSeeded = 'duka.orders.seeded';
  static const String profile = 'duka.profile.v1';
  static const String profileSeeded = 'duka.profile.seeded';
  static const String theme = 'duka.theme.v1';

  static const List<String> all = [
    cart,
    favorites,
    orders,
    ordersSeeded,
    profile,
    profileSeeded,
    theme,
  ];
}

abstract final class AppPreferences {
  /// Removes every Duka key (used by "Reset demo data").
  static Future<void> clearAll(SharedPreferences prefs) async {
    for (final key in PrefKeys.all) {
      await prefs.remove(key);
    }
  }

  static Object? _decode(SharedPreferences prefs, String key) {
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      return jsonDecode(raw);
    } catch (_) {
      // Corrupt storage should never crash the app — start fresh instead.
      return null;
    }
  }

  static List<Map<String, dynamic>> readList(SharedPreferences prefs, String key) {
    final decoded = _decode(prefs, key);
    if (decoded is List) {
      return decoded.whereType<Map<String, dynamic>>().toList();
    }
    return const [];
  }

  static Map<String, dynamic>? readMap(SharedPreferences prefs, String key) {
    final decoded = _decode(prefs, key);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return null;
  }
}

class CartStore {
  CartStore(this._prefs);

  final SharedPreferences _prefs;

  Future<List<Map<String, dynamic>>> read() async =>
      AppPreferences.readList(_prefs, PrefKeys.cart);

  Future<void> write(List<Map<String, dynamic>> items) =>
      _prefs.setString(PrefKeys.cart, jsonEncode(items));

  Future<void> clear() => _prefs.remove(PrefKeys.cart);
}

class FavoritesStore {
  FavoritesStore(this._prefs);

  final SharedPreferences _prefs;

  List<String> read() {
    final raw = _prefs.getString(PrefKeys.favorites);
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<String>().where((id) => id.isNotEmpty).toList();
      }
    } catch (_) {
      // Corrupt storage should never crash the app — start fresh instead.
    }
    return const [];
  }

  Future<void> write(List<String> ids) =>
      _prefs.setString(PrefKeys.favorites, jsonEncode(ids));

  Future<void> clear() => _prefs.remove(PrefKeys.favorites);
}

class OrdersStore {
  OrdersStore(this._prefs);

  final SharedPreferences _prefs;

  List<Order> read() =>
      AppPreferences.readList(_prefs, PrefKeys.orders).map(Order.fromJson).toList();

  Future<void> write(List<Order> orders) => _prefs.setString(
    PrefKeys.orders,
    jsonEncode(orders.map((order) => order.toJson()).toList()),
  );

  bool get hasSeeded => _prefs.getBool(PrefKeys.ordersSeeded) ?? false;

  Future<void> markSeeded() => _prefs.setBool(PrefKeys.ordersSeeded, true);

  Future<void> clear() async {
    await _prefs.remove(PrefKeys.orders);
  }
}

/// Persisted profile document.
class ProfileDocument {
  const ProfileDocument({
    required this.name,
    required this.email,
    required this.phone,
    required this.notificationsEnabled,
    this.addresses = const [],
  });

  factory ProfileDocument.fromJson(Map<String, dynamic> json) => ProfileDocument(
    name: json['name'] as String? ?? '',
    email: json['email'] as String? ?? '',
    phone: json['phone'] as String? ?? '',
    notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
    addresses:
        (json['addresses'] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(Address.fromJson)
            .toList(),
  );

  final String name;
  final String email;
  final String phone;
  final bool notificationsEnabled;
  final List<Address> addresses;

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'phone': phone,
    'notificationsEnabled': notificationsEnabled,
    'addresses': addresses.map((address) => address.toJson()).toList(),
  };
}

class ProfileStore {
  ProfileStore(this._prefs);

  final SharedPreferences _prefs;

  ProfileDocument? read() {
    final json = AppPreferences.readMap(_prefs, PrefKeys.profile);
    return json == null ? null : ProfileDocument.fromJson(json);
  }

  Future<void> write(ProfileDocument document) =>
      _prefs.setString(PrefKeys.profile, jsonEncode(document.toJson()));

  bool get hasSeeded => _prefs.getBool(PrefKeys.profileSeeded) ?? false;

  Future<void> markSeeded() => _prefs.setBool(PrefKeys.profileSeeded, true);

  Future<void> clear() => _prefs.remove(PrefKeys.profile);
}

class ThemeStore {
  ThemeStore(this._prefs);

  final SharedPreferences _prefs;

  ThemeMode read() {
    final stored = _prefs.getString(PrefKeys.theme);
    for (final mode in ThemeMode.values) {
      if (mode.name == stored) {
        return mode;
      }
    }
    return ThemeMode.system;
  }

  Future<void> write(ThemeMode mode) =>
      _prefs.setString(PrefKeys.theme, mode.name);
}
